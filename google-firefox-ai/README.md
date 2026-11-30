# Smart Cooler Real-Time Inventory System (v4.1)

Real-time beverage lane inventory tracking for commercial glass-door reach-in merchandisers (**Vortex VA-3GDR-B**) outfitted with **Display Technologies 20 oz Visi-Slide** gravity-fed glides (7 units deep).

## System Overview

* **Target Cooler:** Vortex VA-3GDR-B (3 doors × 4 shelves × 7 lanes = **84 monitored lanes**, up to **588 units** capacity).
* **Selected Architecture:** **Hybrid Glide-Edge Sensor Bar** using dual-lane **VL53L5CX** 8×8 multi-zone Time-of-Flight (ToF) sensors clipped to the rear crossbar of each Visi-Slide tray.
* **Key Benefits:**
  * **Zero Moving Parts:** Eliminates belts, rails, and stepper motors that fail in cold, condensing cooler air.
  * **Half the Sensor Count:** One 64-zone VL53L5CX covers 2 adjacent 20 oz lanes simultaneously (48 sensors total including spares).
  * **Frictionless Maintenance:** Each shelf connects via a single **JST-JWPF 4-pin waterproof quick-disconnect**, allowing store staff to remove trays for cleaning without tools.

---

## Repository Structure

```text
smart-cooler-project/
├── .github/
│   └── workflows/
│       └── smart_cooler_ci.yml          # CI/CD: OpenSCAD STL build, PlantUML & firmware check
├── cad/
│   └── smart_cooler_glide_bar.scad      # Parametric PETG rear-lip snap bar & mux enclosure
├── docs/
│   ├── smart_cooler_architecture.puml   # System wiring & data-flow architecture diagram
│   ├── smart_cooler_technical_spec_v4.md  # Complete engineering specification & glossary
│   ├── smart_cooler_technical_spec_v4.pdf # Printable PDF technical specification
│   ├── client_discovery_checklist.pdf   # One-page store owner walk-through questionnaire
│   └── conversation_archive.md          # Engineering decision log
├── firmware/
│   └── smart_cooler_firmware.ino        # ESP32-S3 dual-bus I2C + MQTT delta firmware
├── smart_cooler_bom_v4.xlsx             # Formula-driven BOM with supplier links & pricing
└── README.md                            # Setup & wiring guide
```

---

## ESP32-S3 Wiring & Pinout

### Microcontroller Pin Assignments

| Signal | ESP32-S3 GPIO | Destination | Notes |
| :--- | :--- | :--- | :--- |
| **I2C Bus 0 SDA** | `GPIO 8` | Multiplexers `0x70`–`0x73` | Covers Doors 1 & 2 (Shelves 1–8) |
| **I2C Bus 0 SCL** | `GPIO 9` | Multiplexers `0x70`–`0x73` | 400 kHz Fast-Mode I2C |
| **I2C Bus 1 SDA** | `GPIO 10` | Multiplexers `0x70`–`0x71` | Covers Door 3 (Shelves 9–12) |
| **I2C Bus 1 SCL** | `GPIO 11` | Multiplexers `0x70`–`0x71` | 400 kHz Fast-Mode I2C |
| **3.3V / 5V Power** | `VIN / 3V3` | Mean Well 5V 6A PSU | Dedicated regulated power rail |

### TCA9548A Multiplexer Address Jumpers

| I2C Bus | Mux ID | A2 | A1 | A0 | Hex Address | Assigned Shelves |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Bus 0** | Mux 0 | GND | GND | GND | `0x70` | Door 1, Shelves 1 & 2 |
| **Bus 0** | Mux 1 | GND | GND | VCC | `0x71` | Door 1, Shelves 3 & 4 |
| **Bus 0** | Mux 2 | GND | VCC | GND | `0x72` | Door 2, Shelves 1 & 2 |
| **Bus 0** | Mux 3 | GND | VCC | VCC | `0x73` | Door 2, Shelves 3 & 4 |
| **Bus 1** | Mux 4 | GND | GND | GND | `0x70` | Door 3, Shelves 1 & 2 |
| **Bus 1** | Mux 5 | GND | GND | VCC | `0x71` | Door 3, Shelves 3 & 4 |

### Shelf Quick-Disconnect Pinout (`JST-JWPF 4-Pin`)

1. **Pin 1 (Red):** `3.3V` Sensor VCC
2. **Pin 2 (Black):** `GND` Common Ground
3. **Pin 3 (Blue):** `SDA` Multiplexed Data Line
4. **Pin 4 (Yellow):** `SCL` Multiplexed Clock Line

---

## Quick Start Deployment

1. **Site Discovery:** Complete `docs/client_discovery_checklist.pdf` during the store walk to verify active shelf count (`N_rows`) and beverage packaging (cans vs. clear bottles).
2. **3D Printing:** Slice `cad/smart_cooler_glide_bar.scad` in **black PETG** (0.2 mm layer height, 30% infill) to avoid cold-temperature brittleness.
3. **Moisture Hardening:** Brush all `VL53L5CX` and `TCA9548A` PCBs with **MG Chemicals 422C** silicone conformal coating, keeping the optical sensor window completely clear.
4. **Firmware Flash:** Update `WIFI_SSID`, `WIFI_PASSWORD`, and `MQTT_BROKER` in `firmware/smart_cooler_firmware.ino` and flash via Arduino IDE or PlatformIO (`esp32s3`).

---

## Sample MQTT Telemetry Payloads

**Live Lane Delta Event (`coolers/vortex_va3gdr_01/delta`):**
```json
{
  "cooler_id": "vortex_va3gdr_01",
  "event": "inventory_delta",
  "door": 1,
  "shelf": 2,
  "lane": 4,
  "prev": 7,
  "count": 6,
  "delta": -1,
  "dist_mm": 101.4
}
```
