# Generalized Bill of Materials (BOM): N × M Smart Beverage Cooler Inventory System

Confirm a few details:

1. Cooler Layout & Physical Space

• Shelf & Lane Count: how many shelves high? how many lanes wide? are all shelves identical in depth and spacing?

• Space Behind the Racks: how much of open, unobstructed air space behind the back edge of every beverage glide so the sensor bars don't block cold air circulation or hit the back wall?

• Shelf Movement: Are the shelves fixed in place once set, or do your staff slide or adjust shelf heights frequently?

2. Cans, Glides & Restocking Workflow

• Can Sizes: Will every lane hold standard 12 oz cans (~66 mm wide), or do you mix in slim cans (like Red Bull/Michelob Ultra), 16 oz tallboys, or plastic bottles?

• Glide Type & Angle: Are all lanes gravity-fed angled glides where cans stand upright and slide forward, and are the plastic lane dividers clear, black, or white?

• How Staff Restock: Do your employees load new cans from the front door (pushing old cans back), or do you have a rear-loading walk-in cold vault where cases are stocked from behind? (If stocked from the rear, we can design the sensor bars to flip out of the way easily.)

3. Power, Connectivity & Cooler Environment

• Routing a Cable Out: Is there an existing drain plug, rubber grommet, or access port in the back/bottom of the cooler where we can run one thin low-voltage wire out to the main control box?

• Store Wi-Fi: Does your store Wi-Fi reach reliably right up to the outside of this cooler?

• Defrost & Cleaning: Do you ever hose down or steam-clean the inside of this cooler, or is it wiped down by hand?

Once you confirm these details, we can:
- Adjust our 3D-printed brackets and software settings if you have mixed can sizes or rear-loading shelves

- Do a quick 15-minute measurement check on one shelf to lock in the exact dimensions before building the full shelf kit

---

## 1. Primitive Variables & Derived Engineering Parameters

Every hardware quantity in this BOM is computed strictly from **five physical measurements (primitive inputs)** taken from the target cooler. No fixed shelf count, lane count, or rear depth is assumed.

### A. Primitive Input Variables (Measured on Site)
| Symbol | Variable Name | Unit | Description & How to Measure |
| :--- | :--- | :---: | :--- |
| **N** | **Shelf Count (Rows)** | shelves | Number of vertical shelves in the cooler to be instrumented. |
| **M** | **Lane Count per Shelf (Columns)** | lanes | Number of side-by-side beverage lanes across the width of a single shelf. |
| **D_door** | **Cooler Door Count** | doors | Number of independent hinged or sliding glass doors requiring open/close state detection. |
| **d_rear** | **Rear Clearance Depth** | mm | Unobstructed air gap between the rear edge of the beverage glide and the back wall of the cooler. |
| **W_lane** | **Lane Pitch Width** | mm | Center-to-center width of a single beverage lane (typically `~72–76 mm` for standard 12 oz cans). |

### B. Derived Sizing Variables (Calculated from Primitives)
| Symbol | Derived Quantity | Formula | Engineering Basis |
| :--- | :--- | :--- | :--- |
| **L_total** | **Total Tracked Lanes** | `N × M` | Total individual beverage lanes monitored across the entire cooler. |
| **W_usable** | **Usable Horizontal Sensor Span** | `0.704 × d_rear` | The VL53L5CX has a `45°` horizontal FoV (`full width = 2 × d_rear × tan(22.5°) ≈ 0.828 × d_rear`). Applying a `15%` edge-guard margin (`0.828 × 0.85 = 0.704`) avoids lane-divider glare. |
| **C_lanes** | **Lanes Covered per Sensor** | `max(1, min(3, floor(W_usable / W_lane)))` | Number of adjacent lanes cleanly covered by one sensor at distance `d_rear` (capped at `3` lanes max to preserve angular resolution). |
| **S_row** | **Sensors per Shelf (Row)** | `ceil(M / C_lanes)` | Number of VL53L5CX sensors mounted along a single 3D-printed shelf bar. |
| **S_total** | **Total Sensors in Cooler** | `N × S_row` | Total VL53L5CX sensor breakouts required across all `N` shelves. |
| **K_mux** | **Total 8-Channel I2C Multiplexers** | `ceil(S_total / 8)` | Each TCA9548A multiplexer isolates up to `8` downstream sensors on separate channels. |
| **K_mcu** | **Total ESP32-S3 Controllers** | `ceil(K_mux / 8)` | One I2C bus supports up to `8` TCA9548A multiplexers (`0x70–0x77`, or `64` sensors max per controller). |

### Rear-Clearance Coverage Reference (`W_lane = 75 mm`)
* **Tight Clearance (`d_rear < 107 mm`):** `C_lanes = 1` → **1 sensor per lane** (`S_row = M`).
* **Medium Clearance (`107 mm ≤ d_rear < 213 mm`):** `C_lanes = 1` to `2` → At `d_rear ≥ 107 mm`, `W_usable ≥ 75 mm`; at `d_rear ≥ 213 mm`, `W_usable ≥ 150 mm` (`2` lanes). *(Note: Using `round(W_usable / W_lane)` instead of `floor` allows 2-lane coverage starting at `d_rear ≈ 110–130 mm` when outer zones clip only the extreme outer lane walls).*
* **Deep Clearance (`d_rear ≥ 320 mm`):** `C_lanes = 3` → **1 sensor covers 3 adjacent lanes** (`S_row = ceil(M / 3)`).

---

## 2. Generalized Bill of Materials (BOM)

### Category A: Core Sensing & Control Electronics
| Item | Qty Formula | Unit Est. (USD) | Specifications & Verified Supplier Links |
| :--- | :---: | :---: | :--- |
| **Multi-Zone ToF Sensor Breakout** | `S_total` | $6.50 – $9.95 | **STMicroelectronics VL53L5CX** (8×8 zone, 45°×45° FoV). Order all units from one vendor for identical PCB dimensions:<br>• [SparkFun Qwiic VL53L5CX](https://www.sparkfun.com/products/18642)<br>• [Pololu VL53L5CX Carrier](https://www.pololu.com/product/3417)<br>• [Adafruit VL53L5CX STEMMA QT](https://www.adafruit.com/product/5425) |
| **8-Channel I2C Multiplexer** | `K_mux` | $2.50 – $6.95 | **TCA9548A** I2C Multiplexer with `A0–A2` address jumpers:<br>• [Adafruit TCA9548A Breakout](https://www.adafruit.com/product/2717)<br>• [SparkFun Qwiic Mux Breakout](https://www.sparkfun.com/products/16784) |
| **Main Wi-Fi Microcontroller** | `K_mcu` | $8.00 – $15.00 | **ESP32-S3 DevKitC-1** (mounts outside cold box; supports up to 64 sensors per board):<br>• [Adafruit ESP32-S3 DevKitC-1](https://www.adafruit.com/product/5312)<br>• [SparkFun Thing Plus ESP32-S3](https://www.sparkfun.com/products/20408) |
| **Cooler Door Reed Switch** | `D_door` | $2.50 – $5.00 | **Normally-Open (NO) Wired Magnetic Reed Switch** (triggers scan when door closes):<br>• [Adafruit Magnetic Contact Switch](https://www.adafruit.com/product/375) |
| **5V Regulated Power Supply** | `K_mcu` | $8.00 – $12.00 | **5V 2.5A–3A USB-C Power Supply** (1 per ESP32-S3 controller):<br>• [Adafruit 5V 3A USB-C PSU](https://www.adafruit.com/product/4298) |

### Category B: Wiring, Connectors & Cold-Environment Protection
| Item | Qty Formula | Unit Est. (USD) | Specifications & Verified Supplier Links |
| :--- | :---: | :---: | :--- |
| **Sensor-to-Mux Patch Cables** | `S_total` | $0.95 – $1.50 | **4-Pin Qwiic / STEMMA QT Cables** (200–500 mm, matching `d_rear` + shelf routing):<br>• [SparkFun Qwiic Cable Kit](https://www.sparkfun.com/products/15081)<br>• [Adafruit STEMMA QT 300mm Cable](https://www.adafruit.com/product/4397) |
| **Main I2C Trunk Cable** | `ceil((N × 0.5) + 3)` meters | $0.80 / m | **22–24 AWG 4-Conductor Stranded Wire** (routes I2C bus between `K_mux` boxes and external `K_mcu`):<br>• [Adafruit Silicone Cover Stranded Wire](https://www.adafruit.com/product/1970) |
| **Silicone Conformal Coating** | `ceil(S_total / 40)` bottles | $14.00 – $18.00 | **Moisture-Barrier PCB Coating** (protects sensors & muxes against 33–38°F condensation; keep lens clear):<br>• [MG Chemicals 422C Silicone Coating](https://www.amazon.com/dp/B008O9YIV6) |
| **Decoupling Capacitors** | `ceil(K_mux / 2)` pcs | $0.25 / pc | **100 µF 16V Electrolytic Capacitors** (placed across `3.3V` and `GND` at every second mux to prevent boot brownouts):<br>• [Adafruit 100uF 16V Capacitor Pack](https://www.adafruit.com/product/2193) |
| **Multiplexer Project Boxes** | `K_mux` | $2.50 – $4.00 | **Small Snap-Lid ABS Enclosures** (`~55 × 35 × 20 mm`) to shield each TCA9548A inside the cooler:<br>• [Hammond 1551 Mini ABS Enclosure](https://www.digikey.com/en/products/filter/boxes/594) |

### Category C: Mechanical Mounting & 3D Printing Supplies
| Item | Qty Formula | Unit Est. (USD) | Specifications & Verified Supplier Links |
| :--- | :---: | :---: | :--- |
| **Cold-Rated 3D Filament** | `ceil(N / 12)` spools | $18.00 – $25.00 | **1.75 mm PETG Filament (1 kg spool)** to print `N` rigid shelf sensor bars (avoid PLA, which embrittles in cold):<br>• [Prusament PETG 1kg](https://www.prusa3d.com/category/prusament-petg/)<br>• [Polymaker PolyLite PETG 1kg](https://www.amazon.com/dp/B08Q7R534G) |
| **Sensor Mounting Screws** | `4 × S_total` screws | $7.00 / 100-pack | **M2.5 × 6 mm Stainless Steel Pan-Head Screws** (4 per sensor breakout):<br>• [Amazon M2.5 Stainless Screw Assortment](https://www.amazon.com/dp/B0714FLXND) |
| **Shelf Bar Fasteners** | `2 × N` ties/strips | $9.00 / pack | **Cold-Rated Nylon Zip-Ties (8")** and/or **3M VHB Heavy-Duty Mounting Tape** (`2 × N` anchor points):<br>• [3M VHB Heavy Duty Mounting Tape](https://www.amazon.com/dp/B007Y7H5EE) |

---

## 3. Total Estimated Budget Formula
```text
Total Estimated BOM (USD) ≈
    (S_total × $8.00)           // Sensors
  + (K_mux   × $4.50)           // Multiplexers
  + (K_mcu   × $20.00)          // ESP32-S3 + 5V PSU
  + (D_door  × $3.50)           // Door reed switches
  + (S_total × $1.25)           // Qwiic / sensor cables
  + (K_mux   × $3.25)           // Mux enclosures + capacitors
  + (ceil(S_total / 40) × $16)  // Conformal coating
  + (ceil(N / 12) × $22)        // PETG filament spools
  + $22.00                      // Trunk wire, M2.5 screws & VHB/zip-ties
```
