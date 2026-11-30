// Generic test bracket only. Measure the selected board and shelf before printing.
plate_w=45; plate_h=30; thick=4; hole_pitch=25; hole_d=3.2;
slot_w=5; slot_h=14;
assert(hole_pitch < plate_w-4 && hole_d>0);
difference(){
 cube([plate_w,plate_h,thick]);
 for(x=[(plate_w-hole_pitch)/2,(plate_w+hole_pitch)/2])
  translate([x,plate_h/2,-1]) cylinder(h=thick+2,d=hole_d,$fn=32);
 for(x=[4,plate_w-4]) translate([x,plate_h/2,-1])
  hull(){ for(y=[-slot_h/2+slot_w/2,slot_h/2-slot_w/2]) translate([0,y,0]) cylinder(h=thick+2,d=slot_w,$fn=32); }
}
