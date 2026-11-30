// ============================================================================
// SMART COOLER INVENTORY SYSTEM - HYBRID GLIDE-EDGE SENSOR BAR & SHROUD
// Target Cooler: Vortex VA-3GDR-B (3-Door Merchandiser)
// Target Glides: Display Technologies 20oz Visi-Slide (21" / 7-Deep Tab)
// Target Sensor: Pololu VL53L5CX Carrier (#3417) + TCA9548A Qwiic Mux
// Material: PETG (Food-safe, cold-tolerant at 33F-45F, moisture resistant)
// ============================================================================

$fn = 48;

// --- PRIMITIVE PARAMETERS (All dimensions in mm) ---
render_mode         = "assembly"; // Options: "assembly", "bar_segment", "sensor_shroud", "mux_box"
num_lanes           = 7;          // M_cols: 7 lanes per door shelf
lane_pitch          = 78.7;       // W_lane: 3.10 in pitch per 20oz lane
bar_height          = 26.0;       // Vertical profile height of carrier bar
bar_thickness       = 4.0;        // Structural wall thickness
clip_slot_width     = 3.6;        // Fits over rear plastic crossbar of Visi-Slide
clip_slot_depth     = 14.0;       // Engagement depth onto Visi-Slide rear lip
optical_center_z    = 88.9;       // ~3.5 in above glide floor (clears 3.25 in front ring)

// Pololu VL53L5CX Carrier (#3417) PCB Dimensions: 13mm x 18mm x 3mm
pcb_w               = 13.4;       // +0.4mm tolerance
pcb_h               = 18.4;       // +0.4mm tolerance
pcb_t               = 3.2;
lens_window_w       = 7.0;        // Clear aperture for 63 deg FoV (prevents crosstalk)
lens_window_h       = 5.0;

// Calculated Bar Length (split into 2 printable halves for standard 250mm beds)
total_bar_length    = num_lanes * lane_pitch; // 550.9 mm total across 7 lanes

// Sensor X-positions: Centered between Lane pairs (1-2, 3-4, 5-6) + Lane 7 center
sensor_x_positions  = [
    1.0 * lane_pitch,   // Sensor 0: covers Lanes 1 & 2
    3.0 * lane_pitch,   // Sensor 1: covers Lanes 3 & 4
    5.0 * lane_pitch,   // Sensor 2: covers Lanes 5 & 6
    6.5 * lane_pitch    // Sensor 3: covers Lane 7 (single outer lane)
];

// --- MODULE 1: REAR-LIP SNAP CLIP PROFILE ---
module rear_lip_clip(length) {
    difference() {
        // Main U-channel saddle + vertical riser
        union() {
            // Rear vertical backbone
            cube([length, bar_thickness, bar_height + clip_slot_depth]);
            // Top horizontal bridge over Visi-Slide rear rib
            translate([0, 0, clip_slot_depth])
                cube([length, clip_slot_width + 2*bar_thickness, bar_thickness]);
            // Front retention lip with chamfered lead-in
            translate([0, clip_slot_width + bar_thickness, 2.0])
                cube([length, bar_thickness, clip_slot_depth + bar_height - 2.0]);
            // Cable routing channel along rear face
            translate([0, -6.0, clip_slot_depth + 4.0])
                cube([length, 6.0, 10.0]);
        }
        // Hollow cable raceway
        translate([-1, -4.2, clip_slot_depth + 6.0])
            cube([length + 2, 4.5, 6.0]);
        // Zip-tie slots every 78.7mm
        for (x = [lane_pitch/2 : lane_pitch : length - 10]) {
            translate([x, -7, clip_slot_depth + 5.0])
                cube([3.5, 12, 8.0]);
        }
    }
}

// --- MODULE 2: VL53L5CX OPTICAL SHROUD & PCB HOLDER ---
module sensor_pod() {
    difference() {
        // Outer protective hood (shields emitter from stray overhead LED reflections)
        cube([pcb_w + 6.0, 12.0, pcb_h + 6.0], center=true);
        
        // PCB pocket from rear
        translate([0, -2.5, 0])
            cube([pcb_w, 8.0, pcb_h], center=true);
            
        // Angled optical window (63 deg FoV clearance cone so IR beam never hits PETG)
        translate([0, 3.5, 0])
            rotate([-90, 0, 0])
                hull() {
                    cube([lens_window_w, lens_window_h, 0.1], center=true);
                    translate([0, 0, 5.0])
                        cube([lens_window_w + 8.0, lens_window_h + 6.0, 0.1], center=true);
                }
    }
}

// --- MODULE 3: DOVETAIL SPLICE JOINT (FOR 2-PIECE BED PRINTING) ---
module dovetail_plug() {
    linear_extrude(height = bar_height)
        polygon(points=[[0,-3], [8,-5], [8,5], [0,3]]);
}

// --- MODULE 4: SHELF MULTIPLEXER (TCA9548A) SPLASHPROOF BOX ---
module mux_enclosure() {
    box_l = 46.0;
    box_w = 32.0;
    box_h = 18.0;
    difference() {
        cube([box_l, box_w, box_h]);
        translate([2.5, 2.5, 2.5])
            cube([box_l - 5.0, box_w - 5.0, box_h]);
        // Entry port for JST-JWPF 4-pin trunk cable
        translate([-1, box_w/2 - 5, 5])
            cube([5, 10, 8]);
        // Exit port for 4x sensor ribbon cables
        translate([box_l - 4, 4, 5])
            cube([6, box_w - 8, 8]);
    }
}

// --- ASSEMBLY RENDERING ---
if (render_mode == "assembly") {
    // Full 7-lane rear glide bar with 4 VL53L5CX sensor pods
    rear_lip_clip(total_bar_length);
    for (sx = sensor_x_positions) {
        translate([sx, bar_thickness + clip_slot_width + 5.0, clip_slot_depth + bar_height/2])
            sensor_pod();
    }
    // End-mounted TCA9548A Mux enclosure
    translate([-48, -10, clip_slot_depth])
        mux_enclosure();
} else if (render_mode == "bar_segment") {
    // Left half (4 lanes = 314.8mm; rotate 45 deg on 250x250 build plate)
    half_len = 4 * lane_pitch;
    rear_lip_clip(half_len);
    translate([half_len, bar_thickness/2, clip_slot_depth])
        dovetail_plug();
    for (sx = [sensor_x_positions[0], sensor_x_positions[1]]) {
        translate([sx, bar_thickness + clip_slot_width + 5.0, clip_slot_depth + bar_height/2])
            sensor_pod();
    }
} else if (render_mode == "sensor_shroud") {
    sensor_pod();
} else if (render_mode == "mux_box") {
    mux_enclosure();
}
