// Countdown stack: three independent wheels, snail-cam borrow, zero gate.
include <config.scad>
use <gears.scad>

// ---- lever kinematics, in the pivot-at-azimuth-0 frame ----
function lev_gamma(r) = acos((lev_r*lev_r + lev_len*lev_len - r*r)/(2*lev_r*lev_len));
gamma_base = lev_gamma(snail_rb);
// follower azimuth for a tip radius r
function lev_faz(r) = atan2(lev_len*sin(lev_gamma(r)), lev_r - lev_len*cos(lev_gamma(r)));
az_peak = lev_faz(snail_rb + snail_rise);
// snail radius seen by the follower after the wheel turns back `th` degrees
function snail_r(f) = snail_rb + snail_rise*mod(f, 360)/360;
function follow_r(th, r=11, i=0) = i > 5 ? r :
    follow_r(th, snail_r(lev_faz(r) - th - az_peak - snail_lag), i+1);
// lever rotation about its pivot, 0 = fully dropped
function lev_turn(th) = gamma_base - lev_gamma(follow_r(th));

module snail2d() {
    polygon([for (i=[0:2:358]) pol(snail_r(i), i),
             pol(snail_rb+snail_rise, 359.99)]);
}
module gate2d(r) difference() {
    circle(r=r, $fn=180);
    rotate(gate_az) polygon([[r-gate_depth, -finger_w/2-0.25], [r+0.5, -finger_w/2-1.0],
                 [r+0.5, finger_w/2+1.0], [r-gate_depth, finger_w/2+0.25]]);
}
// steep flank takes the pawl, shallow flank lets the jumper climb
module star2d() polygon([for (i=[0:star_n-1]) each
    [pol(star_ri, 30*i), pol(star_ro, 30*i+20)]]);

module tube(ri, ro, z0, z1) translate([0,0,z0]) difference() {
    cylinder(r=ro, h=z1-z0, $fn=72);
    translate([0,0,-1]) cylinder(r=ri, h=z1-z0+2, $fn=72);
}
// flatted top so a dial can only go on one way
module dial_seat(ro) difference() {
    circle(r=ro, $fn=72);
    translate([ro-0.5, -ro]) square([ro, 2*ro]);
}

// which: "s", "m" or "h"; drawn at reading zero
module count_wheel(which) {
    z  = which=="s" ? z_s : which=="m" ? z_m : z_h;
    ro = which=="s" ? s_tube_r : which=="m" ? m_tube_r : h_tube_r;
    ri = which=="s" ? m_tube_r+clr_run : which=="m" ? h_tube_r+clr_run : post_d/2+clr_run;
    zd = which=="s" ? z_ds : which=="m" ? z_dm : z_dh;
    laz = which=="s" ? l1_az : l2_az;
    difference() {
        union() {
            translate([0,0,z_gear(z)]) rotate(3) gear(set_m, set_n, lt, backlash);
            translate([0,0,z_gate(z)]) linear_extrude(lt) gate2d(which=="s" ? gate_r-0.3 : gate_r);
            translate([0,0,z_cam(z)]) linear_extrude(lt)
                if (which=="h") rotate(jh_az) star2d();
                else rotate(laz + az_peak + snail_lag) snail2d();
            translate([0,0,z]) cylinder(r=ro, h=zd-z, $fn=72);
            translate([0,0,zd]) linear_extrude(dial_t) dial_seat(ro);
            // shoulders that carry the wheel above and keep the layers apart
            translate([0,0,z_gear(z)+lt-0.01]) cylinder(r=ro+1.1, h=lgap-0.05, $fn=72);
            if (which=="h") translate([0,0,0.05]) cylinder(r=3.2, h=z-0.04, $fn=72);
        }
        translate([0,0,z-1]) cylinder(r=ri, h=40, $fn=72);
    }
}

module dial(which) {
    r   = which=="s" ? dial_rs : which=="m" ? dial_rm : dial_rh;
    ro  = which=="s" ? s_tube_r : which=="m" ? m_tube_r : h_tube_r;
    n   = which=="h" ? 12 : 60;
    e   = 0.3;                                   // engraving depth
    difference() {
        cylinder(r=r, h=dial_t, $fn=180);
        translate([0,0,-1]) linear_extrude(3) offset(delta=0.04) dial_seat(ro);
        translate([0,0,dial_t-e]) linear_extrude(1) for (i=[0:n-1]) rotate(-360*i/n) {
            big = which=="h" || i%5==0;
            translate([-(big?0.2:0.1), r-(big?1.8:1.2)]) square([big?0.4:0.2, 5]);
            if (big) translate([0, r-2.4]) text(str(i), size=which=="h"?3.4:3,
                halign="center", valign="top", font="Liberation Sans:style=Bold");
        }
    }
}

// ---- parts drawn in the pivot frame: pivot at origin, dial centre at -X ----
module _bar(a, b, w) hull() { translate(a) circle(d=w, $fn=24); translate(b) circle(d=w, $fn=24); }
hub_r = 1.9;
module _hub(z0, z1) translate([0,0,z0]) difference() {
    cylinder(r=hub_r, h=z1-z0, $fn=40);
    translate([0,0,-1]) cylinder(d=pin_d+2*clr_run, h=z1-z0+2, $fn=32);
}
// where the pawl hangs, and its tip radius, for each lever
function pawl_piv(k) = k==1 ? [18.6-lev_r, 4.6] : [10.4-lev_r, 5.6];
function pawl_tip(k) = k==1 ? [14.6-lev_r, 0]   : [4.25-lev_r, 0];
pawl_pin = 0.8;

module lever(k) {                                 // k=1: S->M, k=2: M->H
    zf = k==1 ? z_cam(z_s) : z_cam(z_m);          // follower layer
    zp = k==1 ? z_gear(z_m) : z_cam(z_h);         // pawl layer
    t = lt - 0.2; pt = 0.35;
    f = pol(snail_rb, lev_faz(snail_rb)) - [lev_r, 0];
    el = pol(15.0, lev_faz(snail_rb)) - [lev_r, 0];
    difference() {
        union() {
            translate([0,0,zf+0.1]) linear_extrude(t) {
                _bar([0,0], el, 1.6);
                hull() { translate(el) circle(d=1.6, $fn=24);
                         translate(f + (el-f)*0.05) circle(d=0.5, $fn=20); }
                circle(r=hub_r, $fn=40);
            }
            translate([0,0,zp+0.1]) linear_extrude(pt) _bar([0,0], pawl_piv(k), 1.6);
            translate([0,0,min(zp,zf)+0.1]) cylinder(r=hub_r, h=abs(zf-zp)+t, $fn=40);
        }
        translate([0,0,-5]) cylinder(d=pin_d+2*clr_run, h=30, $fn=32);
        translate([each pawl_piv(k), zp-1]) cylinder(d=pawl_pin, h=3, $fn=20);
        let(a=pawl_wire(k)[0], b=pawl_wire(k)[1]) translate([each a, zp+0.63])
            rotate([0,0,_ang2(b-a)]) rotate([0,90,0]) cylinder(d=wire_d+0.08, h=12, center=true, $fn=16);
    }
}
// pawl sits on top of its lever arm; the tip drops through the full gear layer
module pawl2d(k) {
    a = pawl_piv(k); b = pawl_tip(k);
    hull() { translate(a) circle(d=1.7, $fn=24); translate(b+[1.6,1.6]) circle(d=0.7, $fn=16); }
    polygon([b, b+[1.2,0], b+[2.0,1.3], b+[1.4,2.1], b+[1.0,0.85], b+[0.5,0.45]]);
}
module pawl(k) {
    zp = k==1 ? z_gear(z_m) : z_cam(z_h);
    translate([0,0,zp+0.48]) linear_extrude(0.4-0.1) difference() {
        pawl2d(k);
        translate(pawl_piv(k)) circle(d=pawl_pin+0.1, $fn=20);
    }
}
// pawl spring: a straight wire through the lever hub, bearing on the pawl's outer face
function _ang2(v) = atan2(v[1], v[0]);
function pawl_wire(k) = let(a=pawl_piv(k), e=pawl_tip(k)+[1.6,1.6], u=(e-a)/norm(e-a), n=[-u[1],u[0]],
        c=a + 0.75*(e-a) + n*(0.475+wire_d/2+0.07), D=norm(c), r=1.37,
        t=_ang2(c) - acos(r/D)) [pol(r, t), c];
module pawl_spring(k) let(w=pawl_wire(k), zp = k==1 ? z_gear(z_m) : z_cam(z_h), v=w[1]-w[0])
    translate([each w[0], zp+0.63]) rotate([0,0,_ang2(v)]) translate([-1.2,0,0]) rotate([0,90,0])
        cylinder(d=wire_d, h=norm(v)+1.2, $fn=12);
module place_lever(k, th) rotate(k==1 ? l1_az : l2_az) translate([lev_r,0,0])
    rotate(lev_turn(th)) children();

// spring-loaded detents: k=1 minutes (gear teeth), k=2 hours (star)
module jumper(k) {
    piv = k==1 ? jump_piv : jump_piv_h;
    zl = k==1 ? z_gear(z_m) : z_cam(z_h);
    r  = k==1 ? 14.75 : 4.2;                      // nose radius when seated
    rotate(k==1 ? jm_az : jh_az) {
        translate([0,0,zl+0.1]) linear_extrude(lt-0.2) difference() {
            union() {
                translate(piv) circle(r=hub_r, $fn=40);
                _bar(piv, [r+2.2, 0.2], 1.3);
                hull() { translate([r+0.15,0]) circle(d=0.3, $fn=16);
                         translate([r+1.9,0]) circle(d=k==1?0.9:1.1, $fn=20); }
            }
            translate(piv) circle(d=pin_d+2*clr_run, $fn=32);
        }
    }
}

// zero gate: one lever, three fingers. lift 0 = resting on the discs,
// lift 1 = dropped into all three notches (alarm trips)
function feel_turn(drop) = drop ? -atan((gate_depth-0.15)/17.8) : 0;
module feeler() {
    tip = pol(gate_r+0.05, gate_az); el = pol(gate_r+5.6, gate_az);
    zt = z_gate(z_s)+lt;
    tail = pol(27.5, 28);
    difference() {
        union() {
            for (z=[z_h, z_m, z_s]) translate([0,0,z_gate(z)+(lt-finger_t)/2]) linear_extrude(finger_t) {
                hull() { translate(el) circle(d=1.8, $fn=24);
                         translate(tip) rotate(gate_az) translate([0.05,-finger_w/2]) square([0.1, finger_w]); }
            }
            translate([0,0,z_gate(z_h)]) linear_extrude(zt-z_gate(z_h)) {
                translate(el) circle(d=1.8, $fn=24);
                _bar(el, feel_piv, 1.5);
                translate(feel_piv) circle(r=hub_r, $fn=40);
            }
            translate([0,0,z_m+0.95]) linear_extrude(1.5) _bar(feel_piv, tail, 1.8);
        }
        translate([each feel_piv, -5]) cylinder(d=pin_d+2*clr_run, h=30, $fn=32);
    }
}
module place_feeler(drop) translate(feel_piv) rotate(feel_turn(drop)) translate(-feel_piv) children();
