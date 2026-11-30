# CAD notes

Use OpenSCAD to open each `.scad` file. Dimensions are in millimeters. Press F5 to preview or F6 to render. For a command-line check, use `openscad -o /tmp/cooler.csg cad/cooler.scad` and repeat for the other files.

- `cooler.scad`: Outside envelope from the product listing. Walls, doors and shelf positions are placeholders. The model is not the inside of the actual unit.
- `glide.scad`: Manufacturer outside dimensions and an approximate nine-lane layout. The dividers, front and floor are simplified. The model does not show the actual break-off geometry or slope.
- `sensor_bracket.scad`: A generic test plate. Its hole pitch is an assumption, not a specific sensor footprint. Measure the board, mounting surface and clearances before printing. Check that it does not obstruct the sensor view. Do not use it as a load-bearing or food-contact part without a separate review.

See the design study for source links and the site measurement list. Do not use these models for manufacture or installation until the missing dimensions are measured and checked.
