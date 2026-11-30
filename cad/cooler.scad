// Planning envelope in mm. Outside dimensions from the cited product listing.
// This is not a fabrication model. The wall, door and shelf positions are assumptions.
w=78.2*25.4; d=29.9*25.4; h=78.7*25.4;
wall=40; base=150; top=120; levels=4;
assert(w>2*wall && d>2*wall && h>base+top);
color("#424b51") difference() {
  cube([w,d,h]);
  translate([wall,wall,base]) cube([w-2*wall,d-wall+1,h-base-top]);
}
// The front is y=d. These panes show door locations, not door construction.
for(i=[0:2]) color([0.35,0.75,0.85,0.25])
  translate([wall+i*(w-2*wall)/3,d-5,base]) cube([(w-2*wall)/3-8,4,h-base-top]);
for(i=[0:levels-1]) color("silver")
 translate([wall,wall,base+(i+1)*(h-base-top)/(levels+1)])
 cube([w-2*wall,d-2*wall,5]);
echo(str("Outside W/D/H mm: ",w," / ",d," / ",h));
