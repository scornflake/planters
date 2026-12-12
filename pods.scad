// Organic pods, round two: free-standing planters on linking coasters.
//
// Six shapes, each in a single and a double width. Every pod is a pure shape with a
// level rim and nothing on it that joins it to its neighbour. Instead each pod has a
// ring groove under its base that drops over a raised ring on a coaster, and the
// coasters join to each other with flat bow-tie keys hidden underneath. Coasters come
// as a single and a double, square (on the same 120 mm grid as the square boxes) or
// hexagonal (a honeycomb with the same 120 mm between neighbours).
//
// Inside, every pod takes a false floor that lowers in from the top, a soil wick and
// one common fill tube that pushes into a sleeve on the false floor.
//
// Each shape is a radius for every direction and height, r = f(angle, z). A single
// pod wraps that radius around a point, a double pod wraps it around a short line,
// and either may wander sideways as it rises.

/* [What to render] */
part = "base3"; // [base3, tiles3, tiles3_under, demo, lineup, lineup_wide, section, exploded, pod, insert, drain, tube, coaster, key, soil, water]
// 0 horn, 1 wring, 2 shell, 3 melt, 4 pebbles, 5 gourd. Add 6 for the double width.
pod_id = 0; // [0:11]
// Coaster outline. Square coasters sit on a square grid, hexagons on a honeycomb.
tile = "square"; // [square, hex]
// Hexagonal three-pot base: singles wrapped round one end of the double, or one on each front corner
hex3 = "wrap"; // [wrap, v]
// Coaster size in grid cells: 1 or 2
cells = 1; // [1, 2]
// Herb name engraved on the coaster ("" for none)
label = "";
// Coarser mesh for quick looks
draft = false;

/* [Pod] */
// Nominal width of a single pod. The shapes come out within 4% of it either way, a
// double is two of them end to end, and the coaster grid follows it.
pod_d = 104;
// Clear space between a pod and the edge of its cell. The grid pitch is
// pod_d + 2 * cell_gap: 120 mm at the defaults, the same grid as the boxes.
cell_gap = 8;
// Length of a double pod and its coaster in cells. At 2 the two lobes sit on two
// grid cells. Less gives a shorter double: its lobes, grooves and coaster rings move
// in together, while the key pockets stay on the grid.
double_w = 2;
H = 150;
wall = 2.4;
// Thick enough to take the coaster groove underneath
floor_p = 3.6;
// Depth of water under the false floor
res = 16;
plate_t = 2;
fit = 0.4;
// How far inside its cell centre each lobe of a double pod sits
wide_in = [0, 1, 0, 3, 0, 3];
// How many times each surface pattern repeats around a double pod
wide_k = [2, 2, 1, 1, 1, 1];

/* [Coaster] */
gap = 0.3;
cst_t = 3.6;
lip_h = 2;
lip_w = 1.6;
tile_round = 24;
// Corner radius of the hexagonal coasters
hex_round = 10;
// Locating ring: width and height (its radius is a quarter of the pod width)
ring_w = 3;
ring_h = 2;
ring_clear = 0.35;

/* [Coaster key] */
key_neck = 8;
key_depth = 5;
key_angle = 30;
key_t = 2;
key_clear = 0.2;
pocket_h = 2.3;

/* [Fill tube] */
tube_od = 14;
tube_wall = 1.2;
funnel_od = 24;
funnel_h = 5;
// How far the top of the tube stays below the rim
tube_drop = 2;
sleeve_wall = 1.2;
sleeve_clear = 0.25;

/* [False floor] */
hole_d = 2.5;
hole_pitch = 8;
leg_d = 6;
cup_id_max = 34;
cup_wall = 1.6;
slit_w = 2;

/* [Labels] */
label_font = "DIN Alternate:style=Bold";
label_size = 5.5;
label_depth = 0.6;

/* [Hidden] */
eps = 0.01;
sc = pod_d / 104;               // the six shapes are drawn for a 104 mm pod
pitch = pod_d + 2 * cell_gap;   // centre to centre between neighbouring pods
lobe_x = (double_w - 1) * pitch / 2;  // half the distance between the lobes of a double
ring_r = pod_d / 4;             // mid radius of the locating ring under each pod
NA = draft ? 90 : 180;          // directions around a single pod
DZ = draft ? 3 : 1.5;
NZ = round(H / DZ);
names = ["horn", "wring", "shell", "melt", "pebbles", "gourd"];
// Turn of the surface pattern per mm of height. The mesh is sheared to follow it,
// so spiral edges stay clean.
shear = [0.9, 1.2, -6.6, 0, 0, 0];
// Direction of the fill tube in each single pod (a double has it at the left-hand end)
tube_a = [0, 60, 200, 225, 0, 180];
// Going up, the hollow never closes in faster than this (mm per mm), so the inside
// prints without supports
cav_slope = 0.7;
r0w = 45 * sc;                  // nominal radius used to lay patterns around a double pod
z_seat = floor_p + res;         // underside of the false floor
z_clamp = z_seat + plate_t;     // its top face
sleeve_ir = tube_od / 2 + sleeve_clear;
hole_nx = ceil((pitch / 2 + 0.6 * pod_d) / hole_pitch);   // drainage hole candidates each way
hole_ny = ceil(0.6 * pod_d / hole_pitch);
sleeve_or = sleeve_ir + sleeve_wall;
tube_len = H - tube_drop - floor_p;
across = pitch - gap;           // single coaster, flat to flat

function wrapa(a) = ((a % 360) + 540) % 360 - 180;
function sstep(x) = x <= 0 ? 0 : x >= 1 ? 1 : x * x * (3 - 2 * x);
function bump(a, a0, w) = exp(-pow(wrapa(a - a0) / w, 2));
function gauss(z, z0, w) = exp(-pow((z - z0) / w, 2));
function frac(x) = x - floor(x);
function smax(a, b, k = 0.6) = max(a, b) + ln(1 + exp(-k * abs(a - b))) / k;
function lerp(a, b, f) = a * (1 - f) + b * f;
function rot2(a, v) = [v[0] * cos(a) - v[1] * sin(a), v[0] * sin(a) + v[1] * cos(a)];

function form(p) = p % 6;
function wide(p) = p >= 6;
function dW(p) = wide(p) ? lobe_x - sc * wide_in[form(p)] : 0;
function kW(p) = wide(p) ? wide_k[form(p)] : 1;
function pod_name(p) = str(names[form(p)], wide(p) ? "_wide" : "");

// ---------- the six shapes ----------

// wax runs for the melt: [angle, height of the tip, thickness, width in degrees]
drips = [[225, 26, 5, 7], [252, 72, 3, 5], [200, 96, 2.6, 4.5], [148, 58, 3.2, 5],
         [22, 78, 2.6, 4.5], [108, 46, 3.4, 5.5], [315, 100, 2.4, 4.5], [68, 112, 2.2, 4]];
function drip1(d, a, z) = let (s = z - d[1], A = d[2])
    s <= 0 ? 0 :
    let (body = A * (0.45 + 0.55 * exp(-pow((s - 1.3 * A) / (1.5 * A), 2))),
         // each run thins out towards the rim, so the rim itself stays smooth
         amp = min(0.9 * s, body) * (1 - sstep((z - 112) / 30)), w = d[3] * (0.8 + 0.5 * amp / A))
    amp * exp(-pow(wrapa(a - d[0]) / w, 2));
function puddle(a) = 42.5 + 5 * cos(3 * (a - 75)) + 3 * cos(5 * a + 30) + 4 * cos(2 * (a - 45));

// Radius of shape f at pattern angle a (degrees) and height z, drawn for a 104 mm pod
function Rn(f, a, z) = let (t = z / H)
    // horn: spiral flutes, flaring gently to the rim
    f == 0 ? 38 + 13 * pow(t, 0.9) + 2.2 * cos(5 * (a - 0.9 * z))
    // wring: three deep lobes twisted half a turn through a waist
    : f == 1 ? 44 - 9 * sin(180 * t) + 8 * t + 5 * cos(3 * (a - 1.2 * z))
    // shell: one ledge winding up nearly three turns
    : f == 2 ? let (u = frac((a + 6.6 * z) / 360)) 36 + 6 * t + 11 * (u - sstep((u - 0.92) / 0.08))
    // melt: a slumped sack with wax runs and a puddle
    : f == 3 ? smax(44 + 6 * gauss(z, 38, 45) + 3 * sstep((z - 112) / 38)
                    + 2.5 * cos(2 * (a - 20 - 0.15 * z)) + 1.8 * cos(3 * (a + 10))
                    + max([for (d = drips) drip1(d, a, z)]),
                    puddle(a) - 3 * max(0, z - 1.4), 0.5)
    // pebbles: three soft stones stacked a little off-centre
    : f == 4 ? 39 + 10 * pow(0.5 - 0.5 * cos(6 * z), 0.8) + 2 * cos(2 * (a - 1.2 * z))
    // gourd: a lopsided belly, a pinched neck, a dimple in one side
    : 34.8 + 15 * gauss(z, 42, 42) + 11 * sstep((z - 105) / 45)
      + 5 * cos(a - 40) * gauss(z, 45, 35) - 6 * bump(a, 220, 20) * gauss(z, 62, 20);
// The same at the chosen pod width
function R(f, a, z) = sc * Rn(f, a, z);

// Sideways drift of the whole cross-section, for a 104 mm pod. Always zero at the base.
function Cn(f, z) = let (t = z / H)
    f == 3 ? [-4 * pow(t, 1.6), -4 * pow(t, 1.6)]
    : f == 4 ? 5 * sstep(z / 40) * [cos(2.4 * z), sin(2.4 * z)]
    : f == 5 ? [6 * sin(180 * t), 0]
    : [0, 0];
function C(f, z) = sc * Cn(f, z);

// ---------- wrapping a shape around a point (single) or a line (double) ----------

function Lp(p) = 2 * PI * r0w + 4 * dW(p);
// The loop a pod is wrapped around, at loop angle t (0 at +x, anticlockwise):
// [point on the centre line, outward direction]. A single pod has no line, only a centre.
function loop(p, t) = let (d = dW(p), L = Lp(p), cap = PI * r0w,
                           s = ((t / 360 * L + cap / 2) % L + L) % L)
    s < cap ? let (phi = -90 + s / r0w * 180 / PI) [[d, 0], [cos(phi), sin(phi)]]
    : s < cap + 2 * d ? [[d - (s - cap), 0], [0, 1]]
    : s < 2 * cap + 2 * d ? let (phi = 90 + (s - cap - 2 * d) / r0w * 180 / PI) [[-d, 0], [cos(phi), sin(phi)]]
    : [[-d + (s - 2 * cap - 2 * d), 0], [0, -1]];
// Outside surface point at loop angle t and height z
function surf(p, t, z, inset = 0) = let (bn = loop(p, t), f = form(p))
    C(f, z) + bn[0] + (R(f, kW(p) * t, z) - inset) * bn[1];
// Direction from the pod centre in which loop angle t lies
function theta(p, t) = wide(p) ? let (bn = loop(p, t), q = bn[0] + r0w * bn[1]) atan2(q[1], q[0]) : t;

// Where a ray from the centre in direction a meets the loop grown by r: [distance, loop angle]
function hit(p, a, r) = let (d = dW(p), L = Lp(p), cap = PI * r0w, ca = cos(a), sa = sin(a),
                             xs = abs(sa) < 1e-6 ? 1e9 : r * ca / abs(sa))
    abs(xs) <= d
    ? [r / abs(sa), ((sa > 0 ? cap + d - xs : 2 * cap + 3 * d + xs) - cap / 2) / L * 360]
    : let (sg = ca > 0 ? 1 : -1, rho = d * abs(ca) + sqrt(max(0, r * r - d * d * sa * sa)),
           phi = atan2(rho * sa, rho * ca - sg * d),
           s = sg > 0 ? (phi + 90) * PI / 180 * r0w
                      : cap + 2 * d + (((phi + 360) % 360) - 90) * PI / 180 * r0w)
      [rho, (s - cap / 2) / L * 360];
function around(p, a, z, r, n) = let (h = hit(p, a, r))
    n == 0 ? h[0] : around(p, a, z, R(form(p), kW(p) * h[1], z), n - 1);
// Distance from the (undrifted) centre to the surface in direction a
function Rany(p, a, z) = wide(p) ? around(p, a, z, r0w, 8) : R(form(p), a, z);
// The same, measured from the pod centre with the drift included
function polar(p, a, z) = let (c = C(form(p), z))
    (c[0] == 0 && c[1] == 0) ? Rany(p, a, z)
    : polar_it(p, a, z, c, Rany(p, a, z) + c * [cos(a), sin(a)], 3);
function polar_it(p, a, z, c, rho, n) = n == 0 ? rho
    : let (u = [cos(a), sin(a)], q = rho * u - c, r = Rany(p, atan2(q[1], q[0]), z), cu = c * u)
      polar_it(p, a, z, c, cu + sqrt(max(0, r * r - c * c + cu * cu)), n - 1);

// Height step for each pod: finer where a ledge winds round at a shallow angle
function dzp(p) = abs(shear[form(p)]) > 3 ? DZ / 3 : DZ;
function nzp(p) = round(H / dzp(p));
// g[j][i]: outside radius at height j * dzp, direction i * 360 / na
function na(p) = wide(p) ? 2 * NA : NA;
function grid(p) = let (n = na(p), dz = dzp(p))
    [for (j = [0 : nzp(p)]) [for (i = [0 : n - 1]) polar(p, i * 360 / n, j * dz)]];
function gi(g, i, z) = let (nz = len(g) - 1, dz = H / nz, j = min(floor(z / dz), nz - 1), f = z / dz - j)
    g[j][i] * (1 - f) + g[j + 1][i] * f;

// ---------- the hollow ----------

// Heights of the rings that define the hollow: the floor, the false-floor seat, the rim
function zlist(p) = let (dz = dzp(p), nz = nzp(p)) concat(
    [floor_p],
    [for (j = [0 : nz]) let (z = j * dz) if (z > floor_p + 0.2 && z < z_seat - 0.2) z],
    [z_seat, z_clamp],
    [for (j = [0 : nz]) let (z = j * dz) if (z > z_clamp + 0.2 && z < H - 0.2) z],
    [H]);

function col_rin(g, i, zs) = [for (z = zs) gi(g, i, z) - wall];
// Narrowest the hollow gets in this direction from the false floor up
function col_min(c, zs) = min([for (k = [0 : len(zs) - 1]) if (zs[k] >= z_seat - eps) c[k]]);
// The hollow is drawn in to that outline where the false floor sits, so the floor
// lowers past every waist and still closes against the wall
function col_target(c, zs, m) =
    [for (k = [0 : len(zs) - 1]) (zs[k] >= z_seat - eps && zs[k] <= z_clamp + eps) ? m : c[k]];
function chain(t, zs, k = 0) = k == len(zs) - 1 ? [t[k]]
    : let (rest = chain(t, zs, k + 1))
      concat([min(t[k], rest[0] + cav_slope * (zs[k + 1] - zs[k]))], rest);

function cav_cols(g, zs) = [for (i = [0 : len(g[0]) - 1])
    let (c = col_rin(g, i, zs)) chain(col_target(c, zs, col_min(c, zs)), zs)];
function m_list(g, zs) = [for (i = [0 : len(g[0]) - 1]) col_min(col_rin(g, i, zs), zs)];
// Radius of the largest loop (circle for a single, stadium for a double) that clears
// the hollow at every height
function seg_dist(q, d) = abs(q[0]) <= d ? abs(q[1]) : norm([abs(q[0]) - d, q[1]]);
function q_min(p, g, zs) = let (n = len(g[0])) min([for (i = [0 : n - 1], r = col_rin(g, i, zs))
    seg_dist(r * [cos(i * 360 / n), sin(i * 360 / n)], dW(p))]);

// ---------- mesh ----------

// Points around each ring, and turn of the mesh per mm of height, in loop angle
function mesh_n(p) = (abs(shear[form(p)]) > 3 ? NA / 2 : NA) * (wide(p) ? 2 : 1);
function sht(p) = shear[form(p)] / kW(p);
// Extra rings per step of height, so a strongly twisted mesh stays smooth
function subdiv(p) = max(1, ceil(abs(sht(p)) * dzp(p) * mesh_n(p) / 360 - 0.2));

function ring_c(r) = let (n = len(r))
    [for (k = [0 : 2]) (r[0][k] + r[floor(n / 4)][k] + r[floor(n / 2)][k] + r[floor(3 * n / 4)][k]) / 4];

// flip chooses the other diagonal of each quad, to suit a mesh sheared the other way
module skin(rings, flip = false) {
    m = len(rings);
    n = len(rings[0]);
    pts = concat([for (r = rings) each r], [ring_c(rings[0]), ring_c(rings[m - 1])]);
    cb = m * n;
    ct = cb + 1;
    faces = concat(
        [for (j = [0 : m - 2], i = [0 : n - 1])
            let (a = j * n + i, b = j * n + (i + 1) % n, c = a + n, d = b + n)
            each (flip ? [[a, c, b], [b, c, d]] : [[a, d, b], [a, c, d]])],
        [for (i = [0 : n - 1]) [cb, i, (i + 1) % n]],
        [for (i = [0 : n - 1]) [ct, (m - 1) * n + (i + 1) % n, (m - 1) * n + i]]
    );
    polyhedron(pts, faces, convexity = 10);
}

function out_ring(p, z, zs, inset) = let (n = mesh_n(p), sh = sht(p))
    [for (i = [0 : n - 1]) let (q = surf(p, i * 360 / n + sh * zs, zs, inset)) [q[0], q[1], z]];

module outer(p) {
    ns = subdiv(p);
    // a small chamfer where the pod meets the bed
    skin(concat([out_ring(p, 0, 0, 0.5), out_ring(p, 0.5, 0, 0)],
                [for (j = [1 : nzp(p) * ns]) let (z = j * dzp(p) / ns) out_ring(p, z, z, 0)]), sht(p) > 0);
}

// The hollow is meshed with the same shear as the outside above the false floor,
// and straight below it.
module cavity(p, g) {
    zs = zlist(p);
    cols = cav_cols(g, zs);
    nc = len(g[0]);
    nz = len(zs);
    n = mesh_n(p);
    sh = sht(p);
    lv = concat(
        [for (k = [0 : nz - 2]) let (ns = zs[k] >= z_clamp - eps ? subdiv(p) : 1)
            for (s = [0 : ns - 1]) [k, s / ns]],
        [[nz - 2, 1]]);
    rings = [for (l = lv)
        let (k = l[0], f = l[1], z = lerp(zs[k], zs[k + 1], f), dt = sh * max(0, z - z_clamp))
        [for (i = [0 : n - 1])
            let (a = theta(p, i * 360 / n + dt), x = (((a % 360) + 360) % 360) * nc / 360,
                 i0 = floor(x) % nc, i1 = (i0 + 1) % nc, fa = x - floor(x),
                 r = lerp(lerp(cols[i0][k], cols[i1][k], fa), lerp(cols[i0][k + 1], cols[i1][k + 1], fa), f))
            [r * cos(a), r * sin(a), z]]];
    top = [for (q = rings[len(rings) - 1]) [q[0], q[1], H + 1]];
    skin(concat(rings, [top]), sh > 0);
}

// Groove under the pod that drops over the ring on the coaster
module groove() {
    w = ring_w / 2 + ring_clear;
    d = ring_h + 0.4;
    rotate_extrude($fn = 120) polygon([
        [ring_r - w - 0.4, -1], [ring_r - w - 0.4, 0], [ring_r - w, 0.4], [ring_r - w, d - 0.5],
        [ring_r - w + 0.5, d], [ring_r + w - 0.5, d], [ring_r + w, d - 0.5], [ring_r + w, 0.4],
        [ring_r + w + 0.4, 0], [ring_r + w + 0.4, -1]]);
}

function cell_x(p) = tile_cells(wide(p) ? 2 : 1);

// A pod, centred on the origin, as it prints
module pod(p, g) {
    difference() {
        outer(p);
        cavity(p, g);
        for (x = cell_x(p)) translate([x, 0, 0]) groove();
    }
}

// ---------- false floor ----------

function tube_d(q) = q - fit - sleeve_or - 1;
function cup_od(q) = min(cup_id_max + 2 * cup_wall, 2 * q - 2 * sleeve_or - 8);
function leg_r(q) = q - fit - 5;
// Centre of the fill tube
function tube_pos(p, q) = wide(p) ? [-dW(p) - tube_d(q), 0]
    : rot2(tube_a[p], [tube_d(q), 0]);
// Centres of the wick feet: one in a single pod, two in a double
function cups(p, q) = wide(p)
    ? let (lo = -dW(p) - tube_d(q) + sleeve_or + 2, hi = dW(p) + q - 3.5)
      [[lerp(lo, hi, 0.27), 0], [lerp(lo, hi, 0.73), 0]]
    : [rot2(tube_a[p], [(tube_d(q) - sleeve_or - 2 - (q - 3.5)) / 2, 0])];
function legs(p, q, wick) = let (r = leg_r(q), d = dW(p))
    wide(p)
    ? (wick ? let (c = cups(p, q), xm = (c[0][0] + c[1][0]) / 2)
              [[xm, r], [xm, -r], [xm, 0], [d + r * cos(55), r * sin(55)], [d + r * cos(55), -r * sin(55)],
               [-d + 5, r], [-d + 5, -r]]
            : [[0, 0], [d, 0], [-d, 0], [0, r], [0, -r], [d + r * cos(55), r * sin(55)],
               [d + r * cos(55), -r * sin(55)], [-d - r * cos(55), r * sin(55)], [-d - r * cos(55), -r * sin(55)]])
    : (wick ? [for (da = [95, -95]) rot2(tube_a[p], r * [cos(da), sin(da)])]
            : concat([[0, 0]], [for (da = [45, 135, 225, 315]) r * [cos(da), sin(da)]]));

function hole_ok(p, m, q, wick, v) =
    let (n = len(m), a = atan2(v[1], v[0]), i = floor(((a + 360) % 360) / 360 * n) % n)
    norm(v) < min(m[i], m[(i + 1) % n]) - fit - hole_d / 2 - 2.5
    && (!wick || (norm(v - tube_pos(p, q)) > sleeve_or + hole_d / 2 + 1
                  && min([for (c = cups(p, q)) norm(v - c)]) > cup_od(q) / 2 + hole_d / 2 + 1))
    && min([for (l = legs(p, q, wick)) norm(v - l)]) > leg_d / 2 + hole_d / 2 + 1;

module wedge(half, r, h) {
    linear_extrude(h) polygon(concat([[0, 0]], [for (a = [-half : half / 4 : half]) r * [cos(a), sin(a)]]));
}

// As it sits in the pod: feet at z = 0 on the pod floor, deck on top.
// wick = false gives a plain drainage floor with no wick foot and no tube (thyme).
module insert_use(p, g, wick = true) {
    zs = zlist(p);
    m = m_list(g, zs);
    n = len(m);
    q = q_min(p, g, zs);
    cod = cup_od(q);
    cid = cod - 2 * cup_wall;
    tp = tube_pos(p, q);
    translate([0, 0, res]) linear_extrude(plate_t) difference() {
        polygon([for (i = [0 : n - 1]) (m[i] - fit) * [cos(i * 360 / n), sin(i * 360 / n)]]);
        if (wick) {
            translate(tp) circle(r = sleeve_ir, $fn = 48);
            for (c = cups(p, q)) translate(c) circle(d = cid, $fn = 72);
        }
        for (i = [-hole_nx : hole_nx], j = [-hole_ny : hole_ny]) let (v = [i * hole_pitch, j * hole_pitch])
            if (hole_ok(p, m, q, wick, v)) translate(v) circle(d = hole_d, $fn = 16);
    }
    for (l = legs(p, q, wick)) translate(l) cylinder(d = leg_d, h = res + eps, $fn = 32);
    if (wick) {
        // wick foot: fills with soil and dips into the water
        for (c = cups(p, q)) translate(c) difference() {
            cylinder(d = cod, h = res + eps, $fn = 72);
            translate([0, 0, -1]) cylinder(d = cid, h = res + 2, $fn = 72);
            for (a = [0 : 45 : 315]) rotate(a)
                translate([cid / 2 - 1, -slit_w / 2, -1]) cube([cup_wall + 2, slit_w, res - 2]);
        }
        // sleeve for the fill tube, standing on three posts so the water gets out
        translate(tp) difference() {
            cylinder(r = sleeve_or, h = res + eps, $fn = 48);
            translate([0, 0, -1]) cylinder(r = sleeve_ir, h = res + 2, $fn = 48);
            for (k = [0 : 2]) rotate(60 + 120 * k) translate([0, 0, -1]) wedge(40, 20, 8);
        }
    }
}

module insert_print(p, g, wick = true) {
    translate([0, 0, res + plate_t]) rotate([180, 0, 0]) insert_use(p, g, wick);
}

// ---------- fill tube (one size for every pod) ----------

// As it stands in the pod: z = 0 on the pod floor
module tube_use() {
    ro = tube_od / 2;
    ri = ro - tube_wall;
    fo = funnel_od / 2;
    zf = tube_len - funnel_h;
    difference() {
        union() {
            cylinder(r = ro, h = zf + eps, $fn = 48);
            translate([0, 0, zf]) cylinder(r1 = ro, r2 = fo, h = funnel_h, $fn = 48);
        }
        translate([0, 0, -1]) cylinder(r = ri, h = zf + 1 + eps, $fn = 48);
        translate([0, 0, zf]) cylinder(r1 = ri, r2 = fo - 1.6, h = funnel_h + eps, $fn = 48);
        for (k = [0 : 2]) rotate(120 * k) translate([0, 0, -1]) wedge(30, 20, 7);
    }
}

// Prints with the funnel mouth on the bed
module tube_print() {
    translate([0, 0, tube_len]) rotate([180, 0, 0]) tube_use();
}

function tube_xy(p, g) = tube_pos(p, q_min(p, g, zlist(p)));

// ---------- coasters and key ----------

hex = tile == "hex";
// Distance between rows of a honeycomb
row_y = hex ? pitch * sin(60) : pitch;
// Directions of the neighbours of one cell
edge_a = hex ? [0, 60, 120, 180, 240, 300] : [0, 90, 180, 270];

// n cells long (1 or 2). A hexagonal double is the two hexagons with the notches
// between them filled in, because a double pod is wider than the waist would be.
module tile2d(n = 1) {
    if (hex)
        offset(r = hex_round) offset(delta = -hex_round - gap / 2) hull()
            for (x = tile_cells(n)) translate([x, 0]) rotate(30) circle(r = pitch / 2 / cos(30), $fn = 6);
    else
        offset(r = tile_round) offset(delta = -tile_round)
            square([(n == 1 ? 1 : double_w) * pitch - gap, across], center = true);
}

// Centres of a coaster's n cells on the grid, where its key pockets go
function grid_cells(n) = [for (i = [0 : n - 1]) (i - (n - 1) / 2) * pitch];
// Centres of its locating rings, under the lobes of the pod
function tile_cells(n) = n == 1 ? [0] : [-lobe_x, lobe_x];

// Half of the bow-tie: neck on the edge of the coaster (x = 0), widening inwards (-x)
module pocket2d() {
    w = key_neck / 2 + key_depth * tan(key_angle);
    polygon([[0.01, -key_neck / 2], [0.01, key_neck / 2], [-key_depth, w], [-key_depth, -w]]);
}

module key2d() {
    offset(delta = -key_clear) {
        translate([-gap / 2, 0]) pocket2d();
        translate([gap / 2, 0]) mirror([1, 0]) pocket2d();
        square([gap + 0.04, key_neck], center = true);
    }
}

// Lies flat on the bench under two coasters
module key() {
    linear_extrude(key_t) key2d();
}

module coaster(n = 1, txt = "") {
    w = ring_w / 2;
    difference() {
        union() {
            linear_extrude(cst_t) tile2d(n);
            // low lip: keeps a spill on the coaster
            translate([0, 0, cst_t - eps]) linear_extrude(lip_h + eps) difference() {
                tile2d(n);
                offset(delta = -lip_w) tile2d(n);
            }
            // a locating ring in every cell
            for (x = tile_cells(n)) translate([x, 0, cst_t - eps]) rotate_extrude($fn = 120) polygon([
                [ring_r - w, 0], [ring_r - w, ring_h - 0.6], [ring_r - w + 0.6, ring_h],
                [ring_r + w - 0.6, ring_h], [ring_r + w, ring_h - 0.6], [ring_r + w, 0]]);
        }
        // key pockets underneath, one for every neighbour
        // (on a double, only the edges that face away from its other cell)
        for (x = grid_cells(n), a = edge_a)
            if (n == 1 || abs(cos(a)) < 0.01 || (cos(a) > 0) == (x > 0))
                translate([x, 0, -eps]) rotate(a) translate([across / 2, 0, 0])
                    linear_extrude(pocket_h + eps) pocket2d();
        // herb name along the front edge (a single hexagon has a corner at the front,
        // so its name runs along the front right edge)
        if (txt != "") rotate(hex && n == 1 ? 30 : 0)
            translate([0, -(hex ? pitch * (n == 1 ? 1 : 2 / sqrt(3)) - gap : across) / 2 + lip_w + 1.6,
                       cst_t - label_depth])
                linear_extrude(label_depth + eps)
                    text(txt, size = label_size, font = label_font, halign = "center", valign = "bottom");
    }
}

// ---------- previews ----------

cols = ["#c98a5e", "#b9704f", "#d2a679", "#a9825f", "#c79a6b", "#b5805a"];

// Everything for one pod, standing on its coaster
module pod_set(p, txt = "", with_coaster = true) {
    g = grid(p);
    if (with_coaster) color("#4a4f55") coaster(wide(p) ? 2 : 1, txt);
    translate([0, 0, with_coaster ? cst_t : 0]) {
        color(cols[form(p)]) pod(p, g);
        color("#e8e2d0") translate([0, 0, floor_p]) insert_use(p, g, true);
        color("#e8e2d0") translate(concat(tube_xy(p, g), [floor_p])) tube_use();
    }
}

// tiles: [[x, y, cells], ...]. A key goes wherever two different tiles share an edge.
module keys_between(tiles) {
    cs = [for (i = [0 : len(tiles) - 1], x = grid_cells(tiles[i][2])) [tiles[i][0] + x, tiles[i][1], i]];
    color("#d9a441") for (a = cs, b = cs)
        if (a[2] < b[2] && abs(norm([a[0] - b[0], a[1] - b[1]]) - pitch) < 1)
            translate([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0])
                rotate(atan2(b[1] - a[1], b[0] - a[0])) key();
}

// The three-pot base: a double pod behind, two singles in front. On the honeycomb
// the cell straight in front of the middle of a double is too close to it for a pod,
// so the singles go round one end of the double (hex3 = "wrap"), or one on each
// front corner with a space between them (hex3 = "v").
tiles3 = !hex ? [[0, pitch, 2], [-pitch / 2, 0, 1], [pitch / 2, 0, 1]]
    : hex3 == "v" ? [[0, row_y, 2], [-pitch, 0, 1], [pitch, 0, 1]]
    : [[0, row_y, 2], [pitch, 0, 1], [1.5 * pitch, row_y, 1]];
names3 = ["CORIANDER", "BASIL", "THYME"];
pods3 = [6, 3, 4];

module base3() {
    for (k = [0 : 2]) translate([tiles3[k][0], tiles3[k][1], 0]) pod_set(pods3[k], names3[k]);
    keys_between(tiles3);
}

// The coasters of the three-pot base on their own, to show how they join
// (tiles3_under: the same turned over, keys in their pockets)
module tiles3_under() {
    translate([0, row_y, 0]) rotate([180, 0, 0]) translate([0, -row_y, -cst_t]) tiles3();
}

module tiles3() {
    color("#8a9098") for (k = [0 : 2])
        translate([tiles3[k][0], tiles3[k][1], 0]) coaster(tiles3[k][2], names3[k]);
    keys_between(tiles3);
}

// All six singles on a block of coasters
module demo() {
    order = [0, 3, 4, 1, 2, 5];
    txt = ["CORIANDER", "BASIL", "THYME", "", "", ""];
    tiles = [for (k = [0 : 5]) let (row = floor(k / 3))
        [(k % 3) * pitch + (hex ? row * pitch / 2 : 0), row * row_y, 1]];
    for (k = [0 : 5]) translate([tiles[k][0], tiles[k][1], 0]) pod_set(order[k], txt[k]);
    keys_between(tiles);
}

// All six side by side, without coasters
module lineup(w = false) {
    for (f = [0 : 5]) translate(w ? [(f % 3) * (2 * pitch + 10), -floor(f / 3) * (4 * pitch + 40), 0]
                                  : [f * (pitch + 15), 0, 0])
        pod_set(f + (w ? 6 : 0), "", false);
}

// One pod on its coaster, cut in half through the fill tube
module section() {
    at = wide(pod_id) ? 180 : tube_a[pod_id];
    difference() {
        rotate(-at) pod_set(pod_id);
        translate([-2 * pitch, -2 * pitch, -1]) cube([4 * pitch, 2 * pitch, H + cst_t + 2]);
    }
}

module exploded() {
    g = grid(pod_id);
    n = wide(pod_id) ? 2 : 1;
    color("#4a4f55") coaster(n, "BASIL");
    color("#d9a441") translate([(n == 1 ? 1 : double_w) * pitch / 2 + 12, 0, 0]) key();
    translate([0, 0, 40]) color(cols[form(pod_id)]) pod(pod_id, g);
    translate([0, 0, 40 + H + 30]) color("#e8e2d0") insert_use(pod_id, g, true);
    translate(concat(tube_xy(pod_id, g), [40 + H + 30 + res + 30])) color("#e8e2d0") tube_use();
}

// Volumes: where the soil goes, and the water under the false floor
module soil(p, g) {
    difference() {
        intersection() {
            cavity(p, g);
            translate([-2 * pitch, -pitch, z_clamp]) cube([4 * pitch, 2 * pitch, H - 10 - z_clamp]);
        }
        translate(concat(tube_xy(p, g), [floor_p])) cylinder(d = tube_od, h = H);
    }
}

module water(p, g) {
    q = q_min(p, g, zlist(p));
    difference() {
        intersection() {
            cavity(p, g);
            translate([-2 * pitch, -pitch, floor_p]) cube([4 * pitch, 2 * pitch, res]);
        }
        translate([0, 0, floor_p]) insert_use(p, g, true);
        for (c = cups(p, q)) translate(concat(c, [floor_p - 1])) cylinder(d = cup_od(q), h = res + 2);
        translate(concat(tube_pos(p, q), [floor_p - 1])) cylinder(r = sleeve_or, h = res + 2);
    }
}

if (part == "base3") base3();
else if (part == "tiles3") tiles3();
else if (part == "tiles3_under") tiles3_under();
else if (part == "demo") demo();
else if (part == "lineup") lineup(false);
else if (part == "lineup_wide") lineup(true);
else if (part == "section") section();
else if (part == "exploded") exploded();
else if (part == "pod") pod(pod_id, grid(pod_id));
else if (part == "insert") insert_print(pod_id, grid(pod_id), true);
else if (part == "drain") insert_print(pod_id, grid(pod_id), false);
else if (part == "tube") tube_print();
else if (part == "coaster") coaster(cells, label);
else if (part == "key") key();
else if (part == "soil") soil(pod_id, grid(pod_id));
else if (part == "water") water(pod_id, grid(pod_id));
