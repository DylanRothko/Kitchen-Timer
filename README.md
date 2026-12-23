# Kitchen Timer

A mechanical countdown timer in a pocket-watch case: 76.2 mm (3.0 in) across, about 36 mm thick, up to 11:59:59.
OpenSCAD 2021.01 or newer. Designed for resin printing (Formlabs Form Studio 1, 35 um pixel) plus bought steel parts.

## Use

| Crown | Does |
|---|---|
| Fully in | winds; the timer runs |
| 1st click | sets seconds |
| 2nd click | sets minutes |
| 3rd click | sets hours |

Set seconds first, then minutes, then hours. Turning a dial down past 0 borrows one from the next dial; the order corrects that.
Turning seconds or minutes up past 59 is blocked: do not force it.

## How it works

- **Counter.** Three stacked wheels, each free to be set. The seconds wheel carries a snail cam that slowly lifts a
  lever for a minute. Just after zero the lever drops off the cam and pushes minutes back by one. Minutes do the same to hours.
  The energy is collected over the whole turn, so the borrow needs very little torque.
- **Zero gate.** Each wheel has one notch. A three-fingered lever can only drop when all three are at zero.
- **Crown.** The stem tilts a bell crank that slides one gear up or down to the seconds, minutes or hours wheel.
- **Train.** Barrel 72/12, 75/12, 64/10, 30/60: 120 turns of the 1 rpm centre wheel per barrel turn, so 12 h takes 6 barrel turns.
  The centre wheel grips the seconds wheel by friction, so seconds can be set without turning the train.

## Files

- `timer.scad`: open this. Pick a part, crown position and reading in the Customizer
- `coupon.scad`: tolerance test, print first
- `src/config.scad`: all shared dimensions; `src/counter.scad`, `crown.scad`, `layout.scad`, `gears.scad`: the parts
- `export.sh [part ...]`: writes STL files to `build/`, in assembled position (orient them in PreForm)
- `tests/check.py`: collision, meshing, borrow and zero-gate checks (`pip install trimesh manifold3d shapely scipy networkx rtree`)
- `docs/BOM.md`: bought parts
- `docs/HAND_TEST.md`: first test print, no mainspring or escapement needed

## Status

Checked in software only. Nothing has been printed yet.

| Area | State |
|---|---|
| Counter, zero gate, crown selector | modelled with springs and supports, and checked; ready for the hand test |
| Going train, barrel | modelled, meshing and space checked; tooth strength and creep not tested |
| **Winding gears** | **too weak in resin**: about 130 to 230 MPa at the crown pinion with the listed mainspring. Needs a redesign (metal pinion, more reduction or a weaker spring) before a mainspring goes in |
| Escapement | envelope and pinion from published CP136 figures; mounting holes and balance height need the real part |
| Case, bezel, back, bow, button | first version; the button reaches the gate lever but has no return spring yet |
| **Not designed yet** | alarm (spring, hammer, bell), stopping the balance when the crown is out, winding click, mainspring hooks |
