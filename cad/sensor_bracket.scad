// Generic test plate, mm. ALL dimensions are assumptions; check the board.
// Set show_dimensions=false before exporting STL for printing.
use <dimensions.scad>
plate_w=45; plate_h=30; thick=4; hole_pitch=25; hole_d=3.2;
slot_w=5; slot_h=14; show_dimensions=true;
assert(hole_pitch < plate_w-4 && hole_d>0);
difference(){
 cube([plate_w,plate_h,thick]);
 for(x=[(plate_w-hole_pitch)/2,(plate_w+hole_pitch)/2])
  translate([x,plate_h/2,-1]) cylinder(h=thick+2,d=hole_d,$fn=32);
 for(x=[4,plate_w-4]) translate([x,plate_h/2,-1])
  hull(){ for(y=[-slot_h/2+slot_w/2,slot_h/2-slot_w/2]) translate([0,y,0]) cylinder(h=thick+2,d=slot_w,$fn=32); }
}
if(show_dimensions) {
 dim_xy([0,0,thick+0.2],[plate_w,0,thick+0.2],str(plate_w," mm - width"),offset=-7,size=2.2,tick=2,line=0.25);
 dim_xy([plate_w,0,thick+0.2],[plate_w,plate_h,thick+0.2],str(plate_h," mm - height"),offset=-8,size=2.2,tick=2,line=0.25);
 dim_xy([(plate_w-hole_pitch)/2,plate_h/2,thick+0.2],[(plate_w+hole_pitch)/2,plate_h/2,thick+0.2],str(hole_pitch," mm - hole pitch"),offset=8,size=2,tick=2,line=0.25);
 color("black") translate([0,plate_h+12,thick+0.2]) linear_extrude(height=0.25)
  text(str("ASSUMED: holes dia ",hole_d," mm; plate ",thick," mm thick"),size=2);
}
