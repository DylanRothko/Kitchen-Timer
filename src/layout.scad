// Plates, going train, bought-part envelopes and case.
include <config.scad>
use <gears.scad>
use <counter.scad>
use <crown.scad>

// ---- train levels ----
z_rat  = z_con;                       // ratchet and winding spur, 1.0 thick
z_w2   = z_rat - 1.3;  w2_t = 1.4;    // arbor 2 wheel, top face
z_bar  = z_w2 - w2_t - 0.7;           // barrel, top face
bar_h  = 9.8;                         // 8.0 spring + 0.2 play + 2 x 0.8 lids
z_w3   = z_bar - 1.6;  w3_t = 1.2;
arbor_bot = -mplate_t - bay_h - 0.9;

module at(c) translate([c[0], c[1], 0]) children();
module _arbor(d, z0, z1) translate([0,0,z0]) difference() {
    cylinder(d=d+1.6, h=z1-z0, $fn=40); translate([0,0,-1]) cylinder(d=d, h=z1-z0+2, $fn=32); }
module _pin(z0, z1, d=pin_d) translate([0,0,z0]) cylinder(d=d, h=z1-z0, $fn=32);
module _bored(d=pin_d) difference() { children(); translate([0,0,-50]) cylinder(d=d, h=100, $fn=32); }

module barrel() at(barrel_c) difference() {
    union() {
        translate([0,0,z_bar-bar_h]) cylinder(d=barrel_id+2.2, h=bar_h, $fn=128);
        translate([0,0,z_bar-barrel_face]) gear(barrel_m, barrel_n, barrel_face, backlash);
    }
    translate([0,0,z_bar-bar_h+0.8]) cylinder(d=barrel_id, h=bar_h, $fn=128);
    translate([0,0,z_bar-20]) cylinder(d=4+2*clr_run, h=30, $fn=48);
}
module barrel_lid() at(barrel_c) translate([0,0,z_bar-0.8]) difference() {
    cylinder(d=barrel_id-0.1, h=0.8, $fn=128);
    translate([0,0,-1]) cylinder(d=4+2*clr_run, h=3, $fn=48);
}
module barrel_arbor() at(barrel_c) {
    _pin(z_bar-bar_h-0.2, z_rat-1.0, 4);
    _pin(z_bar-bar_h+0.9, z_bar-0.9, 8);
    translate([0,0,z_rat-1.0]) rotate(90/14) gear(set_m, 56, 1.0, backlash);
    _pin(arbor_bot, -0.6, 2.5);
}
module arbor2() at(a2_c) _bored() {
    translate([0,0,z_bar-barrel_face]) gear(barrel_m, a2_pn, barrel_face+0.3, backlash);
    translate([0,0,z_w2-w2_t]) gear(a2_m, a2_wn, w2_t, backlash);
}
module arbor3() at(a3_c) _bored() {
    translate([0,0,z_w2-w2_t-0.2]) gear(a2_m, a3_pn, w2_t+0.4, backlash);
    translate([0,0,z_w3-w3_t]) cylinder(r=1.6, h=z_w2-w2_t-0.2-(z_w3-w3_t), $fn=40);
    translate([0,0,z_w3-w3_t]) gear(a3_m, a3_wn, w3_t, backlash);
}
module arbor4() at(a4_c) _bored(1.0) {
    translate([0,0,z_w3-w3_t-0.2]) gear(a3_m, a4_pn, w3_t+0.4, backlash);
    translate([0,0,z_w3]) cylinder(d=2.4, h=z_g-z_w3, $fn=40);
    translate([0,0,z_g]) gear(cw_m, a4_wn, lt, backlash);
}
// 1 rpm centre wheel: grips the seconds tube through three spring fingers
module centre_wheel() translate([0,0,z_g]) difference() {
    gear(cw_m, cw_n, lt, backlash);
    translate([0,0,-1]) cylinder(r=s_tube_r-0.03, h=3, $fn=96);
    for (i=[0:2]) rotate(120*i) translate([0,0,-1]) linear_extrude(3) {
        translate([0,-0.2]) square([7,0.4]);
        difference() { circle(r=6.2,$fn=96); circle(r=5.8,$fn=96);
            rotate(75) translate([0,-20]) square([40,40]); rotate(180) translate([0,-0]) square([40,40]);
            translate([-20,-40]) square([40,40]); }
    }
}
module escape_arbor() at(e_c) _bored(1.0) {
    translate([0,0,0.15]) gear(esc_m, e_wn, 0.7, 0.04);
    translate([0,0,0.5]) cylinder(d=2.4, h=z_g-0.5, $fn=40);
    translate([0,0,z_g]) gear(cw_m, e_pn, lt, backlash);
}
// bought: plate, balance envelope behind it, pinion towards the dial
module platform() {
    rotate(plat_az) translate([plat_u-plat_w/2, -plat_l/2, -mplate_t-1.5]) cube([plat_w, plat_l, 1.5]);
    rotate(plat_az) translate([plat_u, 0, -mplate_t-plat_h]) cylinder(r=8.5, h=plat_h-1.5, $fn=64);
    at(esc_c) translate([0,0,-1.0]) gear(esc_m, esc_n, 5.5, 0.03);
}

// The minutes detent has no upper boss: lever 1 sweeps over it when setting backwards.
// [pivot, lower boss top, upper boss bottom, upper boss radius, pin enters upper boss]
piv_bosses = [
    [pol(lev_r,l1_az), z_gear(z_m)-0.05, z_cam(z_s)+lt+0.05, 1.9, true],
    [pol(lev_r,l2_az), z_cam(z_h)-0.05,  z_cam(z_m)+lt+0.05, 1.9, true],
    [feel_piv,         z_gate(z_h)-0.15, z_gate(z_s)+lt+0.15, 1.9, true],
    [_rot2(jump_piv,jm_az),   z_gear(z_m)-0.05, z_gear(z_m)+lt+0.05, 0, false],
    [_rot2(jump_piv_h,jh_az), z_cam(z_h)-0.05,  z_cam(z_h)+lt+0.05, 1.2, false]];
saddle_y = 23.45;
pillars = [for (a=[38, 118, 198, 236, 296, 340]) pol(32.4, a)];
module _pillar_holes(d) for (p=pillars) at(p) translate([0,0,-50]) cylinder(d=d, h=100, $fn=24);
module mid_plate() difference() {
    union() {
        translate([0,0,-mplate_t]) cylinder(r=move_r, h=mplate_t, $fn=180);
        for (p=pillars) at(p) translate([0,0,-0.01]) cylinder(d=4.0, h=z_dplate, $fn=32);
        for (s=[-1,1]) translate([s*6.2-0.8, crank_y-2, -0.01]) cube([1.6, 4, crank_z+1.8]);
        for (v=piv_bosses) if (v[1] > 0.3) at(v[0]) translate([0,0,-0.01]) cylinder(r=1.9, h=v[1]+0.01, $fn=40);
        spring_posts();
    }
    spring_holes();
    for (s=[-1,1]) translate([s*5.4, saddle_y, -mplate_t-1]) cylinder(d=1.3, h=mplate_t+0.4, $fn=24);
    _pillar_holes(1.6);                                       // M2 tapping
    translate([0,0,-1.6]) cylinder(d=post_d, h=5, $fn=32);
    for (q=[pol(lev_r,l1_az), pol(lev_r,l2_az), feel_piv, _rot2(jump_piv,jm_az), _rot2(jump_piv_h,jh_az)])
        at(q) translate([0,0,-1.5]) cylinder(d=pin_d, h=9, $fn=32);
    at([0,wind_y]) translate([0,0,-9]) cylinder(d=pin_d, h=8.4, $fn=32);
    at(a2_c) translate([0,0,-9]) cylinder(d=pin_d+2*clr_run, h=8.4, $fn=32);
    at(a3_c) translate([0,0,-9]) cylinder(d=pin_d+2*clr_run, h=8.4, $fn=32);
    at(barrel_c) translate([0,0,-9]) cylinder(d=2.5+2*clr_run, h=8.5, $fn=32);
    at(a4_c) translate([0,0,-9]) cylinder(d=2.4+4*clr_run, h=20, $fn=32);
    at(e_c) translate([0,0,-1.5]) cylinder(d=1.0+2*clr_run, h=9, $fn=32);
    at(esc_c) translate([0,0,-9]) cylinder(d=3.6, h=20, $fn=40);
    at([0,sl_y]) { translate([0,0,-9]) cylinder(d=3.8+2*clr_run, h=20, $fn=48);
                   translate([0,0,-0.8]) cylinder(r=3.6, h=5, $fn=48);
                   translate([-crank_x-0.8,-1.8,-0.8]) cube([2*crank_x+1.6, 7, 5]); }
    for (s=[-1,1]) translate([s*crank_x-0.8, crank_y-5.2, -5]) cube([1.6, 10.4, 12]);
    translate([-crank_x-0.8, crank_y-2.2, -0.9]) cube([2*crank_x+1.6, 4.4, 3]);
    translate([0,crank_y,crank_z]) rotate([0,90,0]) cylinder(d=pin_d, h=30, center=true, $fn=32);
}
function _rot2(p, a) = [p[0]*cos(a)-p[1]*sin(a), p[0]*sin(a)+p[1]*cos(a)];

module dial_plate() difference() {
    union() {
        translate([0,0,z_dplate]) cylinder(r=move_r, h=dplate_t, $fn=180);
        for (v=piv_bosses) if (v[3] > 0) at(v[0]) translate([0,0,v[2]]) cylinder(r=v[3], h=z_dplate-v[2]+0.01, $fn=40);
    }
    for (v=piv_bosses) if (v[4]) at(v[0]) translate([0,0,0]) cylinder(d=pin_d+0.1, h=z_dplate+0.4, $fn=32);
    for (p=pillars) at(p) translate([0,0,z_dplate-1]) { cylinder(d=2.2, h=9, $fn=24);
        translate([0,0,1.6]) cylinder(d=4.0, h=9, $fn=32); }
    translate([0,0,z_dplate-1]) cylinder(r=s_tube_r+clr_run, h=9, $fn=72);
    for (c=[a4_c, e_c]) at(c) translate([0,0,z_dplate-1]) cylinder(d=1.0+2*clr_run, h=9, $fn=24);
    at([0,sl_y]) translate([0,0,z_dplate-1]) cylinder(d=2.0+2*clr_run, h=9, $fn=32);
}
module back_plate() difference() {
    union() {
        translate([0,0,z_back]) cylinder(r=move_r, h=bplate_t, $fn=180);
        for (p=[for (a=[118, 198, 236, 296, 340]) pol(32.4, a)]) if (norm(p-barrel_c) > 20.6 && norm(p-a3_c) > 14 && norm(p-a2_c) > 16)
            at(p) translate([0,0,z_back]) cylinder(d=4.0, h=bplate_t+bay_h, $fn=32);
    }
    _pillar_holes(2.2);
    at(barrel_c) translate([0,0,z_back-1]) cylinder(d=2.5+2*clr_run, h=9, $fn=32);
    for (c=[a2_c, a3_c]) at(c) translate([0,0,z_back+0.5]) cylinder(d=pin_d+2*clr_run, h=9, $fn=32);
    at(a4_c) translate([0,0,z_back+0.5]) cylinder(d=1.0+2*clr_run, h=9, $fn=32);
    rotate(plat_az) translate([plat_u,0,z_back-1]) cylinder(r=8, h=9, $fn=64);   // view of the balance
}

// ---- case ----
case_ir = case_od/2 - case_wall;
z_cb = z_back - 0.2;                       // case back seat
z_ct = z_crystal;
module _neck() translate([0,0,z_stem]) rotate([-90,0,0]) cylinder(r=5.2, h=43.2, $fn=64);
// The movement goes in from the back with the stem already fitted, so the lower
// half of the pendant is a separate cap, held by the two detent wires and the case back.
module _slot(g) translate([-4+g, 30, -60]) cube([8-2*g, 30, 60+z_stem-g]);
module case_band() difference() { _band(); _slot(0); }
module neck_cap() intersection() { _band(); _slot(0.05); }
// cradle under the long stem pinion; glued into the mid plate after the stem is in
module stem_saddle() difference() {
    union() {
        for (s=[-1,1]) translate([s*5.4, saddle_y, 0]) {
            translate([-0.7, -0.9, z_stem-4.9]) cube([1.4, 1.8, -z_stem+4.9-mplate_t-0.02]);
            translate([0,0,-mplate_t-0.1]) cylinder(d=1.2, h=1.3, $fn=24); }
        translate([-6.1, saddle_y-0.9, z_stem-4.9]) cube([12.2, 1.8, 2.6]);
    }
    translate([0, saddle_y-2, z_stem]) rotate([-90,0,0]) cylinder(r=stem_set_n*set_m/2+set_m+clr_run, h=4, $fn=72);
}
// glued on the minutes detent pin, under the sweep of lever 1
module washer() at(_rot2(jump_piv,jm_az)) translate([0,0,z_gear(z_m)+lt]) difference() {
    cylinder(r=1.6, h=0.3, $fn=40); translate([0,0,-1]) cylinder(d=pin_d+0.05, h=3, $fn=32);
}
// glued to the end of the winding wheel pin
module pin_cap() at([0,wind_y]) difference() {
    translate([0,0,-6.5]) cylinder(r=1.4, h=1.3, $fn=40);
    translate([0,0,-7]) cylinder(d=pin_d+0.05, h=5, $fn=32);
}
module _band() difference() {
    union() {
        translate([0,0,z_cb]) cylinder(d=case_od, h=z_ct-z_cb, $fn=240);
        difference() { _neck(); translate([0,0,z_stem]) sphere(r=36, $fn=60); }
        translate([0,40.2,z_stem]) rotate([0,90,0]) cylinder(d=5, h=13.5, center=true, $fn=32); // bow bosses
        rotate(30) translate([35.6,0,z_m+1.7]) rotate([0,90,0]) cylinder(d=6.5, h=4.4, $fn=40);
    }
    translate([0,0,z_cb-1]) cylinder(r=case_ir, h=z_ct-z_cb+2, $fn=240);
    translate([0,0,z_ct-1.2]) cylinder(r=case_ir+1.2, h=5, $fn=240);   // bezel spigot
    translate([0,0,z_cb-1]) cylinder(r=case_ir+1.2, h=2.2, $fn=240);
    translate([0,0,z_stem]) rotate([-90,0,0]) { cylinder(d=stem_d+2*clr_run, h=60, $fn=48);
        cylinder(r=3.4, h=37, $fn=48); }
    translate([1.75, detent_y, z_stem-10]) cylinder(d=0.6, h=20, $fn=16);     // detent wire
    translate([-1.75-0.3+0.3, detent_y, z_stem-10]) cylinder(d=0.6, h=20, $fn=16);
    translate([0,40.2,z_stem]) for (s=[-1,1]) translate([s*7,0,0]) rotate([0,90,0]) cylinder(d=1.6, h=4, center=true, $fn=20);
    rotate(30) translate([30,0,z_m+1.7]) rotate([0,90,0]) { cylinder(d=3.2, h=20, $fn=32); }
}
module bezel() { _pointer(); _bezel_ring(); }
module _bezel_ring() difference() {
    union() {
        translate([0,0,z_ct]) cylinder(d1=case_od, d2=case_od-3, h=crystal_t+0.6, $fn=240);
        translate([0,0,z_ct-1.1]) cylinder(r=case_ir+1.1, h=1.2, $fn=240);
    }
    translate([0,0,z_ct-5]) cylinder(r=case_ir-1.4, h=20, $fn=240);
    translate([0,0,z_ct]) cylinder(r=case_ir-0.1, h=crystal_t+0.05, $fn=240);
}
module crystal() translate([0,0,z_ct+0.02]) cylinder(r=case_ir-0.2, h=crystal_t, $fn=180);
module case_back() translate([0,0,z_cb-1.5]) union() {
    cylinder(d1=case_od-2, d2=case_od, h=1.5, $fn=240);
    difference() { cylinder(r=case_ir+1.1, h=2.6, $fn=240); translate([0,0,1.5]) cylinder(r=case_ir-0.6, h=5, $fn=240); }
}
module button() rotate(30) translate([0,0,z_m+1.7]) rotate([0,90,0]) {
    translate([0,0,29.0]) cylinder(d=3.0, h=12, $fn=32); translate([0,0,40.8]) cylinder(d=5.4, h=2, $fn=40);
}
module bow() translate([0,40.2,z_stem]) {
    rotate_extrude(angle=180, $fn=96) translate([19,0]) circle(d=3, $fn=32);
    for (s=[-1,1]) { translate([s*13.4,0,0]) rotate([0,90,0]) cylinder(d=3, h=12.2, center=true, $fn=32);
        translate([s*6.6,0,0]) rotate([0,90,0]) cylinder(d=1.4, h=2.6, center=true, $fn=20); }
}
module _pointer() translate([0, case_ir-2.6, z_dh+dial_t-0.4]) linear_extrude(0.6) polygon([[-1.6,2.4],[1.6,2.4],[0,-0.6]]);
// ---- springs, clamped in posts on the mid plate; shape is a loaded cantilever ----
function _u(v) = v/norm(v);
function _perp(v) = [-v[1], v[0]];
// direction of the relaxed wire: past the contact, towards the dial centre
function _free(s) = let(v=s[1]-s[0], w=_perp(_u(v)), g=(w*s[1] > 0 ? 1 : -1)) _u(v - w*g*s[3]);
function _wire(s, c, n=12) = let(u=_free(s), w=_perp(u), a=s[0]+u*post_r, L=(c-a)*u, d=(c-a)*w)
    concat([s[0]], [for (i=[0:n]) let(x=i/n) a + u*L*x + w*d*(3*x*x-x*x*x)/2]);
module spring_posts() for (s=springs) at(s[0]) translate([0,0,-0.01]) cylinder(r=post_r, h=s[2]+0.9, $fn=32);
module spring_holes() for (s=springs) translate([each s[0], s[2]]) rotate([0,0,atan2(_free(s)[1],_free(s)[0])])
    rotate([0,90,0]) cylinder(d=wire_d+0.1, h=8, center=true, $fn=16);
function _about(p, c, a) = c + _rot2(p-c, a);
// ts, tm: turn of the seconds and minutes wheels; drop: gate open
module wires(ts, tm, drop) {
    for (i=[0:4]) let(s=springs[i],
        c = i==0 ? _about(s[1], pol(lev_r,l1_az), lev_turn(ts)) : i==1 ? _about(s[1], pol(lev_r,l2_az), lev_turn(tm))
          : i==4 ? _about(s[1], feel_piv, feel_turn(drop)) : s[1], p=_wire(s, c))
        translate([0,0,s[2]-wire_d/2]) linear_extrude(wire_d) for (k=[0:len(p)-2])
            hull() for (q=[p[k],p[k+1]]) translate(q) circle(d=wire_d, $fn=8);
    place_lever(1, ts) pawl_spring(1);
    place_lever(2, tm) pawl_spring(2);
}
module steel() color("silver") {
    _pin(-1.6, z_dh+0.4, post_d);
    for (q=[pol(lev_r,l1_az), pol(lev_r,l2_az), feel_piv])
        at(q) _pin(-1.5, z_g-0.3);
    at(_rot2(jump_piv,jm_az)) _pin(-1.5, z_gear(z_m)+lt+0.3);
    at(_rot2(jump_piv_h,jh_az)) _pin(-1.5, z_cam(z_h)+lt-0.15);
    at([0,wind_y]) _pin(-6.5,-0.7);
    for (c=[a2_c, a3_c]) at(c) _pin(arbor_bot, -0.65);
    at(a4_c) _pin(arbor_bot, z_dplate+dplate_t-0.2, 1.0);
    at(e_c) _pin(-1.45, z_dplate+dplate_t-0.2, 1.0);
    translate([0,crank_y,crank_z]) rotate([0,90,0]) cylinder(d=pin_d, h=14, center=true, $fn=32);
}
