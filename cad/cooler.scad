// VA-3GDR-B planning envelope, millimeters. See README for source and limits.
// Outside dimensions: product listing, NOT yet checked against Pic2 or the unit.
// All wall thicknesses, shelf heights and internal geometry are assumptions.
use <dimensions.scad>
w=78.2*25.4; d=29.9*25.4; h=78.7*25.4;
wall=40; base=150; top=120; levels=4;
show_dimensions=true;
assert(w>2*wall && d>2*wall && h>base+top);
color("#424b51") difference() {
  cube([w,d,h]);
  translate([wall,wall,base]) cube([w-2*wall,d-wall+1,h-base-top]);
}
// Front is y=d. Door panes indicate locations only.
for(i=[0:2]) color([0.35,0.75,0.85,0.25])
  translate([wall+i*(w-2*wall)/3,d-5,base]) cube([(w-2*wall)/3-8,4,h-base-top]);
for(i=[0:levels-1]) color("silver")
 translate([wall,wall,base+(i+1)*(h-base-top)/(levels+1)])
 cube([w-2*wall,d-2*wall,5]);
if(show_dimensions) {
 // Front elevation: width and height. Top plane: depth.
 dim_xz([0,d+10,0],[w,d+10,0],"78.2 in / 1986.3 mm - outside width",offset=-100,size=34,tick=25,line=3);
 dim_xz([0,d+10,0],[0,d+10,h],"78.7 in / 1999.0 mm - outside height",offset=130,size=34,tick=25,line=3);
 dim_xy([w,0,h+10],[w,d,h+10],"29.9 in / 759.5 mm - outside depth",offset=-120,size=25,tick=25,line=3);
}
echo(str("Outside W/D/H mm: ",w," / ",d," / ",h));
