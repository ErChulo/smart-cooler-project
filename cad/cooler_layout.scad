// VA-3GDR-B layout study. Units: millimeters.
// OUTSIDE envelope is from a product listing, not checked against Pic2 or the unit.
// All inside measurements, partitions, shelf positions and glide fits are ASSUMED.
// Change view to "cutaway", "interior", "shelf", "sensors", or "closed"; press F5.
// Keep dimensions.scad in this folder. Do not use this model for construction.
use <dimensions.scad>

view = "cutaway"; // [cutaway,interior,shelf,sensors,closed]
show_dimensions = true;
show_cans = true;

// Outside dimensions from the VA-3GDR-B listing, inches converted to mm.
outer_w = 78.2 * 25.4;
outer_d = 29.9 * 25.4;
outer_h = 78.7 * 25.4;

// ASSUMED: replace with actual measurements before using the layout.
wall = 40;
back_wall = 40;
front_clearance = 40;
bottom_zone = 150;
top_zone = 120;
bays = 3;
levels = 4; // Instrumented levels in each bay; 12 shelf sections total.
partition = 8;
shelf_thickness = 8;
shelf_margin = 12;

// ASSUMED glide layout: 7 lanes (5 + 2 sections) per bay.
// The full 9-lane glide is 27.9 in wide and will not fit these assumed bays.
// Use the listed 24.3 in break point in this study; confirm the actual part.
glide_lanes = 7;
glide_full_width = 27.9 * 25.4;
glide_pitch = glide_full_width / 9;
glide_width = glide_lanes * glide_pitch;
glide_depth = 24.3 * 25.4;
glide_floor = 0.3 * 25.4;
glide_ring = 3.25 * 25.4;
divider_thickness = 1.5;
// Standard can representation; not measured. Do not use to confirm product fit.
can_d = 66;
can_h = 122;
cans_per_lane = 4;

inside_w = outer_w - 2*wall;
inside_d = outer_d - back_wall - front_clearance;
inside_h = outer_h - bottom_zone - top_zone;
bay_w = (inside_w - (bays-1)*partition)/bays;
shelf_d = inside_d - 2*shelf_margin;
level_step = inside_h/(levels+1);

assert(bays>0 && levels>0 && outer_w>2*wall);
assert(glide_lanes>0 && glide_lanes<=9);
assert(glide_width<=bay_w-2*shelf_margin, "Glide too wide for assumed bay");
assert(glide_depth<=shelf_d, "Glide too deep for assumed shelf");
assert(can_d<glide_pitch && can_d*cans_per_lane<glide_depth);

function bay_x(i) = wall + i*(bay_w+partition);
function shelf_z(i) = bottom_zone+(i+1)*level_step;

module cabinet_shell() {
    color("#3b4a54") {
        cube([outer_w,outer_d,bottom_zone]);
        translate([0,0,outer_h-top_zone]) cube([outer_w,outer_d,top_zone]);
        translate([0,0,bottom_zone]) cube([wall,outer_d,inside_h]);
        translate([outer_w-wall,0,bottom_zone]) cube([wall,outer_d,inside_h]);
    }
    color("#bccbd0") translate([wall,0,bottom_zone]) cube([inside_w,back_wall,inside_h]);
}

module shelves_and_partitions(glides=true, cans=show_cans) {
    // Partitions are visual assumptions, not observed features of this cooler.
    for (i=[1:bays-1]) color("#90a0a6")
      translate([bay_x(i)-partition,back_wall,bottom_zone]) cube([partition,inside_d,inside_h]);
    for (b=[0:bays-1], l=[0:levels-1]) {
      color("#aab6bb") translate([bay_x(b)+shelf_margin,back_wall+shelf_margin,shelf_z(l)])
        cube([bay_w-2*shelf_margin,shelf_d,shelf_thickness]);
      if(glides) translate([bay_x(b)+(bay_w-glide_width)/2,back_wall+shelf_margin,shelf_z(l)+shelf_thickness])
        glide(cans);
    }
}

module glide(cans=true) {
    // A simple, flat envelope. Actual rail shape and required shelf slope are unknown.
    color([0.48,0.72,0.8,0.65]) cube([glide_width,glide_depth,glide_floor]);
    for (i=[0:glide_lanes]) color([0.35,0.64,0.74,0.5])
       translate([i*glide_pitch-divider_thickness/2,0,glide_floor])
         cube([divider_thickness,glide_depth,glide_ring-glide_floor]);
    color([0.3,0.6,0.7,0.65]) translate([0,glide_depth-3,0]) cube([glide_width,3,glide_ring]);
    if(cans) for(lane=[0:glide_lanes-1], n=[0:cans_per_lane-1])
       color([0.83,0.28+0.05*(lane%3),0.16,1])
         translate([(lane+0.5)*glide_pitch,glide_depth-can_d*(n+0.5),glide_floor]) cylinder(d=can_d,h=can_h,$fn=32);
}

// Concept symbols only: not an actual PCB, mount, cable route, or field of view.
module fixed_sensor_concept() {
    for (b=[0:bays-1], l=[0:levels-1]) {
      gx=bay_x(b)+(bay_w-glide_width)/2;
      for (lane=[0:glide_lanes-1])
        color("magenta") translate([gx+(lane+0.5)*glide_pitch-10,back_wall+2,shelf_z(l)+shelf_thickness+25]) cube([20,6,20]);
      // An indicative local bar; the wiring route is not designed.
      color("orange") translate([gx,back_wall+1,shelf_z(l)+shelf_thickness+18]) cube([glide_width,3,3]);
    }
    color("black") translate([wall+10,outer_d+20,outer_h-top_zone+45]) rotate([90,0,0]) linear_extrude(height=1)
      text("MAGENTA: assumed sensor symbols; ORANGE: conceptual bar",size=21);
}

module door_visuals() {
    for (b=[0:bays-1]) {
      color([0.35,0.7,0.8,0.18]) translate([bay_x(b),outer_d-5,bottom_zone]) cube([bay_w,4,inside_h]);
      color("#27353d") translate([bay_x(b),outer_d-8,bottom_zone]) cube([8,8,inside_h]);
      color("#27353d") translate([bay_x(b)+bay_w-8,outer_d-8,bottom_zone]) cube([8,8,inside_h]);
    }
}

module exterior_dimensions() {
    dim_xz([0,outer_d+10,0],[outer_w,outer_d+10,0],"78.2 in / 1986.3 mm OUTSIDE WIDTH",-110,30,3,25);
    dim_xz([0,outer_d+10,0],[0,outer_d+10,outer_h],"78.7 in / 1999.0 mm OUTSIDE HEIGHT",130,30,3,25);
    dim_xy([outer_w,0,outer_h+10],[outer_w,outer_d,outer_h+10],"29.9 in / 759.5 mm OUTSIDE DEPTH",-100,23,3,25);
}
module interior_dimensions() {
    // These values are calculated from assumptions, not cooler measurements.
    dim_xz([wall,outer_d+12,bottom_zone],[outer_w-wall,outer_d+12,bottom_zone],str("ASSUMED inside width ",round(inside_w)," mm"),-60,25,2,16);
    dim_xz([wall,outer_d+12,bottom_zone],[wall,outer_d+12,outer_h-top_zone],str("ASSUMED inside height ",round(inside_h)," mm"),60,25,2,16);
    color("black") translate([wall+20,outer_d+14,outer_h-top_zone+25]) rotate([90,0,0]) linear_extrude(height=1.5)
      text("ASSUMED: 3 bays x 4 levels; shelf heights not measured",size=22);
}
module shelf_view() {
    color("#aab6bb") cube([bay_w-2*shelf_margin,shelf_d,shelf_thickness]);
    translate([(bay_w-2*shelf_margin-glide_width)/2,0,shelf_thickness]) glide(show_cans);
    if(show_dimensions) {
       dim_xy([0,0,shelf_thickness+glide_ring+5],[bay_w-2*shelf_margin,0,shelf_thickness+glide_ring+5],str("ASSUMED shelf width ",round(bay_w-2*shelf_margin)," mm"),-55,13,1.5,10);
       dim_xy([bay_w-2*shelf_margin,0,shelf_thickness+glide_ring+5],[bay_w-2*shelf_margin,shelf_d,shelf_thickness+glide_ring+5],str("ASSUMED shelf depth ",round(shelf_d)," mm"),-55,13,1.5,10);
       color("black") translate([10,shelf_d+25,shelf_thickness]) linear_extrude(height=1)
        text("7 lanes: assumed 5+2 sections; depth break 24.3 in / 617.2 mm",size=11);
    }
}

assert(view=="cutaway" || view=="interior" || view=="shelf" || view=="sensors" || view=="closed", "Invalid view");
if(view=="shelf") shelf_view();
else {
    if(view!="interior") cabinet_shell();
    shelves_and_partitions();
    if(view=="closed") door_visuals();
    if(view=="sensors") fixed_sensor_concept();
    if(show_dimensions) {
        if(view=="interior") interior_dimensions(); else exterior_dimensions();
    }
}
echo(str("ASSUMED inside W/D/H mm = ",inside_w," / ",inside_d," / ",inside_h));
echo(str("ASSUMED bay width / shelf depth / level pitch mm = ",bay_w," / ",shelf_d," / ",level_step));
echo(str("ASSUMED glide lanes per level = ",glide_lanes,"; levels per bay = ",levels,"; bays = ",bays));
