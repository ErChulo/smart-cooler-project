# Asset index

Use these folders to find the source assets. The project models are in `../cad/`. The design notes are in `../docs/`.

## Cooler reference images

- `reference/cooler/va-3gdr-b-product.jpg`: product image from the [Vortex VA-3GDR-B listing](https://www.amazon.com/Vortex-VA-3GDR-B-Commercial-Merchandiser-Refrigerator/dp/B08PNXY3M5). It is a listing image, not a photo of the owner's cooler. It does not establish the dimensions or shelf positions of that unit.

## Glide reference images

The files in `reference/glide/` came from [this seller's Visi-Slide listing](https://underyours.com/products/visi-slide-20oz-soda-beverage-dispenser-gravity-fed-glide-for-angled-shelves-for-coolers-commercial-refrigerators-cold-vaults-pack-of-6-drink-organizer-for-cans-bottles-and-more). The images show a 20/25 oz, nine-wide glide. They are reference images, not CAD files.

- `visi-slide-front-dimensions.jpg`: front ring and bottle.
- `visi-slide-lane-width.jpg`: top view and lane width.
- `visi-slide-six-pack.jpg`: example pack contents.

The rights to these product photos are not established. They are saved for project reference; do not assume that they have an open license or that attribution alone permits reuse. Confirm rights before further publication or commercial use. See `../docs/source-research.md` for the manufacturer specification and differences between source dimensions.

## Sensor hardware

`vendor/sparkfun-vl53l5cx/` has the SparkFun Qwiic ToF Imager VL53L5CX board and schematic in Eagle format, plus the upstream license. These are **not** OpenSCAD or STEP files. The sensor board is not the Adafruit board used in the example BOM. Check the board revision and dimensions before you make a mount.

Source: [SparkFun hardware repository](https://github.com/sparkfun/SparkFun_Qwiic_ToF_Imager_VL53L5CX), commit `19e97f0da7e9000c6e4a611269aca6bcc13f093f`. The board and schematic are unmodified copies. SparkFun hardware is licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); see the included `LICENSE.md` and the upstream repository for terms. SparkFun does not endorse this project.

The [ST sensor board STEP package](https://www.st.com/en/evaluation-tools/vl53l5cx-satel.html#cad-resources) and [Visi-Slide specification PDF](https://displaytechnologies.com/spec-sheets/VISINVEAU.pdf) are linked, not saved in this folder. The download service could not save those files in this session. They are different assets from the SparkFun board files.
