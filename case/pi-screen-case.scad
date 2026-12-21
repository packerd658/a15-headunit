// Case for a Raspberry Pi 4 + 52Pi 7" HDMI touchscreen (1024x600)
// Two printed parts: the back shell (holds the Pi and cables) and the front bezel
// (clamps the screen into the shell and covers its edges). The bezel snaps on with eight
// flexible clips (or set snap=false to use four M3 screws instead).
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

/* [Snap fit] */
snap      = true;  // false = four M3 corner screws instead of clips
clip_w    = 10;    // clip width
clip_t    = 1.6;   // clip arm thickness (thicker = stiffer)
clip_len  = 18;    // arm length below the shell's top edge
hook_at   = 15;    // depth of the hook's flat top below the shell's top edge
hook      = 0.9;   // how far the hook sticks out
ch_d      = 2.6;   // depth of the channel the arm slides down, cut into the wall
arm_gap   = 0.8;   // gap between the arm and the inner wall face (room to flex)
// clip positions: [wall, offset from the middle of that wall]
// (with the fan on, the top wall's right-hand clip moves left to make room for it)

/* [Screws (only when snap=false)] */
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

/* [Fan] */
fan       = true;   // exhaust fan in the top wall, over the Pi
fan_size  = 30;     // 25, 30 or 40 (mm). 40 only fits if you raise `behind`
fan_t     = 10;     // fan thickness (7 or 10 are common): only used for the preview and the room check
fan_z0    = 3.5;    // height of the fan's lower edge above the outside bottom of the back panel
fan_x_off = 0;      // move the fan left (-) or right (+) from its spot over the Pi's processor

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

// Fan: hole spacing and grille for common sizes
fan_hole_sp = fan_size == 25 ? 20 : fan_size == 40 ? 32 : 24;
fan_hole_d  = 3.3;   // fits M3 or M2.5
// The Pi 4's processor is roughly 30 mm from the board's GPIO-end edge (estimate);
// with the Pi turned round that puts it here:
fan_cx = pi_x0 + pi_w - 30 + fan_x_off;
fan_cz = fan_z0 + fan_size/2;
assert(!fan || fan_z0 + fan_size <= floor_t + behind - 1, "Fan doesn't fit under the screen: make it smaller or raise `behind`");

clip_spots = fan
    ? [["L",-25],["L",25],["R",-25],["R",25],["B",-45],["B",45],["T",-45],["T",8]]
    : [["L",-25],["L",25],["R",-25],["R",25],["B",-45],["B",45],["T",-45],["T",45]];

corner_pts = [[r+0.5, r+0.5], [out_w-r-0.5, r+0.5], [r+0.5, out_h-r-0.5], [out_w-r-0.5, out_h-r-0.5]];

module rounded_box(w, h, d, rad) {
    hull() for (x=[rad, w-rad], y=[rad, h-rad]) translate([x,y,0]) cylinder(r=rad, h=d);
}

module slot(len, wid, h) {   // rounded slot along X
    hull() { cylinder(d=wid, h=h); translate([len,0,0]) cylinder(d=wid, h=h); }
}

// Clips are drawn in a local frame: x=0 is the inner face of the wall, +x points into the
// case, z=0 is the shell's top edge, and the clip hangs down (-z).
module at_clip(spot) {
    side = spot[0]; o = spot[1];
    if (side == "L") translate([wall, out_h/2 + o, shell_h]) children();
    if (side == "R") translate([wall + in_w, out_h/2 + o, shell_h]) rotate([0,0,180]) children();
    if (side == "B") translate([out_w/2 + o, wall, shell_h]) rotate([0,0,90]) children();
    if (side == "T") translate([out_w/2 + o, wall + in_h, shell_h]) rotate([0,0,-90]) children();
}

module clip_arm() {   // part of the bezel
    x0 = -arm_gap - clip_t;
    translate([x0, -clip_w/2, -clip_len]) cube([clip_t, clip_w, clip_len + bez_t/2]);
    // hook: flat top at -hook_at, ramp down to the tip
    translate([0, clip_w/2, 0]) rotate([90,0,0]) linear_extrude(clip_w)
        polygon([[x0 + 0.01, -hook_at], [x0 - hook, -hook_at], [x0 - hook, -hook_at - 0.6], [x0 + 0.01, -clip_len]]);
    // small gusset at the root
    translate([0, clip_w/2, 0]) rotate([90,0,0]) linear_extrude(clip_w)
        polygon([[x0 + clip_t - 0.01, 0.01], [x0 + clip_t + 0.8, 0.01], [x0 + clip_t - 0.01, -0.8]]);
}

module clip_cut() {   // cut from the shell
    cw = clip_w + 1;
    // channel the arm slides down, with a chamfered lead-in at the top
    translate([-ch_d, -cw/2, -clip_len - 1]) cube([ch_d + 0.01, cw, clip_len + 2]);
    hull() {
        translate([-ch_d - 1, -cw/2, -0.01]) cube([ch_d + 1, cw, 0.02 + 1]);
        translate([-ch_d, -cw/2, -1]) cube([ch_d, cw, 0.01]);
    }
    // catch window right through the wall: the hook snaps into it, and you push the hook in
    // through it with a small screwdriver to release the bezel
    translate([-wall - 1, -cw/2, -clip_len - 1]) cube([wall + 1.01, cw, clip_len + 1 - (hook_at - 0.1)]);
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
        // Snap-fit channels and catch windows
        if (snap) for (c = clip_spots) at_clip(c) clip_cut();
        // Corner screw holes
        if (!snap) for (p = corner_pts) translate([p[0], p[1], shell_h - screw_depth]) cylinder(d=screw_pilot, h=screw_depth + 1);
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
        // Fan in the top wall: grille, screw holes (counterbored from outside so short screws reach)
        if (fan) translate([fan_cx, out_h, fan_cz]) rotate([90,0,0]) {
            intersection() {
                translate([0,0,-1]) cylinder(d=fan_size - 3, h=wall + 2);
                for (i = [-6:6]) translate([i*4.5 - 1.25, -fan_size/2, -1]) cube([2.5, fan_size, wall + 2]);
            }
            for (a = [-1,1], b = [-1,1]) translate([a*fan_hole_sp/2, b*fan_hole_sp/2, -1]) {
                cylinder(d=fan_hole_d, h=wall + 2);
                cylinder(d=6.2, h=1 + wall - 3);   // leaves 3 mm of wall under the screw head
            }
        }
        // Vents in the top wall (hot air out, unless the fan does that) and bottom wall (cool air in)
        for (i = [0:11]) for (y = fan ? [-1] : [-1, out_h - wall - 1])
            translate([wall + in_w - 12 - i*7, y, floor_t + 8]) cube([3, wall + 2, behind - 24]);
    }
}

// Bezel as it sits on the shell: back face at z=shell_h, front face on top, clips hanging down.
module bezel_in_place() {
    difference() {
        translate([0, 0, shell_h]) rounded_box(out_w, out_h, bez_t, r);
        translate([out_w/2 - win_w/2 + win_dx, out_h/2 - win_h/2 + win_dy, shell_h - 1]) cube([win_w, win_h, bez_t + 2]);
        if (!snap) for (p = corner_pts) translate([p[0], p[1], shell_h - 1]) {
            cylinder(d=screw_clear, h=bez_t + 2);
            // countersink on the front face
            translate([0, 0, bez_t + 1 - (screw_head-screw_clear)/2 + 0.01])
                cylinder(d1=screw_clear, d2=screw_head, h=(screw_head-screw_clear)/2);
        }
    }
    if (snap) for (c = clip_spots) at_clip(c) clip_arm();
}

// For printing: front face down at z=0, clips pointing up
module bezel() { translate([0, 0, shell_h + bez_t]) mirror([0,0,1]) bezel_in_place(); }

// Rough screen and Pi stand-ins for the assembly preview
module screen_dummy() {
    translate([wall + clr, wall + clr, floor_t + behind]) color("#222") cube([scr_w, scr_h, scr_t]);
    translate([out_w/2 - win_w/2 + win_dx + 1, out_h/2 - win_h/2 + win_dy + 1, floor_t + behind + scr_t - 0.2])
        color("#2b6cb0") cube([win_w - 2, win_h - 2, 0.3]);
}
module fan_dummy() {
    if (fan) translate([fan_cx - fan_size/2, wall + in_h - fan_t, fan_z0]) color("#333") cube([fan_size, fan_t, fan_size]);
}
module pi_dummy() {
    translate([pi_x0, pi_y0, floor_t + standoff_h]) {
        color("green") cube([pi_w, pi_h, 1.6]);
        color("silver") translate([-2, 2, 1.6]) cube([21, 52, 16]);  // USB/Ethernet stack (left)
    }
}

if (part == "shell") shell();
else if (part == "bezel") bezel();
else {
    color("#555") shell();
    screen_dummy();
    pi_dummy();
    fan_dummy();
    color("#777", 0.9) bezel_in_place();
}
