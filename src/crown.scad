// Four-position crown: one stem, one sliding gear, one bell crank.
include <config.scad>
use <gears.scad>

stem_y0   = 9.5;      // inner end of the stem, crown fully in
long_y    = [15.6, 24.65];
collar_y  = crank_y + stem_y(1);
stem_end  = 47.4;

module _cy(y0, y1, r) translate([0, y1, 0]) rotate([90,0,0]) cylinder(r=r, h=y1-y0, $fn=48);

module stem() translate([0,0,z_stem]) difference() {
    union() {
        // tooth centred on +Z for both pinions, valley opposite a contrate tooth
        translate([0,stem_y0+1.0,0]) rotate([90,0,0]) rotate(90+180/stem_wind_n) gear(set_m, stem_wind_n, 1.0, backlash);
        _cy(stem_y0+1.0, long_y[0], 1.4);
        translate([0,long_y[1],0]) rotate([90,0,0]) rotate(90+180/stem_set_n) gear(set_m, stem_set_n, long_y[1]-long_y[0], backlash);
        _cy(long_y[1], stem_end, stem_d/2);
        for (s=[-1,1]) _cy(collar_y+s*1.05-0.5, collar_y+s*1.05+0.5, 3.1);
    }
    for (p=[1:4]) translate([0, detent_y - crown_pull(p), 0])
        rotate([90,0,0]) rotate_extrude($fn=48) translate([stem_d/2+0.12,0]) circle(d=0.8, $fn=16);
    // flat for the crown
    translate([-5, stem_end-4, 1.4]) cube([10, 5, 5]);
}

module crown_knob() translate([0,0,z_stem]) difference() {
    union() {
        translate([0, stem_end+2.0, 0]) rotate([90,0,0]) linear_extrude(5.0)
            difference() { circle(r=6, $fn=96);
                for (i=[0:29]) rotate(12*i) translate([6.15,0]) circle(d=0.75, $fn=12); }
    }
    intersection() {
        _cy(0, stem_end, stem_d/2+0.04);
        translate([-5,0,-5]) cube([10, 60, 6.44]);
    }
}

module setting_arbor() {
    top = z_dplate + dplate_t - 0.3;
    translate([0, sl_y, 0]) {
        translate([0,0,z_con]) contrate(set_m, con_set_n, con_disc, con_face);
        translate([0,0,z_con-0.01]) cylinder(d=3.8, h=-z_con-0.85, $fn=48);
        translate([-arbor_sq/2,-arbor_sq/2,-0.9]) cube([arbor_sq, arbor_sq, z_dplate+0.9-0.15]);
        translate([0,0,z_dplate-0.2]) cylinder(d=2.0, h=top-z_dplate+0.2, $fn=32);
    }
}
module slide_gear() difference() {                // origin: centre of the gear teeth
    union() {
        translate([0,0,-lt/2]) rotate(-90) gear(set_m, sl_n, lt, backlash);
        translate([0,0,-sl_groove-0.85]) cylinder(r=2.3, h=sl_groove+0.85-lt/2+0.01, $fn=48);
        translate([0,0,-sl_groove-0.85]) cylinder(r=3.2, h=0.4, $fn=48);
        translate([0,0,-sl_groove+0.45]) cylinder(r=3.2, h=0.4, $fn=48);
    }
    s = arbor_sq + 2*clr_slide;
    translate([-s/2,-s/2,-10]) cube([s, s, 20]);
}

module winding_wheel() {
    dz = z_stem + stem_wind_n*set_m/2 - z_con + 0.6 ;  // disc underside, relative
    translate([0, wind_y, z_con]) difference() {
        union() {
            translate([0,0,dz+con_disc]) contrate(set_m, con_wind_n, con_disc, con_face);
            translate([0,0,-1.0]) rotate(7.5) gear(set_m, con_wind_n, 1.0, backlash);
            translate([0,0,dz]) cylinder(r=4.5, h=-dz-0.5, $fn=64);
        }
        translate([0,0,-10]) cylinder(d=pin_d+2*clr_run, h=20, $fn=32);
    }
}

// bell crank; drawn with the B arm level. Two side plates joined by the pivot tube.
module bell_crank() difference() {
    union() {
        for (s=[-1,1]) translate([s*crank_x,0,0]) rotate([90,0,90]) translate([0,0,-0.5]) linear_extrude(1) {
            hull() { circle(r=1.6,$fn=32); translate([-crank_rb,0]) circle(r=0.7,$fn=24); }
            hull() { circle(r=1.6,$fn=32); translate([0,-crank_ra]) circle(r=0.8,$fn=24); }
        }
        rotate([0,90,0]) translate([0,0,-crank_x]) cylinder(r=1.6, h=2*crank_x, $fn=32);
        for (s=[-1,1]) {
            translate([s*(crank_x+2.6)/2, -crank_rb, 0]) rotate([0,90,0]) cylinder(d=0.75, h=crank_x-2.6, center=true, $fn=20);
            translate([s*(crank_x+2.3)/2, 0, -crank_ra]) rotate([0,90,0]) cylinder(d=0.9, h=crank_x-2.3, center=true, $fn=20);
        }
    }
    rotate([0,90,0]) cylinder(d=pin_d+2*clr_run, h=20, center=true, $fn=32);
}

module crown_group(p) {
    translate([0, crown_pull(p), 0]) { color("silver") stem(); color("goldenrod") crown_knob(); }
    color("steelblue") setting_arbor();
    color("orange") translate([0, sl_y, slide_z[p-1]]) slide_gear();
    color("steelblue") winding_wheel();
    color("tomato") translate([0, crank_y, crank_z]) rotate([-crank_a(p),0,0]) bell_crank();
}
