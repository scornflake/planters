#!/bin/sh
# Regenerates every STL and preview image (planter.scad, pods.scad) and README.html.
set -e
cd "$(dirname "$0")"
mkdir -p stl/v1 stl/v2 preview

stl() { # name, then -D overrides
    out="stl/$1.stl"; shift
    openscad -q --backend Manifold --export-format binstl -o "$out" "$@" planter.scad
    echo "wrote $out"
}

# Chute boxes take the wick inserts. Plain boxes (no chute) take the drain inserts.
stl box_single_chute      -D 'part="box"'    -D units=1 -D chute=true
stl box_double_chute      -D 'part="box"'    -D units=2 -D chute=true
stl insert_single_wick    -D 'part="insert"' -D units=1 -D chute=true  -D wick=true
stl insert_double_wick    -D 'part="insert"' -D units=2 -D chute=true  -D wick=true
stl box_single_plain      -D 'part="box"'    -D units=1 -D chute=false
stl box_double_plain      -D 'part="box"'    -D units=2 -D chute=false
stl insert_single_drain   -D 'part="insert"' -D units=1 -D chute=false -D wick=false
stl insert_double_drain   -D 'part="insert"' -D units=2 -D chute=false -D wick=false

# Version 1 trim: loose keys and covers, optional rim that clips inside the box
stl v1/rim_single_chute   -D 'part="rim"'    -D units=1 -D chute=true
stl v1/rim_double_chute   -D 'part="rim"'    -D units=2 -D chute=true
stl v1/rim_single_plain   -D 'part="rim"'    -D units=1 -D chute=false
stl v1/rim_double_plain   -D 'part="rim"'    -D units=2 -D chute=false
stl v1/key                -D 'part="key"'
stl v1/plug_blank         -D 'part="plug"'   -D 'label=""'
stl v1/plug_basil         -D 'part="plug"'   -D 'label="BASIL"'
stl v1/plug_coriander     -D 'part="plug"'   -D 'label="CORIANDER"'
stl v1/plug_thyme         -D 'part="plug"'   -D 'label="THYME"'

# Version 2 trim: the rim is pinned on by the keys and covers that pass through it
stl v2/rim_single_chute   -D 'part="rim2"'   -D units=1 -D chute=true
stl v2/rim_double_chute   -D 'part="rim2"'   -D units=2 -D chute=true
stl v2/rim_single_plain   -D 'part="rim2"'   -D units=1 -D chute=false
stl v2/rim_double_plain   -D 'part="rim2"'   -D units=2 -D chute=false
stl v2/key                -D 'part="key2"'
stl v2/plug_blank         -D 'part="plug2"'  -D 'label=""'
stl v2/plug_basil         -D 'part="plug2"'  -D 'label="BASIL"'
stl v2/plug_coriander     -D 'part="plug2"'  -D 'label="CORIANDER"'
stl v2/plug_thyme         -D 'part="plug2"'  -D 'label="THYME"'

# Tall boxes: the same box at 200 mm, about 175 mm of soil for coriander. Same inserts
# and rims. Slots stop at the standard key level, so a step key joins a tall box to a
# standard one and a tall key joins two tall boxes. Tall covers fill the long slots.
tall=200
stl box_single_chute_tall  -D 'part="box"'        -D units=1 -D chute=true  -D height=$tall
stl box_single_plain_tall  -D 'part="box"'        -D units=1 -D chute=false -D height=$tall
stl float_stem_tall        -D 'part="float_stem"' -D height=$tall
stl v1/key_tall            -D 'part="key"'        -D height=$tall
stl v1/key_step            -D 'part="key_step"'   -D height=$tall
stl v1/plug_tall           -D 'part="plug"'       -D height=$tall -D 'label=""'
stl v1/plug_tall_coriander -D 'part="plug"'       -D height=$tall -D 'label="CORIANDER"'
stl v2/key_tall            -D 'part="key2"'       -D height=$tall
stl v2/key_step            -D 'part="key2_step"'  -D height=$tall
stl v2/plug_tall           -D 'part="plug2"'      -D height=$tall -D 'label=""'
stl v2/plug_tall_coriander -D 'part="plug2"'      -D height=$tall -D 'label="CORIANDER"'

stl fit_test              -D 'part="fit_test"'

# Float gauge for the chute boxes: float prints roof down, stem prints flat
stl float                 -D 'part="float"'
stl float_stem            -D 'part="float_stem"'

png() { # name, camera, then -D overrides
    out="preview/$1.png"; cam="$2"; shift 2
    openscad -q --backend Manifold --render --imgsize 1600,1100 \
        --colorscheme Tomorrow --camera "$cam" --viewall --autocenter \
        -o "$out" "$@" planter.scad
    echo "wrote $out"
}

png demo          0,0,0,42,0,25,900   -D 'part="demo"'
png demo_top      0,0,0,0,0,0,900     -D 'part="demo"' --projection ortho
png fit_test      0,0,0,60,0,200,150  -D 'part="fit_test"'
png section       0,0,0,65,0,20,500   -D 'part="section"' -D units=1
png section_plain 0,0,0,65,0,20,500   -D 'part="section"' -D units=1 -D chute=false -D wick=false
png insert_single 0,0,0,50,0,30,400   -D 'part="insert"'  -D units=1
png insert_double 0,0,0,50,0,30,500   -D 'part="insert"'  -D units=2
png key           0,0,0,60,0,30,120   -D 'part="key"'
png demo_rim      0,0,0,42,0,25,900   -D 'part="demo_rim"'
png rim           0,0,0,50,0,30,400   -D 'part="rim"' -D units=1
png plugs         0,0,0,35,0,10,120   -D 'part="plugs"'
png demo_front    0,0,0,80,0,8,900    -D 'part="demo"'

# close-up of a fitted label (fixed camera, so not via png())
openscad -q --backend Manifold --render --imgsize 1600,900 --colorscheme Tomorrow \
    --camera 300,-10,125,80,0,8,360 -D 'part="demo"' -o preview/label_closeup.png planter.scad
echo "wrote preview/label_closeup.png"
openscad -q --backend Manifold --render --imgsize 1600,900 --colorscheme Tomorrow \
    --camera 300,-10,125,72,0,14,420 -D 'part="demo_rim"' -o preview/rim_closeup.png planter.scad
echo "wrote preview/rim_closeup.png"

# version 2 trim
png v2_demo       0,0,0,42,0,25,900   -D 'part="demo2"'
png v2_rim        0,0,0,50,0,30,400   -D 'part="rim2"' -D units=1
png v2_parts      0,0,0,40,0,15,120   -D 'part="plugs2"'
openscad -q --backend Manifold --render --imgsize 1600,900 --colorscheme Tomorrow \
    --camera 280,-10,135,62,0,18,380 -D 'part="demo2"' -o preview/v2_closeup.png planter.scad
echo "wrote preview/v2_closeup.png"

# tall box keyed to standard boxes
png demo_tall     0,0,0,42,0,25,900   -D 'part="demo_tall"'
openscad -q --backend Manifold --render --imgsize 1600,900 --colorscheme Tomorrow \
    --camera 120,70,165,68,0,35,230 -D 'part="demo_tall"' -o preview/tall_closeup.png planter.scad
echo "wrote preview/tall_closeup.png"

# float gauge: whole box, the float itself, then the stem tip with the reservoir empty and full
png float         0,0,0,68,0,315,500  -D 'part="demo_float"' -D units=1
fcam() { # name, camera, water depth
    openscad -q --backend Manifold --render --imgsize 1600,900 --colorscheme Tomorrow \
        --camera "$2" -D 'part="demo_float"' -D units=1 -D "float_level=$3" -o "preview/$1.png" planter.scad
    echo "wrote preview/$1.png"
}
fcam float_closeup 16,16,14,72,0,315,130  8
fcam float_empty   16,16,146,72,0,315,150 0
fcam float_full    16,16,146,72,0,315,150 10

# concept sheet: twelve candidate forms for the next round of pods (sketches only)
csheet() { # name, image size, camera, then -D overrides
    out="preview/$1.png"; size="$2"; cam="$3"; shift 3
    openscad -q --backend Manifold --render --imgsize "$size" \
        --colorscheme Tomorrow --projection ortho --camera "$cam" \
        -o "$out" "$@" concepts.scad
    echo "wrote $out"
}
csheet concepts     2000,2000 300,-760,50,65,0,0,2300
csheet concepts_top 2000,1500 300,-235,0,0,0,0,1650 -D flat_labels=true

# Pods: six shapes, single and double width, on linking coasters. Two sizes:
# stl/pods/ at the defaults (104 mm pods on the 120 mm box grid) and stl/pods_130/
# (130 mm pods, 1.7-cell doubles: the longest double coaster that fits the 250 mm bed).
# The fill tube and the coaster key are the same for both.
pexp() { # output name, then -D overrides. Writes into stl/$pdir with the $psize options.
    out="stl/$pdir/$1.stl"; shift
    openscad -q --backend Manifold --export-format binstl -o "$out" "$@" $psize pods.scad
    echo "wrote $out"
}
pods_set() { # pods, inserts and square coasters for one size
    mkdir -p "stl/$pdir"
    i=0
    for n in horn wring shell melt pebbles gourd; do
        pexp "$n"             -D 'part="pod"'    -D pod_id=$i &
        pexp "${n}_insert"    -D 'part="insert"' -D pod_id=$i &
        pexp "${n}_drain"     -D 'part="drain"'  -D pod_id=$i &
        pexp "${n}_wide"        -D 'part="pod"'    -D pod_id=$((i + 6)) &
        pexp "${n}_wide_insert" -D 'part="insert"' -D pod_id=$((i + 6)) &
        pexp "${n}_wide_drain"  -D 'part="drain"'  -D pod_id=$((i + 6)) &
        wait
        i=$((i + 1))
    done
    for c in 1 2; do
        s=coaster; [ $c = 2 ] && s=coaster_double
        pexp "$s"             -D 'part="coaster"' -D cells=$c &
        pexp "${s}_basil"     -D 'part="coaster"' -D cells=$c -D 'label="BASIL"' &
        pexp "${s}_coriander" -D 'part="coaster"' -D cells=$c -D 'label="CORIANDER"' &
        pexp "${s}_thyme"     -D 'part="coaster"' -D cells=$c -D 'label="THYME"' &
        wait
    done
}
pdir=pods; psize=""
pods_set
pexp fill_tube   -D 'part="tube"'
pexp coaster_key -D 'part="key"'
for c in 1 2; do
    s=coaster_hex; [ $c = 2 ] && s=coaster_hex_double
    pexp "$s"             -D 'tile="hex"' -D 'part="coaster"' -D cells=$c &
    pexp "${s}_basil"     -D 'tile="hex"' -D 'part="coaster"' -D cells=$c -D 'label="BASIL"' &
    pexp "${s}_coriander" -D 'tile="hex"' -D 'part="coaster"' -D cells=$c -D 'label="CORIANDER"' &
    pexp "${s}_thyme"     -D 'tile="hex"' -D 'part="coaster"' -D cells=$c -D 'label="THYME"' &
    wait
done
pdir=pods_130; psize="-D pod_d=130 -D double_w=1.7"
pods_set

ppng() { # name, image size, camera, then other options
    out="preview/$1.png"; size="$2"; cam="$3"; shift 3
    openscad -q --backend Manifold --render --imgsize "$size" \
        --colorscheme Tomorrow --camera "$cam" -o "$out" "$@" pods.scad
    echo "wrote $out"
}
ppng pods_base3        2000,1500 0,60,70,58,0,25,900     -D 'part="base3"' &
ppng pods_base3_top    1600,1600 0,60,0,0,0,0,900        -D 'part="base3"' --projection ortho &
ppng pods_tiles        1800,1300 0,60,0,50,0,25,780      -D 'part="tiles3"' &
ppng pods_tiles_under  1800,1300 0,180,0,40,0,25,900     -D 'part="tiles3_under"' &
ppng pods              2000,1400 120,60,70,60,0,25,1100  -D 'part="demo"' &
wait
ppng pods_lineup       2400,800  337,0,70,65,0,0,1150    -D 'part="lineup"' --projection ortho &
ppng pods_wide         2200,1700 250,-260,60,62,0,0,1650 -D 'part="lineup_wide"' --projection ortho &
ppng pods_section      1500,1500 0,0,75,78,0,0,480       -D 'part="section"' -D pod_id=0 &
ppng pods_section_wide 2000,1300 0,0,75,78,0,0,700       -D 'part="section"' -D pod_id=6 &
ppng pods_exploded     1200,1800 0,0,150,72,0,25,1150    -D 'part="exploded"' -D pod_id=0 &
wait
# the same on hexagonal coasters
ppng pods_hex_base3       1800,1350 50,50,60,55,0,20,1150  -D 'tile="hex"' -D 'part="base3"' &
ppng pods_hex_base3_v     1800,1350 0,50,60,55,0,20,1150   -D 'tile="hex"' -D 'hex3="v"' -D 'part="base3"' &
ppng pods_hex             1800,1350 150,50,60,55,0,20,1100 -D 'tile="hex"' -D 'part="demo"' &
ppng pods_hex_tiles       1800,1300 50,50,0,50,0,20,1000   -D 'tile="hex"' -D 'part="tiles3"' &
ppng pods_hex_tiles_under 1800,1300 50,160,0,40,0,20,1050  -D 'tile="hex"' -D 'part="tiles3_under"' &
wait

# the 130 mm set on its coasters
ppng pods_130_base3 2000,1500 0,60,70,58,0,25,1050 -D pod_d=130 -D double_w=1.7 -D 'part="base3"'

# this README as a web page
python3 md2html.py README.md README.html && echo "wrote README.html"
