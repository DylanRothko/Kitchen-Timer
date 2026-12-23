// Kitchen-Timer: every shared dimension lives here. Units: mm, degrees.
// Axes: +Z towards the dial, +Y towards the crown (12 o'clock), z=0 is the
// top of the mid plate. Clockwise as seen from the dial is a negative angle.

function pol(r, a) = [r*cos(a), r*sin(a)];
function mod(a, b) = a - b*floor(a/b);

// ---- printing (resin, 35 um pixel) ----
clr_run   = 0.10;   // radial clearance, running fit
clr_slide = 0.12;   // per side, sliding square
backlash  = 0.06;   // removed from each tooth, at the pitch line
pin_d     = 1.5;    // steel lever and arbor pins

// ---- case ----
case_od   = 76.2;   // 3.0 in
case_wall = 2.6;
move_r    = 34.8;   // movement plate radius

// ---- counter stack: H, M, S (bottom to top), each cam + gate + gear ----
lt        = 0.8;    // one layer
lgap      = 0.4;    // between wheels
wheel_h   = 3*lt + lgap;
z_h = 0.3; z_m = z_h + wheel_h; z_s = z_m + wheel_h;
function z_cam(z)  = z;
function z_gate(z) = z + lt;
function z_gear(z) = z + 2*lt;
z_g       = z_s + wheel_h;              // 1 rpm centre wheel
z_dplate  = z_g + lt + 0.4;             // underside of dial plate
dplate_t  = 1.6;
mplate_t  = 2.0;
bay_h     = 13.8;                       // mid plate to back plate
bplate_t  = 1.5;

post_d    = 2.0;                        // fixed steel centre post
h_tube_r  = 2.0;
m_tube_r  = 3.2;
s_tube_r  = 4.4;

set_m = 0.5; set_n = 60;                // setting gears on S, M, H
gate_r = 13; gate_depth = 1.8; gate_az = -46;
finger_w = 0.9; finger_t = 0.5;

// ---- borrow levers (S->M and M->H) ----
lev_r     = 26;                         // pivot radius
lev_beta  = 65;                         // follower azimuth from pivot
lev_len   = sqrt(lev_r*lev_r - 11*11);  // pivot to follower
snail_rb  = 9.2; snail_rise = 3.3;
snail_lag = 3;                          // cliff passes 3 deg after zero
l1_az = 161.4; l2_az = 228;
star_n = 12; star_ro = 5.2; star_ri = 3.9;
jm_az = 198; jh_az = 288;               // detent jumpers

// ---- train: barrel 0.5 rev/h ... centre wheel 60 rev/h ----
barrel_c = [0, -16]; barrel_n = 72; barrel_m = 0.5; barrel_face = 5;
barrel_id = 31;
a2_pn = 12; a2_wn = 75; a2_m = 0.35;
a3_pn = 12; a3_wn = 64; a3_m = 0.35;
a4_pn = 10; a4_wn = 30;
cw_n = 60;  cw_m = 0.4;
e_pn = 30;  e_wn = 40; esc_m = 0.25; esc_n = 8;
a2_c = barrel_c + pol((barrel_n+a2_pn)*barrel_m/2, 152);
a4_az = 125;
a4_c = pol((cw_n+a4_wn)*cw_m/2, a4_az);
// a3 closes the triangle a2-a3-a4
function _tri(p, q, dp, dq) = let(v=q-p, D=norm(v), x=(D*D+dp*dp-dq*dq)/(2*D),
    h=sqrt(dp*dp-x*x), u=v/D) p + u*x + h*[-u[1], u[0]];
a3_c = _tri(a2_c, a4_c, (a2_wn+a3_pn)*a2_m/2, (a3_wn+a4_pn)*a3_m/2);

// ---- platform escapement, H S Walsh CP136 ----
plat_w = 18; plat_l = 28;
plat_pin_edge = 9.5;                    // published: pinion to plate edge
plat_h = 10;                            // ASSUMED height behind the plate: measure!
plat_az = 22; plat_u = 23;
esc_c = [[cos(plat_az),-sin(plat_az)],[sin(plat_az),cos(plat_az)]]
        * [plat_u, plat_l/2 - plat_pin_edge];
e_c = _tri([0,0], esc_c, (cw_n+e_pn)*cw_m/2, (e_wn+esc_n)*esc_m/2);

// ---- crown selector ----
sl_n = 16; sl_y = (set_n + sl_n)*set_m/2;   // sliding gear axis
sl_groove = 2.0;                            // groove centre below gear centre
arbor_sq  = 2.4;
con_set_n = 20; con_wind_n = 24;            // contrate wheels
stem_set_n = 13; stem_wind_n = 8;
con_disc = 0.9; con_face = 1.2;
wind_y = 4;
z_con = -mplate_t - 0.2;                    // top of setting contrate
z_stem = z_con - con_disc - 0.6 - stem_set_n*set_m/2;
stem_d = 4.0;
crank_z = 3.8; crank_rb = 11.2;
crank_ra = crank_z - z_stem;
crank_y = sl_y + 10.95;
// gear centre heights: 1 wind (neutral), 2 seconds, 3 minutes, 4 hours
slide_z = [z_g + 0.6, z_gear(z_s)+lt/2, z_gear(z_m)+lt/2, z_gear(z_h)+lt/2];
function crank_a(p) = asin((slide_z[p-1] - sl_groove - crank_z)/crank_rb);
function stem_y(p)  = -crank_ra*sin(crank_a(p));   // pin displacement
function crown_pull(p) = stem_y(p) - stem_y(1);

// ---- dials ----
dial_t = 0.8; dial_gap = 0.3;
z_ds = z_dplate + dplate_t + 0.3;
z_dm = z_ds + dial_t + dial_gap;
z_dh = z_dm + dial_t + dial_gap;
dial_rs = 33; dial_rm = 25; dial_rh = 17;
z_crystal = z_dh + dial_t + 0.8;
crystal_t = 1.5;
z_back = -mplate_t - bay_h - bplate_t;      // rear of the back plate
total_h = z_crystal + crystal_t - z_back + 1.5;

// ---- time state helpers ----
function th_s(s) = 6*s;
function th_m(m) = 6*m;
function th_h(h) = 30*h;

// ---- springs: 0.2 mm music wire ----
wire_d = 0.2;
post_r = 1.3;                               // spring posts; the wire is free beyond this
// [anchor xy, contact xy with the lever dropped, z, preload deflection]
// order: lever 1, lever 2, minutes detent, hours detent, zero gate
springs = [
    [[-28.08,   7.48], [-18.26,  -1.78], z_cam(z_s)+lt/2,  4.0],
    [[  8.60, -15.39], [ -3.30, -16.92], z_cam(z_m)+lt/2,  5.0],
    [[-18.55,  -1.94], [-16.39,  -9.65], z_gear(z_m)+lt/2, 0.7],
    [[ 14.68,  -3.07], [  4.07,  -5.96], z_cam(z_h)+lt/2,  2.5],
    [[ 13.54, -16.66], [ 18.10,  -5.56], z_m+0.4,          1.5]];

// ---- shared pivot positions ----
feel_piv = pol(22, 8);                      // zero-gate lever
jump_piv = pol(20.5, 24);                   // minutes detent, relative to jm_az
jump_piv_h = pol(18, 76.5);                 // hours detent, relative to jh_az
detent_y = 39.0;                            // spring wire in the pendant
crank_x = 4.0;                              // bell crank side plates
