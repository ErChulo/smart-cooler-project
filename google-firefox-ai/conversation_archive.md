# Engineering Decision Record & Conversation Archive
**Project:** Smart Cooler Inventory System (`ErChulo/smart-cooler-project`)  
**Target Hardware:** Vortex VA-3GDR-B (3-Door Merchandiser) + Display Technologies 20 oz Visi-Slide Gravity Glides (7 Cans Deep)  
**Date:** November 30, 2026  

---

## 1. Executive Summary
This archive preserves the full engineering progression, hardware discoveries, architecture comparisons, and final system specifications generated during the design review of the **Smart Cooler Inventory Control System**.

The project evolved from initial sensor selection to a fully specified, moisture-hardened **Hybrid Glide-Edge Sensor Bar** architecture using dual-lane **VL53L5CX 8×8 Time-of-Flight (ToF)** sensors, **TCA9548A I²C multiplexers**, and **ESP32-S3** microcontrollers.

---

## 2. Progression of Design Decisions

### Phase 1: Initial Sensor Exploration
* **Candidates Evaluated:**
  * *Temperature & Cooling:* ThermoWorks SPOT, BEEP Mini Dual-Zone, Dixell/Carel replacement thermistor probes, Cool-A-Zone water level sensors.
  * *Inventory & Weight:* Pololu/SparkFun VL53L5CX 8×8 ToF sensors, DFRobot HX711 1 kg load cell kits.
* **Outcome:** Optical Time-of-Flight (ToF) ranging was selected over load cells to avoid mechanical creep, calibration drift, and per-lane strain gauge wiring complexity inside condensing cooler air.

### Phase 2: Mechanical & Optical Architecture Comparison
Three baseline mechanical topologies were evaluated across hardware cost, operational efficiency, and ease of build:
1. **$N \times M$ Backwall Fixed Grid:**
   * *Pros:* Zero moving parts, static trunk harness, untouched during shelf cleaning.
   * *Cons:* Requires rear clearance behind glides and angular alignment to match tilted gravity shelves.
2. **$M$ Columns on Moving Vertical Axis:**
   * *Pros:* Cuts sensor count by a factor of $N$.
   * *Cons:* Introduces stepper motors, belts, rails, and homing switches into a cold, condensing environment; slow scan cycles; single-point mechanical failure risk.
3. **$N \times M$ Grid Mounted Directly on Glides:**
   * *Pros:* Sensor axis remains permanently parallel to the glide track; close-range optical geometry.
   * *Cons:* Requires waterproof quick-disconnects per shelf so staff can remove glides for cleaning/restocking.

### Phase 3: Hardware-Specific Constraints (Vortex VA-3GDR-B + 20 oz Visi-Slide)
* **Cooler Model:** Vortex VA-3GDR-B (3-door glass merchandiser, 12 shelves total across 3 doors, operating at 33°F–45°F with automatic electric defrost).
* **Glide Model:** Display Technologies 20 oz Visi-Slide gravity-fed glides configured at **7 cans deep** (~21" depth via breakaway tab, ~2.96" inside lane width, ~3.1" total lane pitch).
* **Key Geometric Findings:**
  * A 21" glide inside the ~24"–25" usable interior shelf depth recovers ~3"–4" (7.5–10 cm) of rear clearance, making backwall mounting physically possible, **however**, because Visi-Slide trays sit at an adjustable downward tilt, a stationary backwall sensor requires tilt calibration every time a shelf height is adjusted.
  * Across ~22"–23.5" usable shelf width per door, **7 lanes wide** fit cleanly per door ($3 \text{ doors} \times 4 \text{ shelves} \times 7 \text{ lanes} = 84 \text{ total lanes}$).

### Phase 4: Final Winning Architecture — Hybrid Glide-Edge Sensor Bar
* **Design:** One rigid, 3D-printed PETG sensor bar clipped onto the rear lip of each Visi-Slide tray (12 bars total), paired with **1 VL53L5CX 8×8 multi-zone ToF sensor per 2 adjacent lanes** (4 sensors per shelf bar, 48 sensors total).
* **Why It Wins:**
  1. **Halves Sensor BOM Cost:** Using the 63° diagonal Field of View (FoV) of the VL53L5CX in 8×8 zone mode allows a single sensor centered behind a lane divider to independently read two adjacent lanes (Left Zones vs. Right Zones), reducing sensors from 84 to 48.
  2. **Locked Optical Geometry:** Because the bar clips directly to the rear crossbar of the Visi-Slide tray, the optical axis stays parallel to the 7-can track regardless of shelf tilt or height changes.
  3. **Serviceable & Moisture-Hardened:** Each shelf connects via a single 4-pin waterproof **JST-JWPF** quick-disconnect, allowing staff to remove entire trays for washing while protecting PCBs with silicone conformal coating.

---

## 3. Summary of Generated Project Artifacts
All deliverables were generated for commit into `https://github.com/ErChulo/smart-cooler-project`:
* `smart_cooler_technical_spec_v4.pdf` & `smart_cooler_technical_spec_v4.md` — Complete technical specification, store-owner discovery questions, primitive/calculated variables, distance-to-count math, and glossary.
* `smart_cooler_bom_v4.xlsx` — Formula-driven 3-tab Excel BOM (~$1,465.24 total / ~$17.44 per lane across 84 lanes) with editable site parameters and direct vendor purchase links.
* `smart_cooler_glide_bar.scad` — Parametric OpenSCAD code for the rear-lip snap bar, optical shrouds, dovetail bed-split joint, and splashproof TCA9548A enclosure.
* `smart_cooler_architecture.puml` — PlantUML system architecture diagram covering dual ESP32-S3 controllers, TCA9548A multiplexers, VL53L5CX sensors, DS18B20 temperature probes, and FastAPI backend.

---

## 4. Next Steps & Field Validation Checklist
1. **Confirm Store Constraints:** Verify active shelves per door ($N_{\text{rows}} = 4$ vs. $3$ for tall 20 oz bottles), packaging opacity (aluminum cans vs. clear PET bottles), and Wi-Fi signal inside/behind the steel cabinet.
2. **Single-Lane Bench Prototype:** Print one test bracket from `smart_cooler_glide_bar.scad`, wire one VL53L5CX to an ESP32-S3, and validate millimeter step thresholds across 0 to 7 cans before ordering full-cooler quantities.
3. **Commit Deliverables:** Place the generated `.md`, `.pdf`, `.xlsx`, `.scad`, and `.puml` files into the `docs/`, `cad/`, and root directories of `ErChulo/smart-cooler-project`.
