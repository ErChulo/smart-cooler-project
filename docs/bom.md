# Bill of materials and price sources

## Price status

The price check was made on **30 November 2026**. Prices are in USD. The workbook uses the listed one-unit price or one full pack price. It does not apply quantity discounts. A listing price is not a supplier quote. Prices, availability, tax and shipping can change. Check each item before purchase.

**The workbook is not a complete purchase budget.** A row marked `QUOTE REQUIRED` has no verified manufacturer price. It is not free. The total shows `INCOMPLETE` while a required row, tax, shipping or labor value is unknown. The known hardware subtotal is only a partial sum.

## Manufacturer listings

| BOM item | Manufacturer or brand owner and part | Listed price | Unit | Status at check |
|---|---|---:|---|---|
| Glide | [Display Technologies VISINVEAU](https://displaytechnologies.com/sku/VISINVEAU) | $199.99 | Carton of 6 nine-lane glides | Listed in stock. Confirm the part and shelf fit. |
| Optical sensor | [Adafruit VL53L5CX, ID 6503](https://www.adafruit.com/product/6503) | $19.95 | One breakout | Out of stock. The sensor chip is made by ST; this is Adafruit's breakout price. |
| I2C multiplexer | [Adafruit TCA9548A breakout, ID 2717](https://www.adafruit.com/product/2717) | $6.95 | One breakout | Listed in stock. |
| Controller | [Adafruit ESP32-S3 Feather, ID 5323](https://www.adafruit.com/product/5323) | $17.50 | One board | Out of stock. This is an Adafruit board with an Espressif chip. It replaces the earlier DevKit listing for this estimate. Check GPIO, firmware memory and power. |
| Load-cell amplifier | [SparkFun HX711 breakout, SEN-13879](https://www.sparkfun.com/sparkfun-load-cell-amplifier-hx711.html) | $4.95 | One breakout | The page showed 2 in stock. The chip is made by another manufacturer; this is SparkFun's breakout price. |

**Correction:** The old optical sensor link, Adafruit 5425, is for a **VL53L4CX**, not a VL53L5CX. It is not the sensor used in this estimate. The correct linked breakout is ID 6503. The old controller link, ID 5312, was no longer stocked at the time of the check. The old cable link, ID 4397, is a 150 mm QT-to-female-header cable, not a 300 mm QT-to-QT cable.

## Items without a verified manufacturer price

These rows remain `QUOTE REQUIRED` in the workbook. The reference listings below are **reseller prices**, not verified direct manufacturer prices. They are not included in the workbook price cells.

| BOM item | Status and reference |
|---|---|
| Door contact | Manufacturer not established. [Adafruit 375](https://www.adafruit.com/product/375) listed $3.95 each as a seller. Confirm manufacturer, moisture rating and mounting. |
| Power supply | The manufacturer is Raspberry Pi. [Adafruit 4298](https://www.adafruit.com/product/4298) listed $8.74 each as a reseller. No direct manufacturer price was verified. Check certification, plug and current. |
| Load cell | Manufacturer not established. [SparkFun SEN-14729, TAL220B 5 kg](https://www.sparkfun.com/load-cell-5kg-straight-bar-tal220b.html) listed $15.50 each as a seller; the old link did not resolve. Confirm manufacturer, capacity and overload protection. |
| Optical cable per sensor | Manufacturer not established. [Adafruit 5384](https://www.adafruit.com/product/5384) listed $1.25 each as a seller for a 300 mm QT-to-QT cable. It is not a direct plug-in connection to the numbered downstream pins of mux 2717. Add the required terminations, and test length, voltage and bus capacitance. |
| Wire and connectors | Select parts and obtain manufacturer prices. |
| External enclosure and fusing | Select parts and obtain manufacturer prices. |
| Print material and fasteners | Select material and fasteners and obtain manufacturer prices. |
| Manual rail, stops and locks | The mechanism is not specified. Obtain a parts list and quotes. |
| Load platforms and overload stops | The mechanism is not specified. Obtain a parts list and quotes. |
| Glide bar clips and mounts | The design is not complete. Obtain a parts list and quotes. |
| Removable cable connection | Select a connector with the required temperature and moisture ratings. Obtain a manufacturer price. |

## Use the workbook

Open `alternative_bom.xlsx` in an application that recalculates spreadsheet formulas. It has two sheets:

- **Inputs:** Set levels N, lanes per level M, door switches, number of six-packs, pack price, labor hours and rate, tax fraction, shipping, contingency, number of instrumented glides G, and maximum lanes per glide P. The default N=4 and M=9 describe an example, not the measured cooler. The glide pack count is a manual input; check that it covers the layout.
- **BOM:** Each row has a price, quantities, extended costs and a link. The four cost columns represent the back-wall grid, manual moving bar, weight system and glide-mounted bars. Replace `QUOTE REQUIRED` with a quoted unit price after you select the actual part. Enter zero only when you have confirmed that the item is free or not required. A zero quantity means that the item is not used by that option.

`Known hardware subtotal (partial)` adds numeric line costs only. It is not a total if a required line is unknown. Contingency and tax are calculated from that subtotal. The final total remains `INCOMPLETE` until all required line prices and labor, tax and shipping inputs are numeric. Check tax rules; the model taxes hardware only. It excludes recurring costs, tools and permits. The model applies the same labor and shipping inputs to all options. Save a separate copy for each option if those costs differ. Check supplier pack sizes and quantity discounts before ordering.

## Quantity rules and limits

The fixed optical options use N × M sensors; the manual bar uses M. The wall grid budgets ceil(N × M / 8) muxes. The glide-mounted design budgets G × ceil(P / 8) muxes, one removable connection and one mount per glide. This can overestimate muxes when glides have unequal lane counts. The controller count assumes at most eight mux addresses per bus. The weight option budgets one cell and amplifier per lane and one controller per eight lanes. These are estimates, not proof of fit, timing, current, GPIO count, scan speed, power or electrical compatibility. The model does not verify that G × P covers N × M lanes, or that the pack count covers G. Check both conditions. The named mux has header pins on its downstream channels; the selected cable needs terminations. Verify all parts in a pilot.

To regenerate the workbook, install `openpyxl` in a virtual environment and run `python tools/build_bom.py`. This replaces all edited values. Save a copy of your estimates first.
