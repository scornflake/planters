# Modular herb planter

Herb planters on a 120 mm grid for a Prusa MK4S (250 × 210 mm bed), modelled in
OpenSCAD. Two families: square boxes that key together, and pods that stand on
linking coasters.

![boxes](preview/demo.png)
![pods](preview/pods_base3.png)

| Design | Files | In short |
| --- | --- | --- |
| [Boxes](#boxes) | `stl/` | square boxes, 150 or 200 mm tall, with a false floor over a water reservoir |
| [Trim](#trim) | `stl/v1/`, `stl/v2/` | keys that join boxes, covers for empty slots, optional rims |
| [Float gauge](#float-gauge) | `stl/float*.stl` | shows the water level of a chute box at the rim |
| [Pods](#pods) | `stl/pods/`, `stl/pods_130/` | six organic shapes on square or hexagonal coasters, 104 or 130 mm across |

The float gauge and pods have not been printed yet. Weights are mesh volume at
1.27 g/cm3 (PETG), not slicer figures.

```
planter.scad    boxes, inserts, trim, float gauge
pods.scad       pods, inserts, fill tube, coasters
concepts.scad   sketch sheet of candidate pod shapes, not for printing
build.sh        regenerates every STL, preview image and README.html
md2html.py      renders this file as README.html, Python only
stl/            boxes, inserts, float gauge, fit test
stl/v1/         trim, version 1
stl/v2/         trim, version 2
stl/pods/       pods, inserts, fill tube, coasters, coaster keys
stl/pods_130/   the same pods at 130 mm, with square coasters
preview/        images used on this page
```

## Boxes

150 mm high, for one or two plants, or a 200 mm single for deep-rooted herbs
such as coriander. A drop-in false floor holds the soil 10 mm above the bottom
with water underneath. A single holds about 1.6 L of soil and 125 ml of water, a
double 260 ml, a tall single 2.2 L.

![section](preview/section.png)
![plain box](preview/section_plain.png)

| File | What it is | Size (mm) | PETG |
| --- | --- | --- | --- |
| `stl/box_single_chute.stl` | one plant, fill chute | 119.7 x 119.7 x 150 | 241 g |
| `stl/box_double_chute.stl` | two plants, fill chute, shared soil | 239.7 x 119.7 x 150 | 376 g |
| `stl/box_single_chute_tall.stl` | one plant, fill chute, 200 mm tall | 119.7 x 119.7 x 200 | 306 g |
| `stl/insert_single_wick.stl` | false floor with wick foot | 114.9 x 114.9 x 12 | 32 g |
| `stl/insert_double_wick.stl` | same, two feet | 234.9 x 114.9 x 12 | 65 g |
| `stl/box_single_plain.stl` | one plant, no chute | 119.7 x 119.7 x 150 | 228 g |
| `stl/box_double_plain.stl` | two plants, no chute | 239.7 x 119.7 x 150 | 363 g |
| `stl/box_single_plain_tall.stl` | one plant, no chute, 200 mm tall | 119.7 x 119.7 x 200 | 288 g |
| `stl/insert_single_drain.stl` | false floor, drainage only | 114.9 x 114.9 x 12 | 37 g |
| `stl/insert_double_drain.stl` | same, double | 234.9 x 114.9 x 12 | 74 g |
| `stl/fit_test.stl` | slot test piece | 36 x 14 x 34 | 4 g |

Boxes and inserts come as two matched sets that do not mix:

- **Chute box + wick insert** (basil, coriander): water down the corner chute. A
  soil-filled foot stands in the water and wicks it up.
- **Plain box + drain insert** (thyme): water from the top; the gap underneath
  catches run-off.

Both sets key together. Other combinations: set `chute` and `wick` in
`planter.scad`.

**Use.** Drop the insert in feet down, a wick insert with its cut corner round
the chute. Fill with potting mix, pressing some into the foot. Water down the
chute until water rises in it, or lightly from the top for a plain box. Push boxes
together and drop a key into each pair of facing slots.

**Printing.** Print `fit_test.stl` twice plus one key first; if the key is tight
between the two, raise `key_clear` (0.2) and re-export the key. The double is
239.7 mm long: place it along X, centred, no brim. Fill a finished box with water
and leave it on paper for an hour before planting.

**Tall box.** The 200 mm single takes the same inserts and rims as a 150 mm box
and joins to either height. Slots on every box stop 120 mm up, so a tall box's
slots are 80 mm long and a standard box's 30 mm slots line up with the bottom of
them. A step key joins a tall box to a standard one, a tall key joins two tall
boxes, and a tall cover fills an empty tall slot (`key_step`, `key_tall` and
`plug_tall*` in the trim folders). The float gauge takes `float_stem_tall.stl`.

![tall box](preview/demo_tall.png)
![step key](preview/tall_closeup.png)

## Trim

Touching boxes take one key per shared grid cell. A cover fills any slot without
a neighbour. An optional rim hides the tabs. Two versions fit the same boxes; do
not mix them on one joint.

| Folder | Rim | Keys and covers |
| --- | --- | --- |
| `stl/v1/` | optional, clips inside the box with spring tabs | drop in loose; tabs sit on the wall top |
| `stl/v2/` | pinned on by the keys and covers | pass through the rim; heads sit in pockets in its top |

Each folder holds `rim_single_chute`, `rim_single_plain`, `rim_double_chute`,
`rim_double_plain`, `key`, `plug_blank`, `plug_basil`, `plug_coriander` and
`plug_thyme`, plus `key_tall`, `key_step`, `plug_tall` and `plug_tall_coriander`
for the tall box. Rims are 9 to 17 g, keys and covers 1 to 4 g. Version 2 keys
and covers are 1.7 mm longer than version 1.

![covers](preview/plugs.png)
![version 1 rim](preview/rim_closeup.png)
![version 2 rim](preview/v2_closeup.png)

- Covers print on their backs, lettering up; a colour change at 2.0 mm gives
  contrasting letters. Other names:
  `openscad -D 'part="plug"' -D 'label="MINT"' -o stl/v1/plug_mint.stl planter.scad`
  (`part="plug2"` for version 2).
- Match the rim to the box: chute rims have a band over the chute wall.
- Version 1: fit keys and covers, then press the rim down until its tabs click
  into the groove 9 mm below the wall top. Prints upside down. Adjust `tab_bump`
  (0.6) if it is too tight or too loose.
- Version 2: set the rim on, then push a key or cover into every slot; an empty
  slot leaves the rim loose. Rims print flat, keys head down. Adjust `key_grip`
  (0.3) in steps of 0.05, testing with two `fit_test.stl` pieces.

## Float gauge

Not yet printed. A float in the fill chute with a stem that reaches the rim.

![float gauge](preview/float.png)
![float in the chute](preview/float_closeup.png)

- `stl/float.stl` and `stl/float_stem.stl`, 1.4 g together; the tall box takes
  `float_stem_tall.stl`. Float prints roof down, stem flat; the stem's forked end
  snaps into the float. Print in a colour that stands out from the box.
- Drop it down the chute cup-side down with the crossbar across the corner,
  before fitting a rim.
- The tip stands 3 mm above the wall when empty and about 10 mm when full, with
  marks every 2 mm. Stop pouring when it stops rising.
- If it sticks, raise `float_clear` (1.2). If the stem is loose, raise
  `stem_grip` (0.15).

## Pods

Not yet printed. Six shapes, each as a single on one cell and a double (`*_wide`)
over two, about 104 mm across and 150 mm tall; a [130 mm set](#large-pods) is
below. Pods have no joining features: each stands on a coaster, and the coasters
link.

![singles](preview/pods_lineup.png)
![doubles](preview/pods_wide.png)

| Shape | Single: size, soil, water, PETG | Double: size, soil, water, PETG |
| --- | --- | --- |
| `horn` | 104 × 103 mm, 0.67 L, 47 ml, 142 g | 226 × 106 mm, 1.9 L, 172 ml, 254 g |
| `wring` | 106 × 107 mm, 0.56 L, 46 ml, 162 g | 216 × 114 mm, 1.7 L, 163 ml, 306 g |
| `shell` | 102 × 103 mm, 0.61 L, 49 ml, 186 g | 222 × 103 mm, 1.8 L, 175 ml, 356 g |
| `melt` | 104 × 101 mm, 0.73 L, 79 ml, 171 g | 217 × 111 mm, 2.0 L, 224 ml, 299 g |
| `pebbles` | 108 × 107 mm, 0.64 L, 50 ml, 169 g | 228 × 109 mm, 1.9 L, 174 ml, 316 g |
| `gourd` | 104 × 100 mm, 0.60 L, 55 ml, 164 g | 218 × 105 mm, 1.7 L, 178 ml, 298 g |

Soil is measured to 10 mm below the rim, water is what sits under the false floor.

### Parts per pod

![exploded](preview/pods_exploded.png)

- `<shape>_insert`: false floor 16 mm above the bottom, with a wick cup (two in a
  double) and a sleeve for the fill tube. Cut to pass the pod's waist. 11 to 16 g
  single, 33 to 43 g double.
- `<shape>_drain`: the same floor without wick or tube, for thyme.
- `fill_tube`: fits every pod, funnel 2 mm below the rim. 9 g.

### Coasters

![coasters](preview/pods_tiles.png)

- `coaster` is 119.7 mm square, 65 g; `coaster_double` is 239.7 × 119.7 mm,
  133 g. Both 3.6 mm thick with a 2 mm spill lip and a ring per cell that the
  groove under the pod drops over.
- `coaster_key`: flat bow-tie, 2 mm thick, sits in pockets under two neighbouring
  coasters. One per shared edge.
- `_basil`, `_coriander` and `_thyme` versions carry the name on the front edge.
  Other names: `-D 'label="MINT"'` with `part="coaster"`.
- The three-pot base in the top picture is one double coaster, two singles and
  three keys, 240 × 240 mm.

### Hexagonal coasters

![hex base](preview/pods_hex_base3.png)
![hex coasters](preview/pods_hex_tiles.png)

`coaster_hex*` and `coaster_hex_double*`, from `tile = "hex"` in `pods.scad`.
Pods, inserts, tube and key are unchanged.

- `coaster_hex`: 119.7 mm across the flats, 135 mm corner to corner, 58 g. Rows
  are 104 mm apart, offset half a cell; each coaster keys to up to six neighbours.
- `coaster_hex_double`: 239.7 × 138.3 mm, 136 g. Keys on its six outer edges.
- No pod fits directly in front of a double's middle, so the hex three-pot base
  wraps the singles round one end (`hex3 = "wrap"`, about 360 × 240 mm) or puts
  one on each front corner (`hex3 = "v"`).
- Hexagons and squares do not tile together. Pick one per group.

### Large pods

![large base](preview/pods_130_base3.png)

`stl/pods_130/` is the same set at 130 mm (`pod_d = 130`) on a 146 mm grid. A
two-cell double would be 292 mm long, so these doubles are 1.7 cells
(`double_w = 1.7`) and the double coaster 247.9 mm, the longest that fits the
bed. Its key pockets stay on the grid, so it still links to two singles in a
row, and the three-pot base is 292 × 292 mm.

| Shape | Single: size, soil, water, PETG | Double: size, soil, water, PETG |
| --- | --- | --- |
| `horn` | 130 × 129 mm, 1.09 L, 88 ml, 186 g | 235 × 133 mm, 2.4 L, 223 ml, 296 g |
| `wring` | 133 × 134 mm, 0.90 L, 83 ml, 224 g | 222 × 143 mm, 2.1 L, 208 ml, 369 g |
| `shell` | 127 × 129 mm, 0.98 L, 90 ml, 271 g | 229 × 129 mm, 2.2 L, 225 ml, 449 g |
| `melt` | 130 × 126 mm, 1.18 L, 138 ml, 230 g | 224 × 136 mm, 2.5 L, 289 ml, 355 g |
| `pebbles` | 134 × 134 mm, 1.03 L, 87 ml, 237 g | 237 × 137 mm, 2.3 L, 218 ml, 390 g |
| `gourd` | 130 × 125 mm, 0.97 L, 92 ml, 225 g | 225 × 130 mm, 2.1 L, 216 ml, 358 g |

- Inserts and drains are 15 to 24 g single, 38 to 52 g double. The fill tube and
  coaster key are the standard ones in `stl/pods/`.
- `coaster` is 145.7 mm square, 98 g; `coaster_double` 247.9 × 145.7 mm, 168 g,
  with the same labelled versions.
- Square coasters only: a hexagonal double shortened to 1.7 cells has no key
  pockets left, since they are placed for a two-cell outline.

### Printing the pods

- Pods print upright, inserts plate down, tube funnel down, no supports.
- Doubles are up to 228 mm long and the double coaster 239.7 mm: along X,
  centred, no brim. The large set reaches 237 and 247.9 mm, 1 mm short of the
  bed each side: skirt off as well.
- Clearances are 0.4 mm at the false floor, 0.35 at the coaster ring, 0.25 at
  the tube sleeve and 0.2 at the keys. Nothing has been sliced yet, so expect to
  tune them.
- Both `shell` pods have a small patch of rough mesh inside the rim.
- A pod holds about 50 ml of water against 125 ml for a box. Raise `res` in
  `pods.scad` for more.

## Printing

PETG for parts that stay wet; PLA softens in a sunny window. Arachne perimeters,
no supports, everything in the orientation exported.

Print the boxes with a 0.6 mm nozzle at 0.3 mm layers. Nothing on a box is finer
than the 6 mm slot and the 0.8 mm chamfer, the 2 mm wall comes out as three to
four perimeters, and the time roughly halves against 0.4 mm and 0.2 mm with no
loss of strength. Everything else (inserts, trim, float gauge, pods) is 0.4 mm
nozzle, 0.2 mm layers.

## Changing the design

Parameters are at the top of `planter.scad` and `pods.scad`: grid pitch, height,
reservoir depth (`reservoir_h` for boxes, `res` for pods), wall, clearances. In
`pods.scad`, `pod_d` sets the pod width and `double_w` the length of a double in
cells; the doubles, coasters and their grid follow. A double coaster comes out
`double_w × (pod_d + 16) − 0.3` mm long, so on the 250 mm bed two-cell doubles
stop at `pod_d = 109`, and the 130 mm set uses 1.7. Each pod shape is one
function `Rn(f, a, z)`, drawn for a 104 mm pod; `pod_id` 0 to 5 are the singles,
6 to 11 the doubles. Run `./build.sh` to regenerate all STLs and previews. Other
box heights from 150 mm up work like the tall box: export the box, its keys,
covers and float stem with the same `-D height=`.

The 2 mm box wall is more than the soil needs, but thinning it saves little:
`wall = 1.6` takes 12% off a box, `1.2` takes 25% off and leaves only 0.8 mm
behind the rim groove. Stay at 1.6 or above, and re-export boxes, inserts and
rims together, since all three are sized from it.
