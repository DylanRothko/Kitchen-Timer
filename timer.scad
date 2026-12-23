// Pocket-watch kitchen timer. OpenSCAD 2021.01 or newer.
// Customizer: choose a part, a crown position and a dial reading.
/* [What to show] */
part = "assembly"; // [assembly, movement, counter, crown, all_train, mid_plate, dial_plate, back_plate, wheel_s, wheel_m, wheel_h, dial_s, dial_m, dial_h, lever1, lever2, pawl1, pawl2, jumper_m, jumper_h, feeler, stem, knob, arbor_set, slide_gear, winding_wheel, bell_crank, barrel, barrel_lid, barrel_arbor, arbor2, arbor3, arbor4, centre_wheel, escape_arbor, platform, steel, springs, case_band, neck_cap, stem_saddle, pin_cap, washer, bezel, case_back, crystal, button, bow]
print_pose = false;
/* [State] */
crown = 1; // [1:Wind and run, 2:Seconds, 3:Minutes, 4:Hours]
hours = 1;   // [0:11]
minutes = 15; // [0:59]
seconds = 30; // [0:59]
tripped = false;
/* [Hidden] */
include <src/config.scad>
use <src/gears.scad>
use <src/counter.scad>
use <src/crown.scad>
use <src/layout.scad>

module p(n) {
    if (n=="wheel_s") rotate(th_s(seconds)) count_wheel("s");
    if (n=="wheel_m") rotate(th_m(minutes)) count_wheel("m");
    if (n=="wheel_h") rotate(th_h(hours)) count_wheel("h");
    if (n=="dial_s") translate([0,0,z_ds]) rotate(th_s(seconds)) dial_face("s");
    if (n=="dial_m") translate([0,0,z_dm]) rotate(th_m(minutes)) dial_face("m");
    if (n=="dial_h") translate([0,0,z_dh]) rotate(th_h(hours)) dial_face("h");
    if (n=="lever1") place_lever(1, th_s(seconds)) lever(1);
    if (n=="lever2") place_lever(2, th_m(minutes)) lever(2);
    if (n=="pawl1") place_lever(1, th_s(seconds)) pawl(1);
    if (n=="pawl2") place_lever(2, th_m(minutes)) pawl(2);
    if (n=="jumper_m") jumper(1);
    if (n=="jumper_h") jumper(2);
    if (n=="feeler") place_feeler(tripped) feeler();
    if (n=="stem") translate([0,crown_pull(crown),0]) stem();
    if (n=="knob") translate([0,crown_pull(crown),0]) crown_knob();
    if (n=="arbor_set") setting_arbor();
    if (n=="slide_gear") translate([0,sl_y,slide_z[crown-1]]) slide_gear();
    if (n=="winding_wheel") winding_wheel();
    if (n=="bell_crank") translate([0,crank_y,crank_z]) rotate([-crank_a(crown),0,0]) bell_crank();
    if (n=="barrel") barrel();
    if (n=="barrel_lid") barrel_lid();
    if (n=="barrel_arbor") barrel_arbor();
    if (n=="arbor2") arbor2();
    if (n=="arbor3") arbor3();
    if (n=="arbor4") arbor4();
    if (n=="centre_wheel") centre_wheel();
    if (n=="escape_arbor") escape_arbor();
    if (n=="platform") platform();
    if (n=="steel") steel();
    if (n=="springs") wires(th_s(seconds), th_m(minutes), tripped);
    if (n=="mid_plate") mid_plate();
    if (n=="dial_plate") dial_plate();
    if (n=="back_plate") back_plate();
    if (n=="case_band") case_band();
    if (n=="neck_cap") neck_cap();
    if (n=="stem_saddle") stem_saddle();
    if (n=="pin_cap") pin_cap();
    if (n=="washer") washer();
    if (n=="bezel") bezel();
    if (n=="case_back") case_back();
    if (n=="crystal") crystal();
    if (n=="button") button();
    if (n=="bow") bow();
}
module dial_face(w) dial(w);
module show(list) for (e=list) color(e[1], len(e)>2 ? e[2] : 1) p(e[0]);

g_counter = [["wheel_h","seagreen"],["wheel_m","steelblue"],["wheel_s","indianred"],["lever1","orange"],["lever2","gold"],
    ["pawl1","black"],["pawl2","black"],["jumper_m","plum"],["jumper_h","violet"],["feeler","white"],["springs","black"],["washer","dimgray"]];
g_crown = [["stem","silver"],["knob","goldenrod"],["arbor_set","slategray"],["slide_gear","orangered"],["winding_wheel","olive"],["stem_saddle","dimgray"],["pin_cap","dimgray"],["bell_crank","tomato"]];
g_train = [["barrel","goldenrod"],["barrel_lid","khaki"],["barrel_arbor","gray"],["arbor2","peru"],["arbor3","tan"],["arbor4","sandybrown"],
    ["centre_wheel","turquoise"],["escape_arbor","salmon"],["platform","lightsteelblue"],["steel","silver"]];
g_dials = [["dial_s","ivory"],["dial_m","wheat"],["dial_h","burlywood"]];
g_plates = [["mid_plate","gray",0.5],["back_plate","gray",0.5]];
g_case = [["neck_cap","darkgoldenrod"],["case_band","darkgoldenrod"],["bezel","goldenrod"],["case_back","goldenrod"],["button","firebrick"],["bow","goldenrod"]];

if (print_pose) p(part);
else if (part=="assembly") { show(g_dials); show(g_case); show([["knob","goldenrod"],["stem","silver"]]); }
else if (part=="movement") { show(g_counter); show(g_crown); show(g_train); show(g_plates); }
else if (part=="counter") { show(g_counter); show([["slide_gear","orangered"],["arbor_set","slategray"]]); }
else if (part=="crown") { show(g_crown); show([["wheel_h","seagreen"],["wheel_m","steelblue"],["wheel_s","indianred"]]); }
else if (part=="all_train") show(g_train);
else p(part);
