// Modular bench-top herb planter
// Sized for the Prusa MK4S (250 x 210 x 220 mm). Everything prints without supports.
//
// Parts
//   box     outer planter, 1 or 2 grid units long, with or without a corner fill chute
//   insert  drop-in false floor that holds the soil above the water
//   key     bow-tie that drops into the slots of two neighbouring boxes
//   plug    cover that fills an unused slot flush with the wall, blank or engraved with a name
//   rim     optional clip-on trim that hides the key and plug tabs along the top edge
//   float   water-level gauge for the fill chute: a float plus a stem that rises at the rim
//
// Version 2 trim (rim2, key2, plug2) fits the same boxes. Its rim has no clips:
// the keys and covers drop through it into the slots and pin it down.
//
// All dimensions in mm.

/* [What to render] */
part = "demo"; // [demo, demo_rim, demo2, demo_tall, section, box, insert, key, key_step, plug, plugs, rim, key2, key2_step, plug2, plugs2, rim2, float, float_stem, demo_float, fit_test]
// Box length in grid units
units = 1; // [1:single, 2:double]
// true: soil-filled wick foot dips into the water. false: drainage only (thyme).
wick = true;
// false: plain box with no fill chute. Pair it with the drain insert and water from the top.
chute = true;
// Name engraved on the plug. Leave empty for a blank cover.
label = "";

/* [Grid] */
// Centre-to-centre spacing of boxes
pitch = 120;
// Air gap between neighbouring boxes
gap = 0.3;
// Overall height. Roughly 24 mm less than this is usable soil depth. 200 is the tall
// box for coriander; it takes the same inserts and rims and keys to standard boxes.
height = 150;
// Height of the tall box shown in the tall demo
tall_height = 200;

/* [Shell] */
wall = 2.0;
floor_t = 2.0;
corner_r = 6;
// Chamfer on the bottom edge so first-layer squish cannot hold boxes apart
foot_chamfer = 0.8;

/* [Reservoir and false floor] */
// Depth of water under the false floor
reservoir_h = 10;
plate_t = 2.0;
// Clearance between insert and box, per side
fit = 0.4;
hole_d = 2.5;
hole_pitch = 8;
leg_d = 6;
// Inside diameter of the wick foot
cup_id = 44;
cup_wall = 1.6;
slit_w = 2;

/* [Fill chute] */
// Inside radius of the quarter-round chute in the corner
chute_r = 28;
chute_wall = 1.6;
window_w = 7;

/* [Float gauge] */
// Gap between the float and the chute walls
float_clear = 1.2;
// Overall height of the float
float_h = 6;
float_wall = 0.5;
float_roof = 0.6;
stem_t = 1.0;
stem_w = 2.4;
// How far the stem tip stands above the wall top when the reservoir is empty.
// 3 puts it level with the top of a fitted rim.
stem_tip = 3;
// How far the fork on the stem is squeezed by the float (per side)
stem_grip = 0.15;
// Water depth shown in the float preview
float_level = 8;

/* [Dovetail slots and keys] */
slot_neck = 6;
slot_depth = 2.6;
slot_angle = 30;
// Height of the standard box. Slots on every box stop at the same level, slot_len
// below this rim, so boxes of different heights key together.
std_height = 150;
// Length of a key, and how far the slots run down from the rim of a standard box
slot_len = 30;
// Material left behind the slot
slot_back = 1.4;
// Key clearance, per side. Raise to 0.25-0.3 if keys are tight.
key_clear = 0.2;
cap_t = 1.2;

/* [Clip-on rim] */
// Thickness of the trim that sits on top of the wall
rim_t = 3.0;
// Width of the trim, measured in from the outside face
rim_band = 6;
rim_chamfer = 0.8;
// Gap between the spring tabs and the inside of the wall
rim_clear = 0.15;
tab_t = 1.2;
tab_w = 8;
tab_len = 12;
// Height of the catch on each tab. Lower it if the rim is too hard to press on.
tab_bump = 0.6;
// Shallow groove inside the box that the tabs click into
detent_depth = 0.4;
// Distance of that groove below the top of the wall
detent_z = 9;

/* [Version 2 trim] */
// Extra width on the flanks of v2 keys and covers so they grip the slot.
// 0 = loose drop-in fit. Raise in steps of 0.05 if the rim lifts too easily.
key_grip = 0.3;
// Length of the gripping band
grip_len = 4;
// How far below the wall top the gripping band starts
grip_depth = 16;

/* [Plug labels] */
label_font = "DIN Alternate:style=Bold";
// Letter height. The plug face is only about 5 mm wide.
label_size = 3.9;
// Engraving depth (two 0.2 mm layers)
label_depth = 0.4;
// Small bevel on the face edges so the plug drops in easily
plug_chamfer = 0.3;

/* [Hidden] */
$fa = 2;
$fs = 0.4;
eps = 0.01;

slot_wide = slot_neck + 2 * slot_depth * tan(slot_angle);
rib_out = max(0, slot_depth + slot_back - wall); // how far the rib stands into the box
rib_face = slot_wide + 2 * slot_back;
rib_base = rib_face + 2 * rib_out;
chute_ro = chute_r + chute_wall;
cup_od = cup_id + 2 * cup_wall;
window_h = reservoir_h - 2;
slit_h = reservoir_h - 3;
// spring tabs sit midway between the slot rib and where the chute meets the wall
tab_off = (rib_base / 2 + pitch / 2 - gap / 2 - wall - chute_ro) / 2;
cap_x = gap + 2 * (wall + rib_out);
cap_y = slot_wide + 4;
slot_z = std_height - slot_len;       // bottom of the slots on every box
slot_run = height - slot_z;           // slot length on this box
key_h = slot_run - 1;                 // body length of this box's keys and covers
step_len = slot_len - 1.5;            // two-sided length of a version 1 step key: it stops
                                      // 0.5 mm below the standard rim, under that box's trim

function len_x(n) = n * pitch - gap;
W = pitch - gap;

// [x, y, rotation]: local +x points into the wall, local y runs along it
function slots(n) = concat(
    [for (i = [0 : n - 1]) [(i + 0.5) * pitch - gap / 2, 0, 90]],
    [for (i = [0 : n - 1]) [(i + 0.5) * pitch - gap / 2, W, -90]],
    [[0, W / 2, 0], [len_x(n), W / 2, 180]]
);

function cups(n) = [for (i = [0 : n - 1]) [(i + 0.5) * pitch - gap / 2, W / 2]];

function legs(n, ch = true) =
    let (e = wall + 9, c = wall + chute_ro + 7, s = wall + 7, L = len_x(n))
    concat(
        [[L - e, e], [L - e, W - e], [e, W - e]],
        ch ? [[c, s], [s, c]] : [[e, e]],
        // mid-edge feet so the deck does not sag between the corners
        [[e, W / 2], [L - e, W / 2]],
        [for (i = [0 : n - 1], y = [e, W - e]) [(i + 0.5) * pitch - gap / 2, y]],
        n > 1 ? [for (i = [1 : n - 1], y = [s, W - s]) [i * pitch - gap / 2, y]] : []
    );

// ---------- 2D profiles ----------

module outer2d(n) {
    translate([corner_r, corner_r])
        offset(r = corner_r)
            square([len_x(n) - 2 * corner_r, W - 2 * corner_r]);
}

module cavity2d(n) {
    offset(r = -wall) outer2d(n);
}

module at_slots(n) {
    for (s = slots(n)) translate([s[0], s[1]]) rotate(s[2]) children();
}

// Dovetail slot, mouth on the outer wall face at x = 0. ext extends it outwards.
module slot2d(ext = 1) {
    polygon([
        [-ext, -slot_neck / 2], [0, -slot_neck / 2],
        [slot_depth, -slot_wide / 2], [slot_depth, slot_wide / 2],
        [0, slot_neck / 2], [-ext, slot_neck / 2]
    ]);
}

// Full-height rib on the inside of the wall that backs up the slot
module rib2d() {
    polygon([
        [wall - 0.1, -rib_base / 2], [wall + rib_out, -rib_face / 2],
        [wall + rib_out, rib_face / 2], [wall - 0.1, rib_base / 2]
    ]);
}

module chute_ring2d() {
    translate([wall, wall]) difference() {
        circle(r = chute_ro);
        circle(r = chute_r);
    }
}

module key2d() {
    offset(delta = -key_clear) union() {
        translate([gap / 2, 0]) slot2d(gap / 2 + eps);
        mirror([1, 0]) translate([gap / 2, 0]) slot2d(gap / 2 + eps);
    }
}

module insert2d(n, ch = true) {
    difference() {
        offset(delta = -fit) difference() {
            cavity2d(n);
            at_slots(n) rib2d();
        }
        if (ch) translate([wall, wall]) circle(r = chute_ro + fit);
    }
}

function hole_ok(n, p, use_wick, ch = true) =
    (!ch || norm(p - [wall, wall]) > chute_ro + fit + hole_d / 2 + 1.5)
    && min([for (l = legs(n, ch)) norm(p - l)]) > leg_d / 2 + hole_d / 2 + 1
    && min([for (c = cups(n))
            let (d = norm(p - c))
            (d > cup_od / 2 + hole_d / 2 + 1
             || (!use_wick && d < cup_id / 2 - hole_d / 2 - 1)) ? 1 : 0]) > 0;

module holes2d(n, use_wick, ch = true) {
    m = wall + 6;
    L = len_x(n);
    nx = floor((L - 2 * m) / hole_pitch);
    ny = floor((W - 2 * m) / hole_pitch);
    x0 = L / 2 - nx * hole_pitch / 2;
    y0 = W / 2 - ny * hole_pitch / 2;
    for (i = [0 : nx], j = [0 : ny]) {
        p = [x0 + i * hole_pitch, y0 + j * hole_pitch];
        if (hole_ok(n, p, use_wick, ch)) translate(p) circle(d = hole_d, $fn = 16);
    }
}

// ---------- parts ----------

module box(n = 1, ch = true, h = height) {
    difference() {
        union() {
            hull() {
                linear_extrude(eps) offset(r = -foot_chamfer) outer2d(n);
                translate([0, 0, foot_chamfer]) linear_extrude(eps) outer2d(n);
            }
            translate([0, 0, foot_chamfer])
                linear_extrude(h - foot_chamfer) outer2d(n);
        }
        // soil cavity, leaving the ribs and the chute wall standing
        translate([0, 0, floor_t]) linear_extrude(h) difference() {
            cavity2d(n);
            at_slots(n) rib2d();
            if (ch) chute_ring2d();
        }
        // key slots, open at the rim, down to the same level on every box
        translate([0, 0, slot_z])
            linear_extrude(h - slot_z + 1) at_slots(n) slot2d();
        // detent groove for the clip-on rim (plain wall only, never behind a rib or the chute)
        for (k = [0 : 7]) {
            z = -detent_depth + k * detent_depth / 4;
            d = detent_depth - abs(z + detent_depth / 8);
            translate([0, 0, h - detent_z + z]) linear_extrude(detent_depth / 4 + eps)
                difference() {
                    offset(delta = d) cavity2d(n);
                    cavity2d(n);
                    at_slots(n) translate([0, -rib_base / 2 - 1]) square([wall + 1, rib_base + 2]);
                    if (ch) translate([wall, wall]) difference() {
                        circle(r = chute_ro + 1);
                        circle(r = chute_r - 1);
                    }
                }
        }
        // windows letting water out of the chute and under the false floor
        if (ch) translate([wall, wall, floor_t]) for (a = [22.5, 45, 67.5])
            rotate(a) translate([chute_r - 1, -window_w / 2, 0])
                cube([chute_wall + 2, window_w, window_h]);
    }
}

// False floor as it sits in the box: feet at z = 0, soil deck on top
module insert_use(n = 1, use_wick = true, ch = true) {
    translate([0, 0, reservoir_h]) linear_extrude(plate_t) difference() {
        insert2d(n, ch);
        holes2d(n, use_wick, ch);
        if (use_wick) for (c = cups(n)) translate(c) circle(d = cup_id);
    }
    for (p = legs(n, ch)) translate(p) cylinder(d = leg_d, h = reservoir_h + eps);
    for (c = cups(n)) translate(c) difference() {
        cylinder(d = cup_od, h = reservoir_h + eps);
        translate([0, 0, -1]) cylinder(d = cup_id, h = reservoir_h + 2);
        for (a = [0 : 45 : 315]) rotate(a)
            translate([cup_id / 2 - 1, -slit_w / 2, -1])
                cube([cup_wall + 2, slit_w, slit_h + 1]);
    }
}

// Print orientation: deck on the bed, feet up
module insert_print(n = 1, use_wick = true, ch = true) {
    translate([0, W, reservoir_h + plate_t]) rotate([180, 0, 0])
        insert_use(n, use_wick, ch);
}

module cap2d(x0, x1) {
    translate([x0 + 1, -cap_y / 2 + 1]) offset(r = 1)
        square([x1 - x0 - 2, cap_y - 2]);
}

// Print orientation: cap on the bed. len is the body length, key_h for this box's height.
module key(len = key_h) {
    linear_extrude(cap_t) cap2d(-cap_x / 2, cap_x / 2);
    translate([0, 0, cap_t - eps]) {
        linear_extrude(len - 2) key2d();
        translate([0, 0, len - 2 - eps]) linear_extrude(2, scale = 0.85) key2d();
    }
}

// One half of a key: the slot on the +x side of the joint (m = 1 for the -x side)
module key_half2d(m = 0) {
    mirror([m, 0]) offset(delta = -key_clear) translate([gap / 2, 0]) slot2d(gap / 2 + eps);
}

// Key between a tall box (+x) and a standard one (-x). The tall-side half runs the
// whole length; the standard-side half only where the two slots overlap, growing out
// of the joint line at 45 degrees so it prints cap down without support. The tab
// covers the tall wall only.
module key_step(len = key_h) {
    one = len - step_len;                 // one-sided length under the tall rim
    ramp = slot_depth + gap / 2;          // height over which the second half grows out
    neck = slot_neck - 2 * key_clear;
    linear_extrude(cap_t) cap2d(gap / 2, cap_x / 2);
    translate([0, 0, cap_t - eps]) {
        linear_extrude(len - 2) key_half2d();
        translate([0, 0, len - 2 - eps]) linear_extrude(2, scale = 0.85) key_half2d();
        hull() {
            translate([-eps, -neck / 2, one]) cube([2 * eps, neck, eps]);
            translate([0, 0, one + ramp]) linear_extrude(eps) key_half2d(1);
        }
        translate([0, 0, one + ramp]) linear_extrude(step_len - ramp - 2) key_half2d(1);
        translate([0, 0, len - 2 - eps]) linear_extrude(2, scale = 0.85) key_half2d(1);
        // bridge across the joint line between the two halves
        translate([-key_clear - eps, -neck / 2, one])
            cube([2 * key_clear + 2 * eps, neck, step_len - 1.5]);
    }
}

// Half-width of the plug at a given depth behind the wall face
function plug_hw(d) = slot_neck / 2 + d * tan(slot_angle) - key_clear / cos(slot_angle);
plug_d = slot_depth - key_clear;

module label2d(txt, cx = (slot_len - 1) / 2) {
    max_len = slot_len - 4;
    w = textmetrics(txt, size = label_size, font = label_font).size.x;
    translate([cx, 0]) scale([min(1, max_len / w), 1])
        text(txt, size = label_size, font = label_font, halign = "center", valign = "center");
}

// Print orientation: on its back, face (and any lettering) up.
// x runs down the slot from the rim, z = plug_d is the face that ends up flush with the wall.
// inlay fills the lettering with a dark solid, for previews only.
module plug(txt = "", inlay = false, len = key_h) {
    c = plug_chamfer;
    color("#e8e2d0") difference() {
        union() {
            translate([-eps, 0, 0]) rotate([90, 0, 90]) linear_extrude(len + eps) polygon([
                [-plug_hw(plug_d), 0], [plug_hw(plug_d), 0],
                [plug_hw(c), plug_d - c], [plug_hw(c) - c, plug_d],
                [-(plug_hw(c) - c), plug_d], [-plug_hw(c), plug_d - c]
            ]);
            translate([-cap_t, -cap_y / 2, 0]) cube([cap_t, cap_y, plug_d]);
        }
        if (txt != "") translate([0, 0, plug_d - label_depth])
            linear_extrude(label_depth + 1) label2d(txt);
    }
    if (txt != "" && inlay) color("#222") translate([0, 0, plug_d - label_depth])
        linear_extrude(label_depth - 0.05) label2d(txt);
}

// A row of plugs for the preview image
module plugs() {
    names = ["", "BASIL", "CORIANDER", "THYME"];
    for (i = [0 : len(names) - 1]) translate([0, i * (cap_y + 3), 0]) {
        plug(names[i], inlay = true);
    }
}

// ---------- clip-on rim ----------

module frame2d(n, ch = true) {
    difference() {
        outer2d(n);
        difference() {
            offset(r = -(rim_band - wall)) cavity2d(n);
            // band that follows the top of the chute wall
            if (ch) translate([wall, wall]) difference() {
                circle(r = chute_ro + 1.5);
                circle(r = chute_r - 1.5);
            }
        }
    }
}

// One spring tab in slot-local coordinates (x into the box, y along the wall)
module rim_tab() {
    x0 = wall + rim_clear;
    x1 = x0 + tab_t;
    zg = height - detent_z;
    rotate([90, 0, 0]) linear_extrude(tab_w, center = true) polygon([
        [x0, height + eps], [x0, zg + tab_bump], [x0 - tab_bump, zg], [x0, zg - tab_bump],
        [x0, height - tab_len], [x1, height - tab_len],
        [x1, height - 1.5], [x1 + 1.5, height + eps]
    ]);
}

// The trim band itself, sitting on top of the wall, bevelled on its top edges
module rim_plate(n, ch) {
    steps = round(rim_chamfer / 0.2);
    translate([0, 0, height]) {
        linear_extrude(rim_t - rim_chamfer) frame2d(n, ch);
        for (k = [0 : steps - 1])
            translate([0, 0, rim_t - rim_chamfer + k * rim_chamfer / steps - eps])
                linear_extrude(rim_chamfer / steps + eps)
                    offset(delta = -(k + 1) * rim_chamfer / steps) frame2d(n, ch);
    }
}

// As fitted: trim on top of the wall, tabs hanging down inside
module rim_use(n = 1, ch = true) {
    difference() {
        rim_plate(n, ch);
        // pockets over the key and plug tabs
        translate([0, 0, height - eps]) linear_extrude(cap_t + 0.3)
            at_slots(n) translate([-1, -cap_y / 2 - 0.75])
                square([wall + rib_out + 1.5, cap_y + 1.5]);
    }
    at_slots(n) for (y = [-tab_off, tab_off]) translate([0, y, 0]) rim_tab();
}

// Print orientation: visible face on the bed, tabs up
module rim_print(n = 1, ch = true) {
    translate([0, W, height + rim_t]) rotate([180, 0, 0]) rim_use(n, ch);
}

// ---------- version 2: rim pinned on by the keys and covers ----------
//
// The rim has a notch over every slot, so each slot carries on up through it.
// Keys and covers drop through the rim into the box. Their heads sit in pockets
// in the rim's top face, level with it, and hold the rim down. Nothing clips
// inside the box, and one rim per box type suits any layout.

v2_head_gap = 0.1;                      // heads sit this far below the rim top
v2_drop = rim_t - cap_t - v2_head_gap;  // rim thickness under each head
v2_len = v2_drop + key_h;               // body length below the head
v2_head_x = gap / 2 + plug_d;           // head reach from the joint line

// Half of a key, or a whole cover, in slot coordinates: face at x = 0, x into the wall.
// e widens the flanks, c bevels the face edges.
module half2d(e = 0, c = 0.001) {
    polygon([
        [0, -(plug_hw(c) - c + e)], [c, -(plug_hw(c) + e)], [plug_d, -(plug_hw(plug_d) + e)],
        [plug_d, plug_hw(plug_d) + e], [c, plug_hw(c) + e], [0, plug_hw(c) - c + e]
    ]);
}

module half_slice(z, e, c) {
    translate([0, 0, z]) linear_extrude(eps) half2d(e, c);
}

// The same profile as a bar along z, with a tapered tip and a slightly fatter gripping band
module half_bar(c = 0.001, len = v2_len) {
    g = key_grip;
    z0 = v2_drop + grip_depth;
    linear_extrude(len - 1.5) half2d(0, c);
    hull() { half_slice(len - 1.5 - eps, 0, c); half_slice(len - eps, -0.5, c); }
    if (g > 0) {
        hull() { half_slice(z0, 0, c); half_slice(z0 + g, g, c); }
        translate([0, 0, z0 + g]) linear_extrude(grip_len) half2d(g, c);
        hull() { half_slice(z0 + g + grip_len, g, c); half_slice(z0 + 2 * g + grip_len, 0, c); }
    }
}

// Print orientation: head on the bed
module key2(len = key_h) {
    L = v2_drop + len;
    translate([-v2_head_x, -cap_y / 2, 0]) cube([2 * v2_head_x, cap_y, cap_t]);
    translate([0, 0, cap_t - eps]) {
        for (m = [0, 1]) mirror([m, 0, 0]) translate([gap / 2, 0, 0]) half_bar(len = L);
        translate([-gap / 2 - eps, -plug_hw(0), 0])
            cube([gap + 2 * eps, 2 * plug_hw(0), L - 1.5]);
    }
}

// Standard-box half of a version 2 step key: a plain bar from z0 to z1 with the usual
// tapered tip, growing out of the joint line at 45 degrees over the ramp above z0
module half_run(z0, z1, c = 0.001) {
    ramp = plug_d + gap / 2;
    hull() {
        translate([-gap / 2 - eps, -plug_hw(0), z0 - ramp]) cube([eps, 2 * plug_hw(0), eps]);
        half_slice(z0, 0, c);
    }
    translate([0, 0, z0]) linear_extrude(z1 - 1.5 - z0) half2d(0, c);
    hull() { half_slice(z1 - 1.5 - eps, 0, c); half_slice(z1 - eps, -0.5, c); }
}

// Version 2 key between a tall box (+x) and a standard one (-x). Prints head down.
// The standard-side half runs from flush with the top of that box's trim to the slot
// bottom, filling the trim's slot notch; its lead-in sits in the open above the trim.
module key2_step(len = key_h) {
    L = v2_drop + len;
    std_run = rim_t - v2_head_gap + slot_len - 1; // standard trim top to slot bottom
    zs = L - std_run;
    ramp = plug_d + gap / 2;
    translate([gap / 2, -cap_y / 2, 0]) cube([v2_head_x - gap / 2, cap_y, cap_t]);
    translate([0, 0, cap_t - eps]) {
        translate([gap / 2, 0, 0]) half_bar(len = L);
        mirror([1, 0, 0]) translate([gap / 2, 0, 0]) half_run(zs, L);
        translate([-gap / 2 - eps, -plug_hw(0), zs - ramp])
            cube([gap + 2 * eps, 2 * plug_hw(0), L - 1.5 - zs + ramp]);
    }
}

// Print orientation: on its back, face and lettering up (same as the v1 plug)
module plug2(txt = "", inlay = false, len = key_h) {
    cx = v2_drop + (slot_len - 1) / 2;
    color("#e8e2d0") difference() {
        union() {
            translate([-eps, 0, 0]) multmatrix([[0, 0, 1, 0], [0, 1, 0, 0], [-1, 0, 0, plug_d]])
                half_bar(plug_chamfer, v2_drop + len);
            translate([-cap_t, -cap_y / 2, 0]) cube([cap_t, cap_y, plug_d]);
        }
        if (txt != "") translate([0, 0, plug_d - label_depth])
            linear_extrude(label_depth + 1) label2d(txt, cx);
    }
    if (txt != "" && inlay) color("#222") translate([0, 0, plug_d - label_depth])
        linear_extrude(label_depth - 0.05) label2d(txt, cx);
}

module plugs2() {
    names = ["", "BASIL", "CORIANDER", "THYME"];
    for (i = [0 : len(names) - 1]) translate([0, i * (cap_y + 3), 0])
        plug2(names[i], inlay = true);
    translate([0, -cap_y - 3, 0]) rotate([0, 90, 0]) translate([-v2_head_x, 0, 0]) color("#555") key2();
}

module rim2_use(n = 1, ch = true) {
    difference() {
        rim_plate(n, ch);
        // the slot carries on up through the rim
        translate([0, 0, height - 1]) linear_extrude(rim_t + 2) at_slots(n) slot2d();
        // pockets for the heads of keys and covers
        translate([0, 0, height + v2_drop]) linear_extrude(rim_t) at_slots(n)
            translate([-1, -cap_y / 2 - 0.25]) square([1 + plug_d + 0.3, cap_y + 0.5]);
    }
}

// Print orientation: as fitted, flat underside on the bed
module rim2_print(n = 1, ch = true) {
    translate([0, 0, -height]) rim2_use(n, ch);
}

// Ten-minute print: the top of one wall with a slot, on a small pad.
// Print two plus a key to check the fit before committing to a full box.
module fit_test() {
    L = len_x(1);
    w = 36;
    z0 = height - slot_len - 4;
    translate([-(L - w) / 2, 0, -z0]) intersection() {
        box(1);
        translate([(L - w) / 2, -1, z0]) cube([w, wall + rib_out + 1 + eps, height]);
    }
    cube([w, 14, 0.8]);
}

// ---------- float gauge ----------
//
// An upturned cup that sits in the fill chute and traps air under its roof, so it
// floats without needing a sealed hollow. A thin stem stands in a slotted post in
// the middle of the float and reaches the rim. A crossbar near the top of the stem
// rides between the box walls and the chute wall and keeps everything upright.

bar_wall_clear = 0.8;                       // crossbar ends to the box walls
bar_r = chute_r - 1.0;                      // crossbar ends ride inside this radius
bar_a = bar_wall_clear * sqrt(2);
stem_r = (bar_a + sqrt(2 * bar_r * bar_r - bar_a * bar_a)) / 2;  // stem distance from the corner
bar_half = stem_r - bar_a;
stem_xy = [wall + stem_r / sqrt(2), wall + stem_r / sqrt(2)];
fork_w = 3.0;                               // width of the stem fork, relaxed
post_slot = [fork_w + 0.1, stem_t + 0.25];
post_wall = 0.6;
stem_len = height + stem_tip - floor_t - float_h;   // shoulder to tip
// Crossbar height above the shoulder. Low enough that it never reaches the rim's
// click groove in the box wall, even with the reservoir brim full.
bar_y = height - detent_z - 12 - floor_t - float_h;
// Water depth at which the float lifts off: its weight spread over its footprint.
// Measured from the meshes: 1.34 g for float and stem in PETG over 5.03 cm2.
float_draft = 2.7;

module chute_in2d() {
    intersection() {
        cavity2d(1);
        translate([wall, wall]) circle(r = chute_r);
    }
}

module float_body2d() {
    offset(r = 1.5) offset(delta = -float_clear - 1.5) chute_in2d();
}

// Footprint with small stand-off bumps so a wet float cannot cling flat to a wall
module float2d() {
    float_body2d();
    intersection() {
        offset(delta = -float_clear + 0.5) chute_in2d();
        union() {
            for (d = [9, 20]) {
                translate([wall + d, wall + float_clear]) circle(r = 0.8, $fn = 24);
                translate([wall + float_clear, wall + d]) circle(r = 0.8, $fn = 24);
            }
            for (a = [22, 45, 68]) translate([wall, wall]) rotate(a)
                translate([chute_r - float_clear, 0]) circle(r = 0.8, $fn = 24);
        }
    }
}

// As it sits on the box floor: roof up, open underneath
module float_use() {
    translate([0, 0, floor_t]) {
        difference() {
            linear_extrude(float_h) float2d();
            translate([0, 0, -eps]) linear_extrude(float_h - float_roof + eps)
                offset(delta = -float_wall) float_body2d();
            translate(stem_xy) rotate(-45) translate([0, 0, float_h / 2])
                cube([post_slot[0], post_slot[1], float_h + 1], center = true);
        }
        // slotted post the stem stands in. It runs the full depth so no air escapes up it.
        translate(stem_xy) rotate(-45) linear_extrude(float_h - float_roof + eps) difference() {
            square([post_slot[0] + 2 * post_wall, post_slot[1] + 2 * post_wall], center = true);
            square(post_slot, center = true);
        }
    }
}

// Print orientation: roof on the bed
module float_print() {
    translate([0, pitch / 2, floor_t + float_h]) rotate([180, 0, 0]) float_use();
}

// Stem outline lying flat: x across, y up the stem, y = 0 where it rests on the float roof
module stem2d() {
    tongue = float_h - 1;
    prong = (fork_w - 0.8) / 2;
    difference() {
        union() {
            // fork that springs into the post
            for (m = [0, 1]) mirror([m, 0]) polygon([
                [0.4, -tongue], [0.4 + prong - 0.3, -tongue],
                [fork_w / 2 + stem_grip, -tongue + 1.2], [fork_w / 2 + stem_grip, -tongue + 2.2],
                [fork_w / 2, -tongue + 3.2], [fork_w / 2, 0.01], [0, 0.01], [0, -tongue + 4]
            ]);
            // shoulder that rests on the roof
            polygon([[-3.5, 0], [3.5, 0], [3.5, 2], [stem_w / 2, 7], [-stem_w / 2, 7]]);
            translate([-stem_w / 2, 0]) square([stem_w, stem_len - stem_w / 2]);
            translate([0, stem_len - stem_w / 2]) circle(d = stem_w, $fn = 24);
            // crossbar
            hull() for (x = [-1, 1]) translate([x * (bar_half - 1.1), bar_y]) circle(r = 1.1, $fn = 24);
            // marks every 2 mm on the part that shows above the rim
            for (k = [0 : 6]) translate([0, stem_len - 2 - 2 * k - 0.4])
                square([stem_w / 2 + (k % 2 == 0 ? 1.4 : 0.8), 0.8]);
        }
        // slit between the prongs, running up into the shoulder
        translate([-0.4, -tongue - 1]) square([0.8, tongue + 4]);
        translate([0, 3]) circle(d = 0.8, $fn = 16);
    }
}

module stem_print() {
    translate([bar_half + 1, float_h, 0]) linear_extrude(stem_t) stem2d();
}

// Float and stem in the chute, lifted by rise
module float_placed(rise = 0) {
    translate([0, 0, rise]) {
        float_use();
        translate([stem_xy[0], stem_xy[1], floor_t + float_h]) rotate(-45) rotate([90, 0, 0])
            translate([0, 0, -stem_t / 2]) linear_extrude(stem_t) stem2d();
    }
}

// ---------- previews ----------

// Parts fitted to a box of height h (keys and covers take their length from it)
module key_placed(x, y, rot = 0, h = height) {
    translate([x, y, h + cap_t]) rotate([180, 0, rot]) key(h - slot_z - 1);
}

// Step key with the tall box (height h) on the side the key's +x points to after rot
module key_step_placed(x, y, rot = 0, h = height) {
    translate([x, y, h + cap_t]) rotate([180, 0, rot]) key_step(h - slot_z - 1);
}

// Plug fitted in slot i of an n-unit box
module plug_placed(n, i, txt = "", h = height) {
    s = slots(n)[i];
    translate([s[0], s[1], 0]) rotate(s[2])
        multmatrix([[0, 0, -1, plug_d], [0, -1, 0, 0], [-1, 0, 0, h]])
            plug(txt, inlay = true, len = h - slot_z - 1);
}

module key2_placed(x, y, rot = 0, h = height) {
    translate([x, y, h + rim_t - v2_head_gap]) rotate([180, 0, rot]) key2(h - slot_z - 1);
}

module key2_step_placed(x, y, rot = 0, h = height) {
    translate([x, y, h + rim_t - v2_head_gap]) rotate([180, 0, rot]) key2_step(h - slot_z - 1);
}

module plug2_placed(n, i, txt = "", h = height) {
    s = slots(n)[i];
    translate([s[0], s[1], 0]) rotate(s[2])
        multmatrix([[0, 0, -1, plug_d], [0, -1, 0, 0], [-1, 0, 0, h + v2_drop]])
            plug2(txt, inlay = true, len = h - slot_z - 1);
}

module filled(n, use_wick, col, ch = true, h = height) {
    color(col) box(n, ch, h);
    color("#e8e2d0") translate([0, 0, floor_t]) insert_use(n, use_wick, ch);
}

// A chute box with the float gauge fitted and the chute corner sliced off, water at float_level
module demo_float() {
    big = 1000;
    difference() {
        union() {
            filled(units, wick, "#6f9e6a", true);
            color("#4a90c2") translate([0, 0, floor_t]) linear_extrude(float_level) difference() {
                offset(delta = -0.05) cavity2d(units);
                at_slots(units) rib2d();
                chute_ring2d();
                offset(delta = 0.05) float2d();
            }
        }
        translate([wall, wall, -1]) rotate(45) translate([-big, -big / 2, 0])
            cube([big + stem_r - 3, big, big]);
    }
    color("#e8743b") float_placed(max(0, float_level - float_draft));
}

module demo_boxes() {
    filled(2, true, "#6f9e6a");
    translate([2 * pitch, 0, 0]) filled(1, true, "#d9c9a3");
    translate([0, pitch, 0]) filled(1, false, "#9c8fb5", false);
}

// Version 2 trim on the same three boxes
module demo2() {
    demo_boxes();
    color("#2f3437") {
        rim2_use(2, true);
        translate([2 * pitch, 0, 0]) rim2_use(1, true);
        translate([0, pitch, 0]) rim2_use(1, false);
    }
    color("#b9bcc0") {
        key2_placed(2 * pitch - gap / 2, W / 2);
        key2_placed(pitch / 2 - gap / 2, pitch - gap / 2, 90);
    }
    plug2_placed(2, 0, "CORIANDER");
    for (i = [1, 3, 4]) plug2_placed(2, i);
    translate([2 * pitch, 0, 0]) {
        plug2_placed(1, 0, "BASIL");
        for (i = [1, 3]) plug2_placed(1, i);
    }
    translate([0, pitch, 0]) {
        plug2_placed(1, 3, "THYME");
        for (i = [1, 2]) plug2_placed(1, i);
    }
}

module demo() {
    demo_boxes();
    color("#333") {
        key_placed(2 * pitch - gap / 2, W / 2);
        key_placed(pitch / 2 - gap / 2, pitch - gap / 2, 90);
    }
    // covers on every slot that has no neighbour
    plug_placed(2, 0, "CORIANDER");
    for (i = [1, 3, 4]) plug_placed(2, i);
    translate([2 * pitch, 0, 0]) {
        plug_placed(1, 0, "BASIL");
        for (i = [1, 3]) plug_placed(1, i);
    }
    translate([0, pitch, 0]) {
        plug_placed(1, 3, "THYME");
        for (i = [1, 2]) plug_placed(1, i);
    }
}

module demo_rim() {
    demo();
    color("#2f3437") {
        rim_use(2, true);
        translate([2 * pitch, 0, 0]) rim_use(1, true);
        translate([0, pitch, 0]) rim_use(1, false);
    }
}

// A tall coriander box keyed to a standard double and single with step keys
module demo_tall() {
    filled(1, true, "#d9c9a3", true, tall_height);
    translate([pitch, 0, 0]) filled(2, true, "#6f9e6a");
    translate([0, pitch, 0]) filled(1, false, "#9c8fb5", false);
    color("#333") {
        key_step_placed(pitch - gap / 2, W / 2, 180, tall_height);
        key_step_placed(pitch / 2 - gap / 2, pitch - gap / 2, -90, tall_height);
    }
    plug_placed(1, 0, "CORIANDER", tall_height);
    plug_placed(1, 2, "", tall_height);
    translate([pitch, 0, 0]) {
        plug_placed(2, 0, "BASIL");
        for (i = [1, 2, 3, 5]) plug_placed(2, i);
    }
    translate([0, pitch, 0]) {
        plug_placed(1, 3, "THYME");
        for (i = [1, 2]) plug_placed(1, i);
    }
}

module section() {
    difference() {
        filled(units, wick, "#6f9e6a", chute);
        translate([-1, -1, -1]) cube([len_x(units) + 2, W * 0.42 + 1, height + 2]);
    }
}

if (part == "demo") demo();
else if (part == "demo_rim") demo_rim();
else if (part == "rim") rim_print(units, chute);
else if (part == "demo2") demo2();
else if (part == "demo_tall") demo_tall();
else if (part == "rim2") rim2_print(units, chute);
else if (part == "key2") key2();
else if (part == "key2_step") key2_step();
else if (part == "plug2") plug2(label);
else if (part == "plugs2") plugs2();
else if (part == "section") section();
else if (part == "box") box(units, chute);
else if (part == "insert") insert_print(units, wick, chute);
else if (part == "key") key();
else if (part == "key_step") key_step();
else if (part == "plug") plug(label);
else if (part == "plugs") plugs();
else if (part == "fit_test") fit_test();
else if (part == "float") float_print();
else if (part == "float_stem") stem_print();
else if (part == "demo_float") demo_float();
