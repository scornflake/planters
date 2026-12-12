// Concept sheet for the organic pods: twelve candidate forms, shells only.
//
// These are sketches to choose from, not finished parts. There is no false floor,
// fill tube or joining feature yet, and nothing here has been checked for printing.
// Every form has a level rim at the same height, so soil can go right to the top.
//
// Each form is a radius for every direction and height, r = f(angle, z), around an
// axis that may wander sideways as it rises.

/* [What to render] */
// 0 = the whole sheet, 1 to 12 = one form on its own
show = 0;
// Lay the labels flat for a view from above
flat_labels = false;

/* [Hidden] */
H = 150;
wall = 2.4;
floor_t = 2;
NA = 240;
DZ = 1.5;
names = ["HORN", "WRING", "TOWEL", "SHELL", "TUSK", "MELT",
         "DRAPE", "PEBBLES", "GOURD", "BONE", "FLAME", "COIL"];

function wrapa(a) = ((a % 360) + 540) % 360 - 180;
function sstep(x) = x <= 0 ? 0 : x >= 1 ? 1 : x * x * (3 - 2 * x);
function bump(a, a0, w) = exp(-pow(wrapa(a - a0) / w, 2));
function gauss(z, z0, w) = exp(-pow((z - z0) / w, 2));
function frac(x) = x - floor(x);
function smax(a, b, k = 0.6) = max(a, b) + ln(1 + exp(-k * abs(a - b))) / k;

// wax runs for the melt: [angle, height of the tip, thickness, width in degrees]
drips = [[225, 26, 5, 7], [252, 72, 3, 5], [200, 96, 2.6, 4.5], [148, 58, 3.2, 5],
         [22, 78, 2.6, 4.5], [108, 46, 3.4, 5.5], [315, 100, 2.4, 4.5], [68, 112, 2.2, 4]];
function drip1(d, a, z) = let (s = z - d[1], A = d[2])
    s <= 0 ? 0 :
    let (body = A * (0.45 + 0.55 * exp(-pow((s - 1.3 * A) / (1.5 * A), 2))),
         amp = min(0.9 * s, body), w = d[3] * (0.8 + 0.5 * amp / A))
    amp * exp(-pow(wrapa(a - d[0]) / w, 2));

// Radius of form v at direction a (degrees) and height z
function R(v, a, z) = let (t = z / H)
    // 1 horn: the coriander pod with its crest cut level
    v == 1 ? 38 + 13 * pow(t, 0.9) + 2.2 * cos(5 * (a - 0.9 * z))
    // 2 wring: three deep lobes twisted half a turn through a waist
    : v == 2 ? 44 - 9 * sin(180 * t) + 8 * t + 5 * cos(3 * (a - 1.2 * z))
    // 3 towel: calm at both ends, wrung tight in the middle
    : v == 3 ? 47 - 10 * pow(sin(180 * t), 2) + 4 * t
               + 3 * (0.35 + 0.65 * sin(180 * t)) * cos(6 * (a - 180 * sstep((z - 25) / 100)))
    // 4 shell: one ledge winding up nearly three turns, like a turban shell
    : v == 4 ? let (u = frac((a + 6.6 * z) / 360)) 36 + 6 * t + 11 * (u - sstep((u - 0.93) / 0.07))
    // 5 tusk: a fluted horn that leans over as it rises
    : v == 5 ? 34 + 14 * pow(t, 0.8) + 2 * cos(6 * (a - 0.6 * z))
    // 6 melt: the slumped sack with wax runs and a puddle, rim cut level
    : v == 6 ? smax(46 + 6 * gauss(z, 38, 45) + 3 * sstep((z - 112) / 38)
                    + 2.5 * cos(2 * (a - 20 - 0.15 * z)) + 1.8 * cos(3 * (a + 10))
                    + max([for (d = drips) drip1(d, a, z)]),
                    52 + 6 * cos(3 * (a - 75)) + 4 * cos(5 * a + 30) + 5 * cos(2 * (a - 45))
                    - 3 * max(0, z - 1.4), 0.5)
    // 7 drape: hanging cloth, pleats deep at the hem and fading towards the rim
    : v == 7 ? 45 + 5 * t + 6 * exp(-z / 14)
               + 4.5 * (1 - 0.75 * t) * cos(9 * a + 25 * sin(2 * a) + 10 * sin(180 * t))
    // 8 pebbles: three soft stones stacked a little off-centre
    : v == 8 ? 39 + 10 * pow(0.5 - 0.5 * cos(360 * z / 60), 0.8) + 2 * cos(2 * (a - 1.2 * z))
    // 9 gourd: a lopsided belly, a pinched neck, a dimple in one side
    : v == 9 ? 36 + 15 * gauss(z, 42, 42) + 11 * sstep((z - 105) / 45)
               + 5 * cos(a - 40) * gauss(z, 45, 35) - 6 * bump(a, 220, 20) * gauss(z, 62, 20)
    // 10 bone: three-lobed at both ends, round at the waist, the ends turned against each other
    : v == 10 ? 42 - 10 * sin(180 * t) + 6 * t
                + 6 * pow(abs(cos(180 * t)), 0.7) * cos(3 * (a - 60 * sstep(t)))
    // 11 flame: sharp ridges that sway one way and then back
    : v == 11 ? 37 + 12 * pow(t, 1.2)
                + 5 * (0.5 + 0.5 * t) * (1 - abs(sin(3.5 * (a - 35 * sin(360 * t)))))
    // 12 coil: one rope of clay wound up from the base
    : 38 + 12 * pow(t, 0.9) + 2.2 * (0.8 + 0.2 * cos(3 * a)) * cos(360 * z / 16 + a);

// Sideways drift of the axis
function C(v, z) = let (t = z / H)
    v == 5 ? [26 * (1 - cos(90 * t)) - 13, 0]
    : v == 6 ? [-4 * pow(t, 1.6), -4 * pow(t, 1.6)]
    : v == 8 ? [5 * cos(2.4 * z), 5 * sin(2.4 * z)]
    : v == 9 ? [6 * sin(180 * t), 0]
    : [0, 0];

function ring_c(r) = let (n = len(r))
    [for (k = [0 : 2]) (r[0][k] + r[floor(n / 4)][k] + r[floor(n / 2)][k] + r[floor(3 * n / 4)][k]) / 4];

module skin(rings) {
    m = len(rings);
    n = len(rings[0]);
    pts = concat([for (r = rings) each r], [ring_c(rings[0]), ring_c(rings[m - 1])]);
    cb = m * n;
    ct = cb + 1;
    faces = concat(
        [for (j = [0 : m - 2], i = [0 : n - 1])
            let (a = j * n + i, b = j * n + (i + 1) % n, c = a + n, d = b + n)
            each [[a, d, b], [a, c, d]]],
        [for (i = [0 : n - 1]) [cb, i, (i + 1) % n]],
        [for (i = [0 : n - 1]) [ct, (m - 1) * n + (i + 1) % n, (m - 1) * n + i]]
    );
    polyhedron(pts, faces, convexity = 10);
}

// zs is the height used for the shape, z the height the ring is drawn at
function ring(v, zs, z, inset) = [for (i = [0 : NA - 1])
    let (a = i * 360 / NA, r = R(v, a, zs) - inset, c = C(v, zs))
    [c[0] + r * cos(a), c[1] + r * sin(a), z]];

module form(v) {
    difference() {
        skin([for (z = [0 : DZ : H]) ring(v, z, z, 0)]);
        skin(concat([for (z = [floor_t : DZ : H]) ring(v, z, z, wall)], [ring(v, H, H + 1, wall)]));
    }
}

module label(v) {
    txt = str(v, "  ", names[v - 1]);
    color("#333") if (flat_labels) translate([0, -92, 0]) linear_extrude(1)
        text(txt, size = 15, halign = "center", font = "DIN Alternate:style=Bold");
    else translate([0, -100, 0]) rotate([65, 0, 0]) linear_extrude(1)
        text(txt, size = 15, halign = "center", font = "DIN Alternate:style=Bold");
}

module sheet() {
    for (v = [1 : 12]) {
        col = (v - 1) % 4;
        row = floor((v - 1) / 4);
        translate([col * 200, -row * (flat_labels ? 210 : 760), 0]) {
            color("#c98a5e") form(v);
            label(v);
        }
    }
}

if (show == 0) sheet();
else color("#c98a5e") form(show);
