# Bill of materials instructions

Open `alternative_bom.xlsx` in a spreadsheet application that recalculates formulas. The workbook has two sheets:

- **Inputs:** Set the number of levels, lanes per level, door switches, glide packs, pack price, labor, tax, shipping and contingency. The example has four levels and nine lanes across the whole cabinet. These are not site measurements. The pack count is a manual input. Check that the pack count covers the selected layout.
- **BOM:** Each row has a unit price, one quantity for each option, three extended costs and a supplier link or allowance. Edit the unit price when you have a quote. Hardware subtotal is the sum of the extended costs. The total adds contingency and tax on hardware, plus shipping and labor. Tax on labor, recurring costs, tools and permits are not included. Modify the model if they apply.

The three columns are independent alternatives. A zero quantity means that the part is not used in that option. The glide price is the manufacturer six-pack listing on 30 November 2026; confirm it. A zero **price** for labor, tax or shipping means **unknown**, not free. Enter all quotes before you use the total as a budget. All other component prices are illustrative USD allowances, not verified current offers. Links are starting points, not proof of price, availability or lowest cost. Check part dimensions, pack sizes and cold ratings before purchase.

The fixed design uses N × M optical breakouts. The moving design uses M breakouts and a manual rail. Each mux has up to eight channels; one controller is budgeted per eight muxes for the fixed design. This is only an address-count estimate. Bus timing, current, voltage, GPIO, cable length and scan time must pass a test. The moving bar uses one controller. The weight design budgets one load cell and one HX711 amplifier per lane, and one controller and supply per eight lanes. Its wiring and mechanical allowances are not a detailed design. The glide count and installation allowance do not establish fit or load capacity.

To regenerate the workbook, run `python -m pip install openpyxl` in a virtual environment, then run `python tools/build_bom.py`. This replaces the workbook and its edited values. Save a separate copy of your estimates first. The generated workbook needs a spreadsheet application to calculate formula results.
