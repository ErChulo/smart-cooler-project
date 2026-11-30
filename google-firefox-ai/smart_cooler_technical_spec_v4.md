# Technical Specification: Smart Cooler Real-Time Inventory System (v4.1)

**Target Hardware:** Vortex VA-3GDR-B 3-Door Reach-In Cooler + Display Technologies 20 oz Visi-Slide Glides (7-Deep)  
**Scope:** Real-Time Lane-Level Beverage Inventory Tracking (Inventory-Only Baseline)

---

## 1. Preliminary Discovery Questions for the Store Owner

Before ordering full-scale hardware, confirm the following operational parameters during the site walk:

1. **Active Shelf Count (`N_rows`):** Does the store use all **4 included shelves per door** (12 total), or remove 1 shelf per door to accommodate taller 20 oz bottles?
2. **Primary Packaging Mix:** Are the lanes stocked primarily with **aluminum cans**, **opaque-label PET bottles**, or **clear/translucent bottles**? *(Clear PET bottles require cross-lane optical reflection calibration).*
3. **Restocking Workflow:** Do staff restock by sliding drinks in from the front glass door, or by pulling the Visi-Slide trays out?
4. **Washdown & Cleaning Routine:** How frequently are shelves removed for deep cleaning, and are they wiped down in place or washed in a sink?
5. **Alert & Dashboard Preferences:** Where does the owner want low-stock alerts delivered (web dashboard, SMS/WhatsApp, email, or POS export)?
6. **Power & Wi-Fi Access:** Is there an accessible 120V outlet near the cooler top shroud, and does 2.4 GHz Wi-Fi reach the back of the unit?

---

## 2. Architecture Evaluation & Winner Justification

Four architectures were evaluated across cost, sensing accuracy, cold-chamber durability, and ease of installation:

| Architecture | Sensor Count | Est. Cost | Mechanical Reliability | Ease of Build & Ops | Verdict |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. Hybrid Glide-Edge Bar (Dual-Lane VL53L5CX)** | **48** | **~$1,458** | **High** (No moving parts) | **High** (1 plug per shelf) | **WINNER** |
| **2. 1-to-1 Glide-Edge Bar (VL53L1X)** | 84 | ~$1,720 | High (No moving parts) | High (1 plug per shelf) | Runner-Up |
| **3. Fixed Backwall Grid (N × M)** | 48–84 | ~$1,510 | Medium (Alignment shifts if shelf moves) | Medium | Rejected |
| **4. Moving Vertical Axis (M Cols + Motor)** | 21 + motors | ~$980 | Low (Belts/grease stiffen at 35°F) | Low (Complex mechanics) | Rejected |

### Why the Hybrid Glide-Edge Sensor Bar Wins
1. **Zero Rear-Clearance Conflict:** A 7-deep 20 oz Visi-Slide is **21.0" (533.4 mm)** deep inside a ~24.5" usable interior depth, leaving ~3.5" at the rear. Clipping a low-profile PETG sensor bar directly onto the rear crossbar of the Visi-Slide keeps the optical axis **permanently parallel** to the gravity track regardless of shelf tilt angle (`~8°`).
2. **50% Sensor Reduction via Multi-Zone ToF:** Because each 20 oz lane has a pitch of **~3.10" (78.7 mm)**, a single **VL53L5CX** (63° diagonal FoV, 8×8 zones) centered behind two adjacent lanes captures independent depth zones for both the left and right lanes without crosstalk.
3. **Zero Moving Parts in Cold Air:** Unlike a motorized vertical gantry, solid-state ToF sensors have no belts, bearings, or limit switches to freeze or jam in a 33°F–41°F condensing environment.
4. **Tool-Free Shelf Removal:** Using one **JST-JWPF 4-pin waterproof quick-disconnect** per shelf allows employees to unplug and pull out an entire 7-lane tray for cleaning in seconds.

---

## 3. Primitive & Calculated System Variables

### Primitive Variables (Site & Hardware Inputs)
* `N_doors = 3`: Number of glass doors on the Vortex VA-3GDR-B.
* `N_rows = 4`: Active shelves per door.
* `M_cols = 7`: 20 oz Visi-Slide lanes wide per shelf.
* `D_cans = 7`: Maximum 20 oz units deep per lane.
* `W_lane = 78.7 mm`: Center-to-center lane pitch (~2.96" inner width + divider).
* `L_glide = 533.4 mm`: 7-deep Visi-Slide track length (21.0").
* `d_rear = 25.0 mm`: Optical standoff from sensor lens to the 7th (rear) unit.
* `d_empty = 560.0 mm`: Distance threshold indicating an empty lane (`0` units).
* `Spare_Factor = 5%`: Hardware spare buffer for field maintenance.

### Calculated Variables
* `Total_Shelves = N_doors × N_rows = 12 shelves`
* `Total_Lanes = Total_Shelves × M_cols = 84 lanes`
* `Total_Capacity = Total_Lanes × D_cans = 588 beverages`
* `Sensors_Per_Shelf = ceil(M_cols / 2) = 4 VL53L5CX sensors`
* `Total_ToF_Sensors = Total_Shelves × Sensors_Per_Shelf = 48 sensors` *(+3 spares = 51)*
* `Total_Muxes = ceil(Total_ToF_Sensors / 8) = 6 TCA9548A boards` *(+1 spare = 7)*

---

## 4. Optical Zone Mapping & Distance-to-Count Algorithm

Each `VL53L5CX` outputs an 8×8 array (`64` zones, indexed `0..63`) at 15 Hz:
* **Left Lane Zones:** Indices `[25, 26, 33, 34]` (center-left 2×2 cluster).
* **Right Lane Zones:** Indices `[29, 30, 37, 38]` (center-right 2×2 cluster).

For each lane, the firmware computes the **4-zone median distance** (`d_med`) to reject stray reflections, then maps distance to discrete unit count (`0..7`):

```text
If d_med >= d_empty:
    Count = 0
Else:
    Count = clamp( round( (d_empty - d_med) / 75.2 ), 0, 7 )
```

A **3-sample debounce filter** (`750 ms` at `250 ms` poll interval) prevents transient hand reaches during customer shopping or staff restocking from triggering false inventory deltas.

---

## 5. Electrical & Moisture-Hardening Specifications

* **Dual I²C Bus Topology:** The `ESP32-S3` drives **Bus 0** (`GPIO 8/9`, 4 Muxes at `0x70`–`0x73`) for Doors 1 & 2, and **Bus 1** (`GPIO 10/11`, 2 Muxes at `0x70`–`0x71`) for Door 3 at `400 kHz`.
* **Conformal Coating:** All sensor PCBs and multiplexer boards must be coated with **MG Chemicals 422C Silicone Conformal Coating** to prevent condensation shorts during compressor defrost cycles. Keep optical emitter/collector lenses masked during application.
* **3D-Printed Enclosures:** Print all rear-lip snap bars and multiplexer housings in **PETG** (not PLA, which becomes brittle at 35°F).

---

## 6. Glossary of Non-Standard Project Terms

* **Cosine Alignment Correction:** Geometric adjustment (`d_true = d_measured × cos(θ)`) applied when a Time-of-Flight beam strikes a target at an angle rather than perpendicular to the shelf axis.
* **Dual-Lane Zone Splitting:** Partitioning a single 8×8 multi-zone ToF sensor's field of view into left and right sub-grids so one sensor monitors two adjacent beverage tracks.
* **Glide-Edge Bar:** A rigid, custom 3D-printed PETG channel that snaps onto the rear lip of a gravity-fed Visi-Slide tray to hold optical sensors parallel to the slide slope.
* **I²C Address Collision:** A bus conflict occurring when multiple identical sensors share the same fixed hardware address (`0x29`), resolved using `TCA9548A` 8-channel multiplexers.
* **Live Delta Event:** An event-driven MQTT message published immediately when a lane's confirmed stock count changes (e.g., `-1` customer purchase or `+4` restock), minimizing network bandwidth compared to continuous streaming.
* **Primitive vs. Calculated Variables:** Primitive variables are direct physical measurements or client inputs (such as shelf count `N_rows`), whereas calculated variables are derived formulas (such as total sensor count) used to auto-scale the BOM.
* **Visi-Slide:** A commercial gravity-fed polypropylene shelf organizer manufactured by Display Technologies that uses angled tracks and a front retaining ring to slide beverages forward automatically.
