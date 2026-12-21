// Case for a Raspberry Pi 4 + 52Pi 7" HDMI touchscreen (1024x600)
// Two printed parts: the back shell (holds the Pi and cables) and the front bezel
// (clamps the screen into the shell and covers its edges). Four M3 screws hold them together.
//
// Every size below is a setting. The screen sizes come from a retailer listing, so
// MEASURE YOUR SCREEN WITH CALIPERS and change them before printing.
//
// Export:  openscad -D 'part="shell"' -o shell.stl pi-screen-case.scad
//          openscad -D 'part="bezel"' -o bezel.stl pi-screen-case.scad
// part = "shell", "bezel", or "assembly" (preview only)

part = "assembly";

/* [Screen: measure yours] */
scr_w = 165;      // screen outer width (mm)
scr_h = 100;      // screen outer height
scr_t = 8;        // screen thickness, glass to back of its driver board
win_w = 156;      // visible window in the bezel (a bit bigger than the picture area)
win_h = 88;
win_dx = 0;       // move the window if the picture isn't centred on the screen (+ = right)
win_dy = 0;       // (+ = up, as seen from the front)

/* [Case] */
clr     = 0.5;    // gap around the screen
wall    = 7;      // side walls (thick enough for the corner screws)
floor_t = 2.5;    // back panel
behind  = 34;     // room behind the screen for the Pi, cables and USB devices
bez_t   = 2.5;    // front bezel thickness
r       = 4;      // outer corner radius

/* [Screws] */
screw_pilot = 2.6;   // M3 self-tapping pilot hole in the shell
screw_clear = 3.4;   // M3 clearance hole in the bezel
screw_head  = 6.4;   // countersink diameter
screw_depth = 14;

/* [Raspberry Pi 4] */
pi_w = 85; pi_h = 56;
standoff_h = 6;      // board height above the back panel
standoff_d = 6;
pi_pilot   = 2.2;    // M2.5 self-tapping pilot
pi_gap_sd  = 4;      // gap between the Pi's microSD end and the right wall
pi_gap_bot = 4;      // gap between the Pi's GPIO edge and the bottom wall

/* [Mount] */
tripod_nut = true;   // 1/4-20 nut trap on the back for a phone/camera mount
tripod_x_frac = 0.25;

$fn = 48;

in_w  = scr_w + 2*clr;
in_h  = scr_h + 2*clr;
out_w = in_w + 2*wall;
out_h = in_h + 2*wall;
in_d  = behind + scr_t;
shell_h = floor_t + in_d;

// Pi footprint inside the shell, seen from the front: rotated 180 degrees, so the
// microSD end faces the right wall, the USB/Ethernet ports face left into the case,
// the GPIO header runs along the bottom, and the power/HDMI/audio edge faces up.
pi_x0 = wall + in_w - pi_gap_sd - pi_w;
pi_y0 = wall + pi_gap_bot;
pi_holes_std = [[3.5,3.5],[61.5,3.5],[3.5,52.5],[61.5,52.5]];
function pi_hole(p) = [pi_x0 + pi_w - p[0], pi_y0 + pi_h - p[1]];

corner_pts = [[r+0.5, r+0.5], [out_w-r-0.5, r+0.5], [r+0.5, out_h-r-0.5], [out_w-r-0.5, out_h-r-0.5]];

module rounded_box(w, h, d, rad) {
    hull() for (x=[rad, w-rad], y=[rad, h-rad]) translate([x,y,0]) cylinder(r=rad, h=d);
}

module slot(len, wid, h) {   // rounded slot along X
    hull() { cylinder(d=wid, h=h); translate([len,0,0]) cylinder(d=wid, h=h); }
}

module shell() {
    difference() {
        union() {
            difference() {
                rounded_box(out_w, out_h, shell_h, r);
                translate([wall, wall, floor_t]) cube([in_w, in_h, in_d + 1]);
            }
            // Corner ledges the screen rests on (45 degree undersides, no supports needed)
            for (c = [[0,0],[1,0],[0,1],[1,1]]) {
                cx = c[0] ? wall + in_w : wall;
                cy = c[1] ? wall + in_h : wall;
                sx = c[0] ? -1 : 1;  sy = c[1] ? -1 : 1;
                hull() {
                    translate([cx + (sx<0 ? -10 : 0), cy + (sy<0 ? -10 : 0), floor_t + behind - 3]) cube([10, 10, 3]);
                    translate([cx + (sx<0 ? -0.1 : 0), cy + (sy<0 ? -0.1 : 0), floor_t + behind - 13]) cube([0.1, 0.1, 0.1]);
                }
            }
            // Pi standoffs
            for (p = pi_holes_std) translate([pi_hole(p)[0], pi_hole(p)[1], 0])
                cylinder(d=standoff_d, h=floor_t + standoff_h);
            // Tripod nut boss
            if (tripod_nut) translate([wall + in_w*tripod_x_frac, out_h/2, 0]) cylinder(d=18, h=floor_t + 8);
        }
        // Corner screw holes
        for (p = corner_pts) translate([p[0], p[1], shell_h - screw_depth]) cylinder(d=screw_pilot, h=screw_depth + 1);
        // Pi standoff pilot holes
        for (p = pi_holes_std) translate([pi_hole(p)[0], pi_hole(p)[1], floor_t]) cylinder(d=pi_pilot, h=standoff_h + 1);
        // Tripod: 1/4-20 bolt hole and hex nut pocket (nut goes in from inside)
        if (tripod_nut) translate([wall + in_w*tripod_x_frac, out_h/2, -1]) {
            cylinder(d=6.8, h=floor_t + 10);
            translate([0,0,floor_t + 8 + 1 - 6]) cylinder(d=11.3/cos(30), h=7, $fn=6);
        }
        // microSD access slot in the right wall, level with the card under the Pi
        translate([wall + in_w - 1, pi_y0 + pi_h/2 - 9, floor_t + 1.5])
            cube([wall + 2, 18, standoff_h + 2]);
        // Cable exits (power in, AUX out) in the bottom and top walls, left side
        for (y = [-1, out_h - wall - 1]) translate([wall + 12, y, floor_t + 6])
            cube([22, wall + 2, 12]);
        // Vents in the back panel over the Pi
        for (i = [0:9]) translate([pi_x0 + 12 + i*6.5, pi_y0 + 12, -1]) rotate([0,0,90]) slot(32, 3, floor_t + 2);
        // Vents in the top wall (hot air out) and bottom wall (cool air in), right side
        for (i = [0:11]) for (y = [-1, out_h - wall - 1])
            translate([wall + in_w - 12 - i*7, y, floor_t + 8]) cube([3, wall + 2, behind - 16]);
    }
}

module bezel() {
    difference() {
        rounded_box(out_w, out_h, bez_t, r);
        translate([out_w/2 - win_w/2 + win_dx, out_h/2 - win_h/2 + win_dy, -1]) cube([win_w, win_h, bez_t + 2]);
        for (p = corner_pts) translate([p[0], p[1], -1]) {
            cylinder(d=screw_clear, h=bez_t + 2);
            // countersink on the front face (z=0 is the front; print this face down)
            translate([0,0,1]) cylinder(d1=screw_head, d2=screw_clear, h=(screw_head-screw_clear)/2);
        }
    }
}

// Rough screen and Pi stand-ins for the assembly preview
module screen_dummy() {
    translate([wall + clr, wall + clr, floor_t + behind]) color("#222") cube([scr_w, scr_h, scr_t]);
    translate([out_w/2 - win_w/2 + win_dx + 1, out_h/2 - win_h/2 + win_dy + 1, floor_t + behind + scr_t - 0.2])
        color("#2b6cb0") cube([win_w - 2, win_h - 2, 0.3]);
}
module pi_dummy() {
    translate([pi_x0, pi_y0, floor_t + standoff_h]) {
        color("green") cube([pi_w, pi_h, 1.6]);
        color("silver") translate([-2, 2, 1.6]) cube([21, 52, 16]);  // USB/Ethernet stack (left)
    }
}

if (part == "shell") shell();
else if (part == "bezel") mirror([0,0,0]) bezel();
else {
    color("#555") shell();
    screen_dummy();
    pi_dummy();
    color("#777", 0.9) translate([0, 0, shell_h + 0.01]) mirror([0,0,1]) translate([0,0,-bez_t]) bezel();
}
