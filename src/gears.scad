// Involute spur gears and simple contrate (face) gears.
function pol(r, a) = [r*cos(a), r*sin(a)];
function _inv(rb, t) = [rb*(cos(t)+t*PI/180*sin(t)), rb*(sin(t)-t*PI/180*cos(t))];
function _ang(p) = atan2(p[1], p[0]);
function _rot(p, a) = [p[0]*cos(a)-p[1]*sin(a), p[0]*sin(a)+p[1]*cos(a)];

// A tooth is centred on angle 0.
module gear2d(m, n, bl=0.06, pa=20, ns=6) {
    rp = m*n/2; rb = rp*cos(pa); ro = rp + m; rr = rp - 1.25*m;
    t0 = rr > rb ? sqrt(pow(rr/rb,2)-1)*180/PI : 0;
    t1 = sqrt(pow(ro/rb,2)-1)*180/PI;
    inv_p = tan(pa)*180/PI - pa;
    half = 90/n - (bl/2/rp)*180/PI + inv_p;     // half angle at base circle
    f = [for (i=[0:ns]) _rot(_inv(rb, t0+(t1-t0)*i/ns), -half)];
    tooth = concat([[0,0], pol(rr, _ang(f[0]))], f,
        [for (i=[ns:-1:0]) [f[i][0], -f[i][1]]], [pol(rr, -_ang(f[0]))]);
    union() {
        circle(r=rr, $fn=max(48, 2*n));
        for (i=[0:n-1]) rotate(360*i/n) polygon(tooth);
    }
}
module gear(m, n, h, bl=0.06) linear_extrude(h) gear2d(m, n, bl);

// Contrate wheel: disc on top (z 0..-disc), teeth pointing down. A tooth is
// centred on angle 90. dp = depth of the pitch line below the disc.
module contrate(m, n, disc, face, dp=0.6, bl=0.06) {
    r = m*n/2; tip = 0.5*m*2*0.9;               // addendum 0.9 m
    translate([0,0,-disc]) cylinder(r=r+face/2, h=disc, $fn=96);
    w = PI*m/2 - bl; k = tan(20);
    intersection() {
        difference() {
            translate([0,0,-disc-dp-tip]) cylinder(r=r+face/2, h=dp+tip+0.01, $fn=96);
            translate([0,0,-disc-dp-tip-1]) cylinder(r=r-face/2, h=dp+tip+2, $fn=96);
        }
        for (i=[0:n-1]) rotate(360*i/n) translate([0, r+face, -disc-dp])
            rotate([90,0,0]) linear_extrude(2*face)
                polygon([[-w/2-dp*k, dp+0.01], [-w/2+tip*k, -tip],
                         [ w/2-tip*k, -tip], [ w/2+dp*k, dp+0.01]]);
    }
}
