// 20 oz Visi-Slide planning envelope, mm. Not a replica or a fabrication model.
// Manufacturer lists 27.9 x 26.9 in, 2.94 in inside lane width and 3.25 in ring height.
// Divider shapes, floor geometry and front ring shape are assumptions.
use <dimensions.scad>
w=27.9*25.4; depth=26.9*25.4; ring=3.25*25.4; lanes=9;
facing=2.94*25.4; floor_thickness=0.3*25.4;
show_dimensions=true;
assert(lanes*facing<=w && depth>0);
color([0.65,0.8,0.9,0.65]) cube([w,depth,floor_thickness]);
for(i=[0:lanes]) color([0.4,0.65,0.75,0.55])
 translate([i*w/lanes,0,floor_thickness]) cube([1,depth,ring-floor_thickness]);
color([0.4,0.65,0.75,0.55]) translate([0,depth-3,0]) cube([w,3,ring]);
if(show_dimensions) {
 dim_xy([0,0,ring+5],[w,0,ring+5],"27.9 in / 708.7 mm - outside width",offset=-48,size=14,tick=12,line=1.5);
 dim_xy([w,0,ring+5],[w,depth,ring+5],"26.9 in / 683.3 mm - outside depth",offset=-48,size=14,tick=12,line=1.5);
 dim_xz([0,depth+5,0],[0,depth+5,ring],"3.25 in / 82.6 mm - ring height",offset=55,size=12,tick=8,line=1.2);
 // Facing width is a product specification, not the modeled divider spacing.
 color("black") translate([w/2,depth/2,ring+5]) linear_extrude(height=1)
  text("Inside lane width: 2.94 in / 74.7 mm (specified)",size=12,halign="center");
}
echo(str("Envelope W/D/ring mm: ",w," / ",depth," / ",ring));
