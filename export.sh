#!/usr/bin/env bash
# Export parts as STL into build/. Usage: ./export.sh [part ...]   or: ./export.sh kit  (hand test)
cd "$(dirname "$0")" && mkdir -p build
[ "$*" = kit ] && set -- mid_plate dial_plate wheel_s wheel_m wheel_h dial_s dial_m dial_h lever1 lever2 pawl1 pawl2 jumper_m jumper_h feeler washer stem knob stem_saddle arbor_set slide_gear winding_wheel pin_cap bell_crank centre_wheel case_band neck_cap
PARTS=${*:-"wheel_s wheel_m wheel_h dial_s dial_m dial_h lever1 lever2 pawl1 pawl2 jumper_m jumper_h feeler stem knob arbor_set slide_gear winding_wheel bell_crank barrel barrel_lid barrel_arbor arbor2 arbor3 arbor4 centre_wheel escape_arbor platform steel springs mid_plate dial_plate back_plate case_band neck_cap stem_saddle pin_cap washer bezel case_back crystal button bow"}
one() { s=$(date +%s); log=$(openscad -o "build/$1.stl" -D "part=\"$1\"" -D print_pose=true -D hours=0 -D minutes=0 -D seconds=0 timer.scad 2>&1) || { echo "FAIL $1"; echo "$log" | tail -3; exit 1; }
  echo "$log" | grep -iE "warning|error" ; echo "$1 $(( $(date +%s)-s ))s"; }
export -f one
printf '%s\n' $PARTS | xargs -P "$(nproc)" -I{} bash -c 'one {}'
