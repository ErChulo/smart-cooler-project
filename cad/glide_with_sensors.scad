// Glide with conceptual sensor bar and one sensor symbol per lane.
// Keep glide_sensor_components.scad and dimensions.scad in this folder.
// Open this file in OpenSCAD and press F5. Not a fabrication model.
include <glide_sensor_components.scad>
show_dimensions = true;
conceptual_glide();
conceptual_mount_and_bar();
conceptual_sensors();
if (show_dimensions) visual_dimensions();
