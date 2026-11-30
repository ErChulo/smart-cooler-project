# Glide-mounted optical inventory design

## Purpose and status

This is a **concept for comparison**, not a tested build. It is separate from the back-wall grid. Both concepts use one optical distance sensor per lane. The difference is the sensor mount and service connection. The glide-mounted bar moves with its glide. It can keep its alignment when staff remove or adjust that glide. It does not prove better accuracy. A sensor may see a divider, hand, gap, moisture, or an incorrect can surface in either design.

## Layout and operation

```text
BACK OF COOLER                                  FRONT / CUSTOMER
  detachable bar on each glide                       front ring
  [sensor 1] ---> lane 1:    last can ... first can [stop]
  [sensor 2] ---> lane 2:    last can ... first can [stop]
        ...
  [sensor P] ---> lane P:    last can ... first can [stop]
          | sensor cables
       [mux group on or near the bar]
          | detachable low-voltage connection
       [controller outside cooler] -> [inventory service] -> [store display]
```

This is a top-view concept. The arrows show the intended sight direction, not a confirmed optical field. Each sensor measures the distance to the rear-most can or to a tested empty reference. The service converts a stable, valid range to a lane count with a calibration table. The table is specific to the sensor, lane, can type, glide slope, and mount. A gap between cans or a can placed behind the expected line can make the range-to-count conversion wrong. The sensor does not identify the product. Assign one product to each lane in the planogram.

Poll all lanes periodically and after a door closes. Do not promise a particular update time until the full bus and scan sequence are tested. Mark a lane **unknown** when its signal is invalid, obscured, out of range, disconnected, or not yet calibrated. Mark the last reading **stale** when communication stops or a scan is overdue. Show the count, status, and time of the last valid scan. A manual count must be available for correction. Recheck after a refill, a power loss, or a glide replacement.

## Mechanical concept

1. Put one sensor at the rear of each lane, with a clear view along that lane. Confirm its height and orientation on the actual glide and can. The rear may not have enough room for a bar or sensor.
2. Use a removable bar with retainers that do not damage the glide. The bracket in `cad/sensor_bracket.scad` is a generic test plate, not a finished glide mount. Do not print it for installation without checking the selected board and glide.
3. Fix the sensor cables to the bar with strain relief. Use a removable, keyed connection for each glide assembly. Protect both halves from moisture and cleaning. Confirm the temperature and ingress ratings of the selected parts.
4. Keep the bar, cables and enclosures clear of cans, door movement, shelf supports, fans and drains. Do not drill the cooler or trap a cable in a door seal. Obtain the approval of a qualified refrigeration technician for routing and power work.
5. A glide must be removable for cleaning. Disconnect its power and cable as specified by the final electrical design. Inspect the mount and recalibrate or verify the count after installation.

The Visi-Slide sections and a 24.3 in depth break are shown as a planning example in `cad/cooler_layout.scad`. They are not verified to fit the actual shelves. The glide needs an angled shelf for gravity feed. The example model is flat and does not show a validated mount. The `sensors` view uses symbols for the wall-grid concept; it is **not** a detailed model of this glide-mounted bar.

## Electrical concept

Use an individually selectable I2C channel for each same-address optical sensor. Group muxes with each glide so a shared cable can carry power, ground, SDA and SCL to that glide. Provide a unique mux address within each controller bus. If a glide has more than eight lanes, it needs more than one eight-channel mux. The workbook uses the maximum lane count per glide to budget muxes; it can overestimate unequal glides. It budgets no more than eight mux addresses per controller. This is an address-count estimate only.

Select the sensor breakout, voltage levels, connector, cable, enclosure, fuse and power supply as a complete electrical design. Check mux and breakout pull-ups, bus capacitance, voltage drop, current, address selection, wiring length, startup sequence, scan time, and condensation protection. Do not assume that a four-wire cable or an enclosure is safe merely because it appears in the estimate. Keep the controller and listed power supply outside the cooler unless the final design and ratings permit otherwise. Do not coat or cover the optical aperture without a tested optical design.

## Comparison for the owner

| Criterion | Back-wall optical grid | Glide-mounted optical bars | Manual moving bar | Per-lane weight |
|---|---|---|---|---|
| Updates | Periodic scans of all lanes | Periodic scans of all lanes | Only the level the user scans is current | Continuous samples are possible |
| Sensor count | One per lane in baseline | One per lane in baseline | One per column in baseline | One load cell and amplifier per lane |
| Alignment | Must realign after a glide or shelf moves | The bar moves with the glide; check flex and installation | Depends on bar position and locks | Depends on isolated platform and calibration |
| Service | Glide can be removed without moving the wall sensor | Disconnect and remove the bar and cable with the glide | Rail and moving parts need care | Platforms and load cells need cleaning and protection |
| Visibility | Back-wall parts can be hidden behind stock | Bar and cable can be visible when stock is low | Rail can be visible | Platforms can be hidden but change shelf height |
| Main risk | Safe mounting and alignment | Rear clearance, wiring, moisture and handling | Not real-time without automatic movement | Product mass variation and mechanical contact |

See `alternative_bom.xlsx` for the cost of each option. The glide-mounted option uses the same sensor count as the wall grid. It requires a mount and a detachable connection per glide. The workbook marks their prices as quote required. The two options can need different mux quantities because the glide option puts muxes at each glide. No cost or accuracy ranking is final until quotes and tests are complete.

## Pilot and decision record

1. Set the required update time and acceptable count error with the owner **before** testing. Set the test period and number of removal and refill events. No accuracy is guaranteed.
2. Build one removable bar for one actual glide. Test at least one lane with each can type. Compare it with a wall-mounted sensor on the same lane and with a manual count.
3. Record readings for every count from empty to full. Repeat with gaps, rapid removals, returns, front and rear restocking if applicable, partial loading, and a blocked sensor. Record missed counts and false counts.
4. Test at the actual operating temperature and after condensation, cleaning, power loss, a network loss, and repeated disconnects. Check that unknown and stale states appear when required. Record update time and recovery time.
5. Inspect the mount and cable after repeated glide removal. Record build time, cleaning time, material costs, clearance, and appearance. Compare the measured results against the limits from step 1.
6. Select a design only after the fit, safety, count performance, service effort and complete installed cost are accepted. Record the result and unresolved risks.
