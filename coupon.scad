// Tolerance coupon: print this first, in the resin and at the layer height you
// will use for the movement. The result sets clr_run, clr_slide and backlash.
include <src/config.scad>
use <src/gears.scad>
mods = [0.25, 0.35, 0.5];
gaps = [0, 0.04, 0.08, 0.12, 0.16];
module label(s) linear_extrude(0.4) text(s, size=2.2, halign="center", font="Liberation Sans:style=Bold");
difference() {
    cube([62, 26, 2]);
    // row 1: 1.5 mm steel pin, hole oversize as labelled (diameter)
    for (i=[0:4]) translate([6+7*i, 20, -1]) cylinder(d=pin_d+gaps[i], h=5, $fn=48);
    // row 2: square slide for the loose key, clearance per side as labelled
    for (i=[0:4]) translate([6+7*i, 8, -1]) translate([-(arbor_sq/2+gaps[i]),-(arbor_sq/2+gaps[i]),0]) cube([arbor_sq+2*gaps[i], arbor_sq+2*gaps[i], 5]);
    for (i=[0:4]) translate([6+7*i, 13, 1.7]) label(str(round(gaps[i]*100)));
}
// row 3: gear pairs at true centre distance, on 1.5 mm printed posts
for (i=[0:2]) let(m=mods[i], a=(24+12)*m/2) translate([45, 4.5+8*i, 2]) {
    cylinder(d=pin_d, h=2, $fn=32); translate([a,0,0]) cylinder(d=pin_d, h=2, $fn=32);
}
module loose(n, m) difference() { gear(m, n, 0.8, backlash); translate([0,0,-1]) cylinder(d=pin_d+2*clr_run, h=4, $fn=32); }
for (i=[0:2]) { translate([8+16*i, -9, 0]) loose(24, mods[i]); translate([8+16*i+mods[i]*18+3, -17, 0]) loose(12, mods[i]); }
translate([56, -12, 0]) cube([arbor_sq, arbor_sq, 12]);
