#!/usr/bin/env python3
"""Geometry checks on the rendered parts (needs openscad, trimesh, manifold3d, shapely, scipy).

1. every part is a closed solid          2. nothing collides, in several states
3. meshing gears can turn without jamming 4. the borrow levers advance exactly one step
5. the zero gate opens only at 0:00:00    6. train arithmetic
"""
import itertools, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np, trimesh
from shapely import affinity
from shapely.ops import unary_union

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TMP = tempfile.mkdtemp()
STATIC = """wheel_s wheel_m wheel_h dial_s dial_m dial_h jumper_m jumper_h arbor_set winding_wheel barrel
barrel_lid barrel_arbor arbor2 arbor3 arbor4 centre_wheel escape_arbor platform steel mid_plate dial_plate
back_plate case_band bezel case_back crystal button bow""".split()
LEVERS = "lever1 lever2 pawl1 pawl2".split()
CROWN = "stem knob slide_gear bell_crank".split()
fails = []
def report(ok, msg):
    print(("ok    " if ok else "FAIL  ") + msg)
    if not ok: fails.append(msg)

def render(part, **v):
    f = os.path.join(TMP, part + "_" + "_".join(f"{k}{x}" for k, x in v.items()) + ".stl")
    if not os.path.exists(f):
        d = dict(hours=0, minutes=0, seconds=0, crown=1, tripped="false"); d.update(v)
        cmd = ["openscad", "-o", f, "-D", f'part="{part}"', "-D", "print_pose=true"]
        for k, x in d.items(): cmd += ["-D", f"{k}={x}"]
        cmd.append("timer.scad")
        r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
        if r.returncode or "WARNING" in r.stderr or "ERROR" in r.stderr:
            raise RuntimeError(part + "\n" + r.stderr[-600:])
    return trimesh.load(f)

def cfg(*names):
    f = os.path.join(TMP, "q.scad"); o = os.path.join(TMP, "q.echo")
    open(f, "w").write(f'include <{ROOT}/src/config.scad>\n' + "".join(f'echo({n}={n});' for n in names))
    subprocess.run(["openscad", "-o", o, f], capture_output=True, check=True)
    out = {}
    for l in open(o):
        k, x = l.split("ECHO: ")[1].split(" = "); out[k] = eval(x)
    return out
C = cfg("barrel_c", "a2_c", "a3_c", "a4_c", "e_c", "esc_c", "z_m", "z_h", "z_s", "lt", "lev_r", "l1_az", "l2_az",
        "gate_az", "total_h", "slide_z", "sl_y", "wind_y", "z_g",
        "barrel_n", "a2_pn", "a2_wn", "a3_pn", "a3_wn", "a4_pn", "a4_wn", "cw_n", "e_pn", "e_wn", "esc_n")

def vol(a, b):
    if (a.bounds[0] > b.bounds[1]).any() or (b.bounds[0] > a.bounds[1]).any(): return 0.0
    m = trimesh.boolean.intersection([a, b], engine="manifold", check_volume=False)
    return abs(m.volume) if len(m.faces) else 0.0
def turn(m, deg, c=(0, 0)):
    m = m.copy(); m.apply_transform(trimesh.transformations.rotation_matrix(np.radians(deg), [0, 0, 1], [c[0], c[1], 0])); return m

STATES = [dict(h=0, m=0, s=0, crown=1), dict(h=1, m=15, s=30, crown=2), dict(h=5, m=59, s=59, crown=3),
          dict(h=11, m=1, s=1, crown=4)]
jobs = [(p, {}) for p in STATIC] + [("feeler", dict(tripped=t)) for t in ("false", "true")]
for st in STATES:
    jobs += [(p, dict(crown=st["crown"])) for p in CROWN]
    jobs += [(p, dict(seconds=st["s"]) if p[-1] == "1" else dict(minutes=st["m"])) for p in LEVERS]
jobs = [j for i, j in enumerate(jobs) if j not in jobs[:i]]
with ThreadPoolExecutor(os.cpu_count()) as ex: list(ex.map(lambda j: render(j[0], **j[1]), jobs))
base = {p: render(p) for p in STATIC}
solids = {**{f"{p} {v}": render(p, **v) for p, v in jobs}}
leaky = [n for n, m in solids.items() if not m.is_volume]
report(not leaky, "all parts are closed solids" + (": not " + ", ".join(leaky) if leaky else ""))

# ---- meshing pairs: rotate one gear through a tooth pitch, it must fit somewhere ----
MESH = [("barrel", "arbor2", C["a2_c"], 12), ("arbor2", "arbor3", C["a3_c"], 12), ("arbor3", "arbor4", C["a4_c"], 10),
        ("arbor4", "centre_wheel", (0, 0), 60), ("centre_wheel", "escape_arbor", C["e_c"], 30),
        ("platform", "escape_arbor", C["e_c"], 40), ("winding_wheel", "barrel_arbor", C["barrel_c"], 56)]
for a, b, c, n in MESH:
    v = min(vol(base[a], turn(base[b], k*360/n/24, c)) for k in range(24))
    report(v < 0.002, f"gear mesh {a} / {b}: overlap {v:.4f} mm3")
for name, crown, gear, c, n in (("setting", 1, "arbor_set", (0, C["sl_y"]), 22), ("setting", 4, "arbor_set", (0, C["sl_y"]), 22),
                                ("winding", 1, "winding_wheel", (0, C["wind_y"]), 24)):
    st = render("stem", crown=crown)
    v = min(vol(st, turn(base[gear], k*360/n/24, c)) for k in range(24))
    report(v < 0.03, f"{name} contrate / stem, crown {crown}: overlap {v:.4f} mm3")
for cp in (2, 3, 4):
    v = vol(render("stem", crown=cp), base["winding_wheel"])
    report(v == 0, f"winding disengaged at crown {cp}")

# ---- collisions ----
meshed = {frozenset(x[:2]) for x in MESH} | {frozenset(("stem", "arbor_set")), frozenset(("stem", "winding_wheel"))}
allowed = meshed | {frozenset(x) for x in (
    ("pawl1", "wheel_m"), ("pawl2", "wheel_h"),              # spring-loaded contact: simulated below
    ("centre_wheel", "wheel_s"),                             # friction clutch, 0.03 interference
    ("steel", "mid_plate"), ("steel", "arbor2"), ("steel", "arbor3"), ("steel", "arbor4"), ("steel", "escape_arbor"),
    ("steel", "platform"), ("bow", "case_band"), ("stem", "knob"))}
for st in STATES:
    P = dict(base)
    for w, a in (("s", 6*st["s"]), ("m", 6*st["m"]), ("h", 30*st["h"])):
        for k in ("wheel_", "dial_"): P[k+w] = turn(base[k+w], a)
    for p in CROWN: P[p] = render(p, crown=st["crown"])
    for p in LEVERS: P[p] = render(p, **(dict(seconds=st["s"]) if p[-1] == "1" else dict(minutes=st["m"])))
    P["feeler"] = render("feeler", tripped="true" if not (st["h"] or st["m"] or st["s"]) else "false")
    bad = [(round(v, 3), a, b) for a, b in itertools.combinations(P, 2) if frozenset((a, b)) not in allowed
           for v in [vol(P[a], P[b])] if v > 0.004]
    for b in sorted(bad, reverse=True): print("      ", *b)
    report(not bad, f"no collisions at {st}")

# ---- zero gate ----
f = render("feeler", tripped="true")
ang = lambda a, w: vol(f, turn(base[w], a)) < 0.004
report(all(ang(0, w) for w in ("wheel_s", "wheel_m", "wheel_h")), "gate lever drops at 0:00:00")
blocked = all(not ang(6*k, w) for w in ("wheel_s", "wheel_m") for k in range(1, 60)) and all(not ang(30*k, "wheel_h") for k in range(1, 12))
report(blocked, "gate lever is held off by any non-zero dial")

# ---- borrow simulation, in 2D sections ----
def section(m, z):
    p = m.section([0, 0, 1], [0, 0, z]).to_2D(to_2D=np.eye(4))[0]
    return unary_union(p.polygons_full)
def borrow(k, wheel, z_wheel, state, step):
    zp = z_wheel + 0.48 + 0.1
    az = C[f"l{k}_az"]; piv = C["lev_r"]*np.array([np.cos(np.radians(az)), np.sin(np.radians(az))])
    w = section(base[wheel], zp)
    # pawl and its pin at the fully dropped pose; find the pose from two renders
    pk, dn = render(f"pawl{k}", **{state: 0}), render(f"pawl{k}", **{state: 59})
    def angle(m): v = m.centroid[:2]-piv; return np.degrees(np.arctan2(v[1], v[0]))
    sweep = (angle(dn)-angle(pk)) * 60/59*1.0
    peak = section(pk, zp)
    # pawl pin: centre of the hole in the pawl
    hole = max(peak.interiors, key=lambda r: r.length); pin = np.mean(np.array(hole.coords)[:-1], axis=0)
    def pose(t, lift):
        q = affinity.rotate(peak, lift, origin=tuple(pin)); return affinity.rotate(q, t, origin=tuple(piv))
    seat = min((l for l in np.arange(-0, 40, 0.5) for s in (1,) if pose(0, -l*s).intersection(w).area < 0.004), default=None)
    seat2 = min((l for l in np.arange(-0, 40, 0.5) if pose(0, l).intersection(w).area < 0.004), default=None)
    # retreat: from dropped to peak with the wheel held; largest lift needed
    away = 1 if seat2 is not None and (seat is None or True) and pose(0, 20).distance(affinity.scale(w, .01, .01)) > pose(0, -20).distance(affinity.scale(w, .01, .01)) else -1
    lifts = []
    for t in np.linspace(sweep, 0, 40):
        lifts.append(next((l for l in np.arange(0, 60, 0.5) if pose(t, away*l).intersection(w).area < 0.004), 99))
    # drive: wheel turns clockwise only as far as the pawl forces it
    th = 0.0; stay = True
    for t in np.linspace(0, sweep, 160):
        q = pose(t, away*lifts[-1])
        while q.intersection(affinity.rotate(w, th, origin=(0, 0))).area > 0.003:
            th -= step/200
            if th < -3*step: stay = False; break
    return sweep, lifts[-1], max(lifts), -th/step
def crest(k, wheel, z_wheel, step):
    """Fraction of a step at which the detent jumper is lifted furthest; past it the spring finishes the step."""
    zp = z_wheel + 0.4; w = section(base[wheel], zp); j = section(base[("jumper_m", "jumper_h")[k-1]], zp)
    pin = np.mean(np.array(max(j.interiors, key=lambda r: r.length).coords)[:-1], axis=0)
    up = 1 if affinity.rotate(j, 5, origin=tuple(pin)).distance(w) > affinity.rotate(j, -5, origin=tuple(pin)).distance(w) else -1
    fr = np.linspace(0, 1, 101); lift = []
    for f in fr:
        ww = affinity.rotate(w, -f*step, origin=(0, 0))
        lift.append(next(l for l in np.arange(0, 20, 0.1) if affinity.rotate(j, up*l, origin=tuple(pin)).intersection(ww).area < 0.004))
    top = max(lift); return max(f for f, l in zip(fr, lift) if l >= top-0.05)
for k, wheel, zw, state, step, nm in ((1, "wheel_m", C["z_m"]+2*C["lt"], "seconds", 6, "seconds->minutes"),
                                      (2, "wheel_h", C["z_h"], "minutes", 30, "minutes->hours")):
    sw, seat, lift, adv = borrow(k, wheel, zw, state, step)
    cr = crest(k, wheel, zw, step)
    report(seat <= 2 and lift < 45 and cr + 0.04 < adv < 1.0,
           f"borrow {nm}: lever {sw:.1f} deg, seated lift {seat}, max click lift {lift}, pushes {adv:.2f} step, detent takes over at {cr:.2f}")

# ---- arithmetic ----
r = C["barrel_n"]/C["a2_pn"]*C["a2_wn"]/C["a3_pn"]*C["a3_wn"]/C["a4_pn"]*C["a4_wn"]/C["cw_n"]
report(abs(r-120) < 1e-9, f"barrel to centre wheel {r:.3f}:1, so 6 barrel turns = {6*r/60:.1f} h at 1 rpm")
esc = C["cw_n"]/C["e_pn"]*C["e_wn"]/C["esc_n"]
report(abs(esc-10) < 1e-9, f"escape wheel {esc:.2f} rpm (15 teeth at 18000 beats/h needs 10)")
print(f"      overall thickness {C['total_h']:.1f} mm")
print(f"\n{len(fails)} failure(s)"); sys.exit(bool(fails))
