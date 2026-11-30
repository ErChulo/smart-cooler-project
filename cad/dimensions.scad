// Dimension annotations. Units: mm. Labels are for planning only.
// XY: dimensions in a horizontal plane. XZ: front elevation.
module dim_xy(a, b, label, offset=0, size=18, line=1.5, tick=9) {
    v = b-a;
    length = sqrt(v[0]*v[0] + v[1]*v[1]);
    assert(length > 0, "Dimension endpoints must differ");
    angle = atan2(v[1], v[0]);
    color("black") translate([a[0],a[1],a[2]]) rotate([0,0,angle]) {
        // Extension lines, dimension line and oblique ticks.
        translate([0,min(0,offset),0]) cube([line,abs(offset)+tick/2,line]);
        translate([length-line,min(0,offset),0]) cube([line,abs(offset)+tick/2,line]);
        translate([0,offset,0]) cube([length,line,line]);
        for (x=[0,length]) translate([x,offset,0]) rotate([0,0,45])
            translate([-tick/2,-line/2,0]) cube([tick,line,line]);
        translate([length/2,offset+tick/2+size*0.2,line])
            linear_extrude(height=line) text(label,size=size,halign="center",valign="bottom");
    }
}
module dim_xz(a, b, label, offset=0, size=18, line=1.5, tick=9) {
    // Map an XY annotation plane into the XZ plane, facing the cooler front.
    translate([0,a[1],0]) rotate([90,0,0])
        dim_xy([a[0],a[2],0],[b[0],b[2],0],label,offset,size,line,tick);
}
