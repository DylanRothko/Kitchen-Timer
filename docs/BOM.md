# Bought parts

Listings were read from search results in December 2026, not from the shop pages. Confirm price and size before ordering.

| Part | Qty | Specification | Source | Status |
|---|---|---|---|---|
| Platform escapement | 1 | H S Walsh CP136, 18 x 28 mm, 11 jewels, 8-leaf pinion module 0.25, pinion 9.5 mm from plate edge | [H S Walsh](https://www.hswalsh.com/product/platform-escapement-18mm-x-28mm-cp136), listed at GBP 219.95 to 232.95 | confirm the points below |
| Mainspring | 1 | hole end, 8.0 x 0.30 x 1219 mm | [Timesavers](https://timesavers.com/c-325731-clock-repair-replacement-parts-mainsprings-arbors-barrels-hole-end-mainsprings.html) item 33475, about USD 7 | **do not order yet**: the printed winding gears cannot take its torque. Fits the 31 mm barrel with about 10 turns, 6 needed |
| Steel pin 1.5 mm | about 200 mm | lever, crank and arbor 2/3 pins | any | cut to length |
| Steel pin 1.0 mm | about 60 mm | arbor 4 and escape-drive arbor | any | cut to length |
| Steel pin 2.0 mm | 1 x 17 mm | centre post | any | |
| Pin 0.8 mm | 2 x 2 mm | pawl pivots | any | |
| Music wire 0.2 mm | 1 coil | 5 lever and detent springs, 2 pawl springs | any | hand test |
| Music wire 0.5 mm | 1 length | 2 x 20 mm, crown detent; also pins the neck cap | any | hand test |
| Screws M2 | 9 | 6 dial plate, 3 back plate | any | platform screws not included |
| Crystal | 1 | clear acrylic disc, 70.6 x 1.5 mm | laser-cut | |
| Alarm spring, bell or gong | 1 | | | not chosen yet |

## Confirm with the seller before buying CP136

1. Escape wheel has 15 teeth and runs at 18,000 beats per hour. The train is built around 10 rpm.
2. Which edge the 9.5 mm is measured from. The model assumes a short edge, with the pinion on the centre line.
3. Which way the escape wheel must turn, seen from the pinion side.
4. Height of the balance side. The model assumes 10 mm.

If a different platform is used, change `plat_*`, `esc_m` and `esc_n` in `src/config.scad` and run `tests/check.py`.
