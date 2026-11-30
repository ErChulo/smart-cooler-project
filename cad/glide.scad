// 20 oz Visi-Slide bounding and lane envelope, not a replica.
// Manufacturer: 27.9 x 27 inches; facing width 2.96 inches; ring height 3.25 inches.
w=27.9*25.4; depth=27*25.4; ring=3.25*25.4; lanes=9;
facing=2.96*25.4; floor_thickness=0.3*25.4;
// Verify shelf slope and each fit dimension on site.
assert(lanes*facing<=w && depth>0);
color([0.65,0.8,0.9,0.65]) cube([w,depth,floor_thickness]);
for(i=[0:lanes]) color([0.4,0.65,0.75,0.55])
 translate([i*w/lanes,0,floor_thickness]) cube([1,depth,ring-floor_thickness]);
color([0.4,0.65,0.75,0.55]) translate([0,depth-3,0]) cube([w,3,ring]);
echo(str("Envelope W/D/ring mm: ",w," / ",depth," / ",ring));
