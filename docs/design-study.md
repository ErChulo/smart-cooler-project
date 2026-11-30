# Design study

## Known data and limits

The [VA-3GDR-B listing](https://www.amazon.com/Vortex-VA-3GDR-B-Commercial-Merchandiser-Refrigerator/dp/B08PNXY3M5) gives an outside width of 78.2 in, depth of 29.9 in and height of 78.7 in. It lists three doors and 12 adjustable shelves. The listing is not a measurement of this unit. The CAD model uses those outside dimensions only. It does not show the actual inner dimensions or shelf positions.

The Drive folder is named `RTIC-coolers`. Its reference text identifies the [20 oz Visi-Slide, six-pack](https://a.co/d/07pqT8Yt). The [manufacturer's product page](https://shop.display-technologies.com/products/20oz-visi-slide-9-wide?variant=17939148675) gives a 9-lane glide, 27.9 in wide and 27 in deep. Its facing width is 2.96 in and its front ring is 3.25 in high. It lists depth break points at 14.7, 18, 21 and 24.3 in. The Amazon page contains mixed descriptions for different glides. Confirm the part number, pack quantity and dimensions with the supplier. Confirm that the selected glide suits the cans. It is made for 20 oz bottles and larger cans, not necessarily standard 12 oz cans.

The Drive photos include `Pic2`, but its HEIC content could not be read in this session. Thus the cooler dimensions above come from the product listing, not from Pic2. Confirm them against the photo and the unit. Do not infer internal space from the outside envelope.

## Options

| Option | Method and update | Cost | Accuracy risks | Appearance and build |
|---|---|---|---|---|
| Back-wall optical grid | One wall-mounted, forward-looking time-of-flight sensor per lane. Scan all lanes at intervals and after a door closes. | High sensor count. See workbook. | A can, divider, gap, condensation or a hand can affect range. Convert range to count only after calibration. | Small fixed parts; many cables. |
| Glide-mounted optical bars | One forward-looking sensor per lane, on a removable bar attached to each glide. Scan all lanes at intervals and after a door closes. | Same sensor count as the wall grid; add per-glide mounts and connectors. See workbook. | Alignment moves with the glide, but gaps, dividers, hands and moisture still cause errors. | Removable assemblies; moving cables and cleaning add work. |
| Moving optical bar | One sensor per column on a manually moved vertical bar. Stop and scan at each level. | Fewer sensors; rail and locks add cost. | Only the selected level is current. Changes between visits are unknown. Bar position, flex and alignment affect readings. | Less fixed hardware; moving rail can obstruct air or stock. |
| Per-lane weight | Put each lane on an isolated platform with a load cell and amplifier. Sample continuously. | More mechanical parts and channels. See workbook. | Different can weights, touching platforms, vibration and cleaning can cause errors. Mixed products need separate calibration. | Sensors can be hidden; isolated platforms are difficult to make and clean. |

The moving bar **does not meet the real-time requirement** when a person moves it. A motor and position feedback could make automatic scans possible, but that is a separate design and cost. It still gives periodic, not instantaneous, updates. The two fixed optical designs and the weight design can give near-real-time estimates, not guaranteed counts. No accuracy or update rate is proven yet.

The earlier multi-zone coverage formula is not proof that one sensor can measure several lanes. The field of view varies with target distance and each zone has a finite angular size. A sensor can see a divider instead of a can. The baseline uses one sensor per lane until tests prove otherwise. The sensor must see the last can, or an empty reference, along the glide. Confirm that rear access, can movement, reflections and slope permit that view.

For the full glide-mounted design and a side-by-side comparison, see [glide-mounted optical design](glide-mounted-design.md).

## Recommended pilot

Test one glide-mounted optical lane, one wall-mounted optical lane, and one weight lane before selecting a full design. For each test, record the true count and reported count from empty to full. Repeat with normal removal, front loading, returns, gaps, cold operation, condensation and cleaning. Test each can type and actual glide angle. Record false readings, time to update, recovery after power loss and the time to build and clean the lane. Set the acceptance limits with the owner before the test. Do not select an option from the cost estimate alone.

For optical calibration, measure the empty distance and the sensor-to-can distance at every count. Reject weak or ambiguous readings. A rear restock can block the sensor; mark that lane unknown until a stable scan and manual check. For weight, tare the empty platform and measure each full can type. Divide net weight by the calibrated full-can weight and round only within a tested tolerance. Mark mixed stock, contact with adjacent lanes, overload and unstable readings as unknown. Never report an unknown value as zero.

## Data path

```mermaid
flowchart LR
  A[Lane sensors] --> B[Controller and validation]
  B --> C[Local inventory service]
  C --> D[Store display]
  E[Staff count and correction] --> C
```

Each record needs a lane ID, product ID, count or unknown, observation time, status and calibration version. Show the last valid time and stale status. Store locally during network loss. On restart, mark old data stale until a new valid scan or a staff count. Map lane IDs to products in a planogram; sensors do not identify a brand. Protect access to the display and keep a record of manual corrections. The service and firmware are design concepts, not delivered production software.

## Safety and measurements

Do not drill the cabinet or route a cable through a door seal. Refrigerant lines and wiring can be hidden in the walls. The product family may use flammable refrigerant; confirm the unit label. A qualified refrigeration technician must approve any penetration, power work and effect on certification. Use a listed external low-voltage supply, suitable fusing, moisture protection, strain relief and a manufacturer-approved cable route. Do not block fans, drains, airflow, shelf supports or door movement. Keep electronics away from water and food contact. Test condensation and cleaning with the selected enclosure. I2C cable length, capacitance, pull-ups, voltage and mux addresses require bench tests; the workbook does not prove electrical compatibility.

Record: usable shelf width and depth per door; shelf height and slope; rear clearance and cable path; lane pitch, glide depth and front ring; can diameter, height and mass; refill direction; product mix; power and Wi-Fi; cleaning method; and actual number of instrumented levels and lanes. Check shelf load capacity and the effect of added platforms. Obtain prices, shipping, tax and installation labor before purchase.

## Additional source research

See [source research](source-research.md) for the manufacturer glide specification, reference images, price, and sensor CAD resources. The SKU specification gives a 26.9 in glide depth and 2.94 in lane width. The shop page gives different values. Confirm the part and dimensions before purchase.
