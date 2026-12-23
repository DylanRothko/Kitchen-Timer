# Hand test: dials and crown

Tests the countdown and the four-position crown by hand. No mainspring, escapement or bell needed.
Print `coupon.scad` first and put the results into `src/config.scad` (`clr_run`, `clr_slide`, `backlash`).

**Print:** `./export.sh kit` (27 parts). STLs are in assembled position; orient them in PreForm.

**Buy:** steel pin 1.5, 2.0 and 0.8 mm, music wire 0.2 and 0.5 mm, six M2 screws, a drop of glue. See `BOM.md`.

## Assembly

The order comes from the model and has not been tried. Dry-fit before gluing anything.

1. Mid plate: fit the 2.0 mm centre post and the 1.5 mm lever, detent and winding pins.
2. From below: winding wheel, then `pin_cap` glued on its pin. Setting arbor, then the stem, then glue `stem_saddle` under it.
3. From above: slide gear on the square arbor, then the bell crank so its short pins enter the grooves on the gear and the stem. Fit its 1.5 mm pivot.
4. Fit the pawls to their levers with 0.8 mm pins, and the pawl wires through the lever hubs.
5. Hours detent, then lever 2 swung outwards, then the hours wheel. Swing lever 2 in.
6. Minutes detent and `washer`, then the minutes wheel, then lever 1 and the gate lever swung outwards, then the seconds wheel. Swing both in.
7. Push the five 0.2 mm wires through their posts so they press each lever towards the centre. Glue at the post.
8. Centre wheel on the seconds tube, dial plate, six screws, then the dials with every flat aligned and all reading 0.
9. Slide it into the case band from the back, fit `neck_cap`, push in the two 0.5 mm wires, glue on the crown.

## What to try

| Test | Expect |
|---|---|
| Pull the crown through its positions | four clear stops; only one dial turns at each of the last three |
| Seconds, turned down through 0 | minutes drop by exactly 1 |
| Minutes, turned down through 0 | hours drop by exactly 1 |
| Turn minutes and hours up | clicks past, no jamming |
| All three at 0 | the gate lever drops into the notches; the crown can still turn a dial out of them |
| 1:00:00, then seconds down by one | 0:59:59 |

Please note anything that sticks, skips or lands between numbers, and which dial it was.
