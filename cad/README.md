# CAD notes

Use OpenSCAD to open each `.scad` file. Dimensions are in millimeters. Press F5 to preview or F6 to render. For a command-line check, use `openscad -o /tmp/cooler.csg cad/cooler.scad` and repeat for the other files.

- `cooler.scad`: Outside envelope from the product listing. Walls, doors and shelf positions are placeholders. The model is not the inside of the actual unit.
- `glide.scad`: Manufacturer outside dimensions and an approximate nine-lane layout. The dividers, front and floor are simplified. The model does not show the actual break-off geometry or slope.
- `sensor_bracket.scad`: A generic test plate. Its hole pitch is an assumption, not a specific sensor footprint. Measure the board, mounting surface and clearances before printing. Check that it does not obstruct the sensor view. Do not use it as a load-bearing or food-contact part without a separate review.

See the design study for source links and the site measurement list. Do not use these models for manufacture or installation until the missing dimensions are measured and checked.

## Preview images

The PNG files in `previews/` show the default dimensions. They are independent Python illustrations, not OpenSCAD renders. The cooler illustration omits the door panes to show the shelves. The bracket illustration shows the top face and holes, not a complete solid. Regenerate the images with `python tools/cad_previews.py` after you install Matplotlib and NumPy. If the SCAD dimensions change, update the Python values too. Use OpenSCAD to check the actual solids.

## Dimension labels

The SCAD models include dimension lines, extension lines, tick marks and labels. Use an angled view to see the dimensions. For the front elevation, use the OpenSCAD view controls to look at the front of the cooler. The outside cooler and glide dimensions are source values, not site measurements. The bracket dimensions are assumptions. Set `show_dimensions=false` before you export a model for 3D printing; otherwise the labels will be part of the export. Do not print the test bracket until you check its dimensions against the board and mounting surface.

## Cooler layout study

Open `cooler_layout.scad` in OpenSCAD. Keep `dimensions.scad` in the same folder. At the top of the file, set `view` to one of these values, then press F5:

- `"cutaway"`: the shell, three assumed bays, four assumed shelf levels in each bay, glides, and cans. The doors are not shown.
- `"interior"`: the assumed shelf and glide layout without the cabinet shell. The labels show assumed internal dimensions.
- `"shelf"`: one assumed shelf with a seven-lane glide and cans. The labels show the assumed shelf size.
- `"closed"`: the shell and transparent door indications, with the shelves and glides inside.

The outside cabinet dimensions are from a product listing. The inside walls, three bay partitions, shelf heights, shelf depth, can dimensions, and glide position are assumptions. The example uses four levels in each bay: 12 shelf sections, not four full-width shelves. The listing says 12 adjustable shelves but does not give their positions. Measure the actual unit before you change the layout or purchase parts.

A full 27.9-inch-wide, nine-lane glide does not fit the assumed bay width. The study shows seven lanes made from the manufacturer's listed five-lane and two-lane sections. It uses the listed 24.3-inch depth break point because the full 27-inch depth does not fit the assumed shelf. Confirm that the parts can be separated and cut as shown, and that the shelf and cans fit. The glide is shown flat. Its real shape, slope, support and attachment are not known. The model does not show refrigeration parts, wiring, door hardware, air channels, shelf supports, or actual clearances. Do not use it for construction.
- `"sensors"`: the cutaway with magenta symbols for one fixed sensor per lane and orange conceptual sensor bars. These symbols are not actual boards. The view does not show a designed cable route.

See `../docs/source-research.md` for the manufacturer specification sheet, product photographs, source differences, and external sensor CAD resources.

## Glide-mounted sensor concepts

Open `glide_with_sensors.scad` to see a nine-lane glide, a mounting bar, support feet and nine sensor symbols. Open `glide_with_mount.scad` to see the same glide and mount without the sensors. Both files are standalone. Download either `.scad` file, open it in OpenSCAD, and press F5. If the model is not visible, select View > Zoom to Fit. The shared source is `glide_sensor_components.scad` and `dimensions.scad`; run `python tools/build_glide_standalone.py` after you change the shared source. The front is at positive Y. The yellow lens symbols face along the lanes.

The glide is an envelope, not a detailed copy of the manufacturer's part. The sensor boards, bar, feet, tie slots and pitch are assumed. The feet show a possible location for a tie, but no tie, clamp or secure attachment is designed. The model does not include cables, muxes, cans or an angled shelf. It does not establish sensor visibility, rear clearance, cleaning access, fit or structural strength. Do not print or install these parts without measuring the actual glide and selected board and completing the mount design. Set `show_dimensions=false` to hide the labels. Do not export the full assembly as a mounting-part STL.
