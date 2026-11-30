# Source research: cooler, glide, and sensor

Research date: 30 November 2026. These links are external. Prices and pages can change.

## Cooler: VA-3GDR-B

The [Vortex product listing](https://www.amazon.com/Vortex-VA-3GDR-B-Commercial-Merchandiser-Refrigerator/dp/B08PNXY3M5) gives:

| Attribute | Listed value |
|---|---|
| Outside width × depth × height | 78.2 × 29.9 × 78.7 in (1986.3 × 759.5 × 1999.0 mm) |
| Doors | 3, hinged glass |
| Adjustable shelves | 12, PVC-coated steel |
| Capacity | 69 cubic feet |
| Temperature range | 32–45 °F (0–7 °C) |
| Refrigerant | R290, according to the listing |

The listing has a product photograph. It does not give the inside dimensions, shelf dimensions, shelf heights, door opening, rear clearance, or a CAD model. I did not find a model-specific manufacturer drawing or CAD file in the search results. Do not transfer the dimensions of a different refrigerator to this model. The three bays and four shelf levels per bay in `cad/cooler_layout.scad` are a layout assumption, not a supplier specification. The bottom display area is not included in the assumed 12 adjustable shelf sections.

## Glide: VISINVEAU

The [manufacturer page](https://displaytechnologies.com/sku/VISINVEAU) and its [specification sheet](https://displaytechnologies.com/spec-sheets/VISINVEAU.pdf) give the following data for the 20–24 oz, nine-lane, high-ring glide:

| Attribute | Manufacturer value |
|---|---|
| Width × depth | 27.9 × 26.9 in (708.7 × 683.3 mm) |
| Inside lane width | 2.94 in (74.7 mm) |
| Sections | One 5-wide, one 2-wide, two 1-wide |
| Depth break points | 14.7, 17.9, 21.2, 24.3 in |
| Shelf | Angled; the source does not specify an angle |
| Package | Six glides per carton |
| Price on research date | $199.99 per six-pack on the manufacturer page; confirm before purchase |

The [manufacturer shop page](https://shop.display-technologies.com/products/20oz-visi-slide-9-wide) gives 27 in depth, 2.96 in facing width, a 3.25 in ring height, and 0.3 in floor thickness. It gives different intermediate break-point values. The shop page has photographs of the front, side, top, pin connection, and break points. Use the SKU specification above for the nominal overall depth and lane width. Treat the ring and floor values as shop data. Confirm the differences with the manufacturer before cutting a glide. The shop page describes suitable 20 oz bottles and larger cans; the SKU page says that 12 oz slim cans do not fit. Test the actual product mix.

The SKU page also links an image of [the actual glide](https://displaytechnologies.com/sku-images/VISINVEAU.jpg). The shop page links these reference images: [side dimensions](https://shop.display-technologies.com/cdn/shop/files/SideDims-20ozVisi-Slide-HD.jpg?v=1762555025&width=1220), [top configuration](https://shop.display-technologies.com/cdn/shop/files/TopConfigurations-20ozVisi-Slide-HD.jpg?v=1762555025&width=1220), and [connection detail](https://shop.display-technologies.com/cdn/shop/files/PinConnectionDetail-20ozVisi-Slide-HD.jpg?v=1762555025&width=1220). These are manufacturer assets, not project CAD. Review the supplier's terms before you copy or publish them.

I did not find a supplier CAD file for the glide. `cad/glide.scad` is a simplified envelope based on published dimensions. Its divider spacing and shape are not a manufacturer drawing. `cad/cooler_layout.scad` uses a seven-lane example and a 24.3 in break point. The 5+2 section width is estimated from the full width; actual joint widths and shelf fit are not confirmed. A flat modeled shelf is not proof that the gravity glide will work.

## Sensor CAD assets

- [ST VL53L5CX-SATEL product page](https://www.st.com/en/evaluation-tools/vl53l5cx-satel.html#cad-resources): the CAD Resources section lists a STEP file package for the ST evaluation board. Use that page to obtain it and review its terms. This is an ST board, not the Adafruit board in the cost estimate.
- [SparkFun VL53L5CX hardware source](https://github.com/sparkfun/SparkFun_Qwiic_ToF_Imager_VL53L5CX/tree/main/Hardware): manufacturer Eagle board and schematic files for a different breakout. Review its license and board revision. These files are not OpenSCAD models.

The sensor symbols in the `sensors` view of `cad/cooler_layout.scad` are not either board. They show a possible one-per-lane arrangement. They do not establish field of view, wiring, mounting space, or inventory accuracy.
