/**
 * Smart Cooler Real-Time Inventory Firmware (v4.1 - Inventory Only)
 * Target Hardware: Vortex VA-3GDR-B (3-Door Merchandiser) + Display Technologies 20oz Visi-Slide (7-Deep)
 * Architecture: Dual-Lane VL53L5CX (8x8 Multi-Zone ToF) on Rear Glide-Edge Bar
 * Controllers: Dual ESP32-S3-DevKitC-1 (or Single Master ESP32-S3 with Dual I2C Buses + 4x TCA9548A)
 */

#include <Wire.h>
#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <SparkFun_VL53L5CX_Library.h>

// ============================================================================
// NETWORK & MQTT CONFIGURATION
// ============================================================================
const char* WIFI_SSID     = "STORE_WIFI_SSID";
const char* WIFI_PASSWORD = "STORE_WIFI_PASSWORD";
const char* MQTT_BROKER   = "192.168.1.100";
const int   MQTT_PORT     = 1883;
const char* COOLER_ID     = "vortex_va3gdr_01";

WiFiClient espClient;
PubSubClient mqttClient(espClient);

// ============================================================================
// HARDWARE PINOUT & I2C BUS CONFIGURATION (ESP32-S3)
// ============================================================================
// I2C Bus 0: Doors 1 & 2 (Shelves 0..7 -> 28 Dual-Lane Sensors)
#define I2C0_SDA 8
#define I2C0_SCL 9

// I2C Bus 1: Door 3 (Shelves 8..11 -> 14 Dual-Lane Sensors)
#define I2C1_SDA 10
#define I2C1_SCL 11

// TCA9548A Multiplexer Addresses
const uint8_t MUX_BUS0_ADDRS[] = {0x70, 0x71, 0x72, 0x73};
const uint8_t MUX_BUS1_ADDRS[] = {0x70, 0x71};

// ============================================================================
// GEOMETRY & CALIBRATION CONSTANTS (20 OZ CAN / BOTTLE ON 7-DEEP GLIDE)
// ============================================================================
const int N_DOORS          = 3;
const int N_ROWS_PER_DOOR  = 4;   // 12 shelves total
const int M_COLS_PER_DOOR  = 7;   // 7 lanes wide per shelf (84 lanes total)
const int CANS_MAX_DEPTH   = 7;   // 7 cans deep per lane
const float CAN_PITCH_MM   = 75.2f; // ~2.96 in diameter per 20oz unit
const float REAR_OFFSET_MM = 25.0f; // Distance from sensor lens to 7th (rear) can
const float EMPTY_TRACK_MM = 560.0f; // Distance threshold indicating 0 cans
const float TILT_ALPHA_DEG = 8.0f;   // Visi-Slide gravity tilt angle

// Zone mapping on 8x8 (64-zone) VL53L5CX grid for Dual-Lane coverage
// Left lane uses columns 1-2 (rows 3-4); Right lane uses columns 5-6 (rows 3-4)
const uint8_t LEFT_ZONE_INDICES[4]  = {25, 26, 33, 34};
const uint8_t RIGHT_ZONE_INDICES[4] = {29, 30, 37, 38};

// Debounce & Timing
const unsigned long POLL_INTERVAL_MS     = 250;
const unsigned long SNAPSHOT_INTERVAL_MS = 60000;
const uint8_t DEBOUNCE_THRESHOLD         = 3; // Consecutive stable reads required

// ============================================================================
// STATE TRACKING STRUCTURES
// ============================================================================
struct LaneState {
  int confirmedCount;
  int candidateCount;
  uint8_t stabilityCounter;
  float lastDistanceMm;
};

// [door][row][col] -> 3 x 4 x 7 = 84 lanes
LaneState coolerInventory[N_DOORS][N_ROWS_PER_DOOR][M_COLS_PER_DOOR];

SparkFun_VL53L5CX tofSensor;
VL53L5CX_ResultsData measurementData;

unsigned long lastPollTime     = 0;
unsigned long lastSnapshotTime = 0;

// ============================================================================
// HELPER FUNCTIONS
// ============================================================================
void selectMuxChannel(TwoWire &wirePort, uint8_t muxAddr, uint8_t channel) {
  if (channel > 7) return;
  wirePort.beginTransmission(muxAddr);
  wirePort.write(1 << channel);
  wirePort.endTransmission();
}

void disableMux(TwoWire &wirePort, uint8_t muxAddr) {
  wirePort.beginTransmission(muxAddr);
  wirePort.write(0x00);
  wirePort.endTransmission();
}

float computeMedian4(float vals[4]) {
  for (int i = 0; i < 3; i++) {
    for (int j = i + 1; j < 4; j++) {
      if (vals[j] < vals[i]) {
        float tmp = vals[i];
        vals[i] = vals[j];
        vals[j] = tmp;
      }
    }
  }
  return (vals[1] + vals[2]) * 0.5f;
}

int distanceToCanCount(float rawDistMm) {
  // Apply cosine alignment correction if needed
  float correctedDist = rawDistMm * cos(radians(0.0f)); // Parallel to glide axis

  if (correctedDist >= EMPTY_TRACK_MM || correctedDist <= 0.0f) {
    return 0;
  }

  float occupiedSpan = EMPTY_TRACK_MM - correctedDist;
  int count = round(occupiedSpan / CAN_PITCH_MM);

  if (count < 0) count = 0;
  if (count > CANS_MAX_DEPTH) count = CANS_MAX_DEPTH;
  return count;
}

void setupWiFi() {
  delay(10);
  Serial.print("Connecting to WiFi: ");
  Serial.println(WIFI_SSID);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("
WiFi connected.");
}

void reconnectMQTT() {
  while (!mqttClient.connected()) {
    Serial.print("Connecting to MQTT broker...");
    if (mqttClient.connect(COOLER_ID)) {
      Serial.println("connected.");
    } else {
      Serial.print("failed, rc=");
      Serial.print(mqttClient.state());
      Serial.println(" retrying in 3s");
      delay(3000);
    }
  }
}

void publishDeltaEvent(int door, int row, int col, int oldCount, int newCount, float distMm) {
  StaticJsonDocument<256> doc;
  doc["cooler_id"] = COOLER_ID;
  doc["event"]     = "inventory_delta";
  doc["door"]      = door + 1;
  doc["shelf"]     = row + 1;
  doc["lane"]      = col + 1;
  doc["prev"]      = oldCount;
  doc["count"]     = newCount;
  doc["delta"]     = newCount - oldCount;
  doc["dist_mm"]   = round(distMm * 10.0f) / 10.0f;

  char buffer[256];
  serializeJson(doc, buffer);
  String topic = String("coolers/") + COOLER_ID + "/delta";
  mqttClient.publish(topic.c_str(), buffer);
  Serial.println(buffer);
}

void publishFullSnapshot() {
  DynamicJsonDocument doc(4096);
  doc["cooler_id"] = COOLER_ID;
  doc["event"]     = "full_snapshot";

  int totalCans = 0;
  JsonArray doorsArr = doc.createNestedArray("doors");
  for (int d = 0; d < N_DOORS; d++) {
    JsonArray shelvesArr = doorsArr.createNestedArray();
    for (int r = 0; r < N_ROWS_PER_DOOR; r++) {
      JsonArray lanesArr = shelvesArr.createNestedArray();
      for (int c = 0; c < M_COLS_PER_DOOR; c++) {
        int cnt = coolerInventory[d][r][c].confirmedCount;
        lanesArr.add(cnt);
        totalCans += cnt;
      }
    }
  }
  doc["total_units"] = totalCans;

  String payload;
  serializeJson(doc, payload);
  String topic = String("coolers/") + COOLER_ID + "/snapshot";
  mqttClient.publish(topic.c_str(), payload.c_str());
  Serial.println("Published full inventory snapshot.");
}

void updateLane(int door, int row, int col, float distMm) {
  LaneState &lane = coolerInventory[door][row][col];
  lane.lastDistanceMm = distMm;
  int detected = distanceToCanCount(distMm);

  if (detected == lane.candidateCount) {
    if (lane.stabilityCounter < 255) {
      lane.stabilityCounter++;
    }
  } else {
    lane.candidateCount = detected;
    lane.stabilityCounter = 1;
  }

  if (lane.stabilityCounter >= DEBOUNCE_THRESHOLD && lane.candidateCount != lane.confirmedCount) {
    int prev = lane.confirmedCount;
    lane.confirmedCount = lane.candidateCount;
    publishDeltaEvent(door, row, col, prev, lane.confirmedCount, distMm);
  }
}

void initSensorOnChannel(TwoWire &wirePort, uint8_t muxAddr, uint8_t ch) {
  selectMuxChannel(wirePort, muxAddr, ch);
  if (tofSensor.begin(0x29, wirePort)) {
    tofSensor.setResolution(8 * 8);
    tofSensor.setRangingFrequency(15);
    tofSensor.startRanging();
  }
  disableMux(wirePort, muxAddr);
}

void pollSensorOnChannel(TwoWire &wirePort, uint8_t muxAddr, uint8_t ch, int door, int row, int leftCol, int rightCol) {
  selectMuxChannel(wirePort, muxAddr, ch);
  if (tofSensor.isDataReady()) {
    if (tofSensor.getRangingData(&measurementData)) {
      float leftVals[4];
      float rightVals[4];
      for (int i = 0; i < 4; i++) {
        leftVals[i]  = (float)measurementData.distance_mm[LEFT_ZONE_INDICES[i]];
        rightVals[i] = (float)measurementData.distance_mm[RIGHT_ZONE_INDICES[i]];
      }
      float leftDist  = computeMedian4(leftVals);
      float rightDist = computeMedian4(rightVals);

      if (leftCol < M_COLS_PER_DOOR) {
        updateLane(door, row, leftCol, leftDist);
      }
      if (rightCol < M_COLS_PER_DOOR) {
        updateLane(door, row, rightCol, rightDist);
      }
    }
  }
  disableMux(wirePort, muxAddr);
}

// ============================================================================
// MAIN SETUP & LOOP
// ============================================================================
void setup() {
  Serial.begin(115200);
  Wire.begin(I2C0_SDA, I2C0_SCL, 400000);
  Wire1.begin(I2C1_SDA, I2C1_SCL, 400000);

  for (int d = 0; d < N_DOORS; d++) {
    for (int r = 0; r < N_ROWS_PER_DOOR; r++) {
      for (int c = 0; c < M_COLS_PER_DOOR; c++) {
        coolerInventory[d][r][c] = {0, 0, 0, EMPTY_TRACK_MM};
      }
    }
  }

  // Initialize all 42 dual-lane sensors (4 sensors per shelf across 12 shelves)
  // Bus 0 covers Doors 0 & 1 (8 shelves -> 32 sensor slots across 4 muxes)
  for (int s = 0; s < 8; s++) {
    uint8_t mux = MUX_BUS0_ADDRS[s / 2];
    uint8_t baseCh = (s % 2) * 4;
    for (int k = 0; k < 4; k++) {
      initSensorOnChannel(Wire, mux, baseCh + k);
    }
  }
  // Bus 1 covers Door 2 (4 shelves -> 16 sensor slots across 2 muxes)
  for (int s = 0; s < 4; s++) {
    uint8_t mux = MUX_BUS1_ADDRS[s / 2];
    uint8_t baseCh = (s % 2) * 4;
    for (int k = 0; k < 4; k++) {
      initSensorOnChannel(Wire1, mux, baseCh + k);
    }
  }

  setupWiFi();
  mqttClient.setServer(MQTT_BROKER, MQTT_PORT);
  mqttClient.setBufferSize(4096);
}

void loop() {
  if (!mqttClient.connected()) {
    reconnectMQTT();
  }
  mqttClient.loop();

  unsigned long now = millis();
  if (now - lastPollTime >= POLL_INTERVAL_MS) {
    lastPollTime = now;

    // Poll Doors 0 & 1 on Bus 0
    for (int s = 0; s < 8; s++) {
      int door = s / N_ROWS_PER_DOOR;
      int row  = s % N_ROWS_PER_DOOR;
      uint8_t mux = MUX_BUS0_ADDRS[s / 2];
      uint8_t baseCh = (s % 2) * 4;
      for (int k = 0; k < 4; k++) {
        pollSensorOnChannel(Wire, mux, baseCh + k, door, row, k * 2, k * 2 + 1);
      }
    }

    // Poll Door 2 on Bus 1
    for (int s = 0; s < 4; s++) {
      int door = 2;
      int row  = s;
      uint8_t mux = MUX_BUS1_ADDRS[s / 2];
      uint8_t baseCh = (s % 2) * 4;
      for (int k = 0; k < 4; k++) {
        pollSensorOnChannel(Wire1, mux, baseCh + k, door, row, k * 2, k * 2 + 1);
      }
    }
  }

  if (now - lastSnapshotTime >= SNAPSHOT_INTERVAL_MS) {
    lastSnapshotTime = now;
    publishFullSnapshot();
  }
}
