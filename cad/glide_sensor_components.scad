// Shared planning geometry for the glide-mounted sensor concepts.
// Units: mm. The glide and mounting parts are simplified, not supplier CAD.
// Do not manufacture this concept until the actual parts and fit are checked.
use <dimensions.scad>

// VISINVEAU: manufacturer specification sheet, nominal outside dimensions.
glide_width = 27.9 * 25.4;
glide_depth = 26.9 * 25.4;
lanes = 9;
pitch = glide_width / lanes; // Estimated, not a measured lane pitch.
floor_h = 0.3 * 25.4;       // Manufacturer shop listing.
ring_h = 3.25 * 25.4;       // Shop listing; profile is not known.

// All sensor, bar and mount dimensions below are design placeholders.
bar_thickness = 5;
bar_height = 48;
mount_width = 25;
mount_reach = 32;
mount_thickness = 4;
board_width = 20;
board_height = 20;
board_thickness = 2;

// Front is at y = glide_depth. The sensors look toward positive y.
module conceptual_glide() {
    color([0.55,0.75,0.80,0.65]) cube([glide_width,glide_depth,floor_h]);
    for (i=[0:lanes]) color([0.38,0.66,0.72,0.55])
        translate([i*pitch-0.75,0,floor_h]) cube([1.5,glide_depth,ring_h-floor_h]);
    color([0.35,0.65,0.72,0.65])
        translate([0,glide_depth-3,0]) cube([glide_width,3,ring_h]);
}

module conceptual_mount_and_bar() {
    // Cross bar behind the glide. Its position and its fastening are not verified.
    color("orange") translate([0,-bar_thickness,0]) cube([glide_width,bar_thickness,bar_height]);
    // Three example support feet touch the underside of the floor.
    // The slots show possible tie-down locations; ties and attachment are not designed.
    for (x=[pitch/2,glide_width/2,glide_width-pitch/2])
      color("orange") difference() {
        union() {
          translate([x-mount_width/2,-bar_thickness,-mount_thickness])
            cube([mount_width,mount_reach+bar_thickness,mount_thickness]);
          translate([x-mount_width/2,-bar_thickness,0]) cube([mount_width,bar_thickness,16]);
        }
        for (sx=[-6,6]) translate([x+sx-2,9,-mount_thickness-1]) cube([4,12,mount_thickness+2]);
      }
}

module conceptual_sensors() {
    // Nine generic rectangular board symbols. These are not a VL53L5CX PCB model.
    for(i=[0:lanes-1]) {
        x=(i+0.5)*pitch;
        color("purple") translate([x-board_width/2,0,14]) cube([board_width,board_thickness,board_height]);
        // Orange lens symbol faces down the lane, in the positive y direction.
        color("yellow") translate([x,board_thickness,24]) rotate([-90,0,0]) cylinder(d=5,h=2,$fn=24);
    }
}

module visual_dimensions() {
    // Dimension marks are visible above the model, not part of the product.
    dim_xy([0,0,ring_h+12],[glide_width,0,ring_h+12],"27.9 in / 708.7 mm - specified width",-60,13,1.5,10);
    dim_xy([glide_width,0,ring_h+12],[glide_width,glide_depth,ring_h+12],"26.9 in / 683.3 mm - specified depth",-60,13,1.5,10);
    color("black") translate([5,glide_depth+24,ring_h+12]) linear_extrude(height=1)
      text("Sensor mount and spacing are assumptions - check fit",size=11);
}
