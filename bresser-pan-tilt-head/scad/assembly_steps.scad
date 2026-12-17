// Per-step renders for ASSEMBLY.md. Reuses pan_tilt.scad unchanged.
//   openscad -D 'part="none"' -D tilt_view=0 -D pan_view=0 -D 'step=5' -o out.png scad/assembly_steps.scad
// Parts added in the current step are orange; earlier parts keep their normal colours.
// Render with -D 'part="none"' -D tilt_view=0 -D pan_view=0 (see tools/build_steps.sh)
include <pan_tilt.scad>
step = 9;
ghost = false;   // true: draw the gear plate see-through (close-up of the screws under it)

function c(n, normal) = (step == n) ? "darkorange" : normal;
module new(n, normal) { color(c(n, normal)) children(); }

module susan_plate() {
  difference() {
    translate([-susan_size/2,-susan_size/2,0]) cube([susan_size,susan_size,susan_t]);
    translate([0,0,-1]) cylinder(d=60,h=10);
    for (a=[45:90:359]) rotate(a) translate([hole_r,0,-1]) { cylinder(d=susan_hole_d, h=susan_t+2, $fn=24);                       // bottom-plate hole
      translate([0,0,1.6]) cylinder(d=9, h=susan_t, $fn=32); }               // open space above it (schematic)
  }
}
module pan_motor() { rotate(pm_ang) translate([pan_cd,0,pan_pad_top()+m_body_h]) motor_dummy(); }
module pinion_placed() { rotate(pm_ang) translate([pan_cd,0,zp0]) rotate(180/pin_teeth) pinion(); }

module cable(pts) {
  for (i=[0:len(pts)-2]) hull() { translate(pts[i]) sphere(d=5,$fn=12); translate(pts[i+1]) sphere(d=5,$fn=12); }
}


// ---------- hardware (schematic: no threads; sizes from the BOM) ----------
// screw(): origin = underside of head, shank along +z, head along -z
module screw(len, hd=5.6, hh=2.4, d=3) { cylinder(d=d, h=len, $fn=16); translate([0,0,-hh]) cylinder(d=hd, h=hh, $fn=20); }
module washer(d=7, h=0.5, id=3.2) { difference() { cylinder(d=d, h=h, $fn=24); translate([0,0,-1]) cylinder(d=id, h=h+2, $fn=16); } }
module hexnut(af=5.5, h=2.4, id=3) { difference() { cylinder(d=af/cos(30), h=h, $fn=6); translate([0,0,-1]) cylinder(d=id, h=h+2, $fn=16); } }
module hw(n) { color(c(n,"lightsteelblue")) children(); }
module brg608() { difference() { cylinder(d=22, h=7, $fn=48); translate([0,0,-1]) cylinder(d=8, h=9, $fn=24); }
                  color("silver") difference() { cylinder(d=12, h=7.2, $fn=32); translate([0,0,-1]) cylinder(d=8, h=9, $fn=24); } }

// 1  tripod nut
module hw_nut() { hw(1) translate([0,0,-base_h+wall+8-5.5]) hexnut(af=11.1, h=5.5, id=6.4); }
// 2  pan motor tab screws (M3x10 into the standoffs)
module hw_pan_motor() { hw(2) rotate(pm_ang) translate([pan_cd+m_shaft_off,0,pan_pad_top()+m_body_h])
    for (s=[-1,1]) translate([0,s*m_tab_span/2,0]) rotate([180,0,0]) screw(10); }
// 3  susan top plate -> gear plate (from below)
module hw_susan_top() { hw(3) for (a=[0:90:359]) rotate(a) translate([hole_r,0,zp0-1.5]) { screw(8); translate([0,0,-1.9]) washer(d=7,h=0.5); } }
// 4  susan bottom plate -> base posts (down through access holes)
module hw_susan_bot() { hw(4) for (a=[45:90:359]) rotate(a) translate([hole_r,0,1.6+0.5]) rotate([180,0,0]) { screw(10); translate([0,0,-0.5]) washer(d=7,h=0.5); } }
// 5  608 bearings, arm / bracket / post screws
module hw_fork() {
  color(c(5,"darkgray")) for (s=[-1,1]) translate([0,s>0?arm_in+arm_t-brg_t-0.4:-(arm_in+arm_t)+0.4,za]) rotate([-90,0,0]) brg608();
  hw(5) {
    for (p=arm_screws()) translate([p[0],p[1],zp+5]) rotate([180,0,0]) screw(10);   // head on the foot
    for (p=bracket_screws()) translate([p[0],p[1],zp+4]) rotate([180,0,0]) screw(10);
    for (p=post_screws())    translate([p[0],p[1],zp+4]) rotate([180,0,0]) screw(10);
  }
}
// 6  tilt motor to bracket: M3x8 from the motor side, nut behind the bracket
module hw_tilt_motor() { hw(6) translate([brk_x,worm_y,worm_z]) rotate([0,90,0]) rotate(m_rot)
    for (s=[-1,1]) translate([m_shaft_off,s*m_tab_span/2,-1]) rotate([180,0,0]) {
      screw(8); translate([0,0,-4]) hexnut(h=2.4); } }
// 7  sector bolts (M3x20 + nut), M8 washers + nyloc nuts
module hw_cradle() {
  hw(7) {
    for (x=[-10,10]) translate([x,-(cheek_in+cheek_t),za]) rotate([90,0,0]) { screw(20); translate([0,0,28-0]) hexnut(h=2.4); }
    for (s=[-1,1]) translate([0,s*(arm_in+arm_t),za]) rotate([s>0?-90:90,0,0]) {
      washer(d=16,h=1.6,id=8.4);
      translate([0,0,1.6]) { hexnut(af=13,h=8,id=8); translate([0,0,8]) cylinder(d=11.5,h=2.4,$fn=24); }
    }
  }
}
// 8  1/4" camera screw + washer through the saddle slot (head below the saddle)
module hw_camera() { hw(8) translate([0,0,za+saddle_z]) {
    translate([0,0,-1]) washer(d=15,h=1,id=6.8);
    translate([0,0,-5]) cylinder(d=11,h=4,$fn=24);                 // head
    cylinder(d=6.3,h=saddle_t+12.7-4,$fn=20); } }

module scene() {
  if (step == 1) { new(1,"lightgray") base(); hw_nut(); }
  if (step == 2) { color("lightgray") base(); new(2,"gold") pan_motor(); new(2,"seagreen") pinion_placed(); hw_nut(); hw_pan_motor(); }
  if (step == 3) rotate([180,0,0]) translate([0,0,-zp]) {   // upside down, as you work on it
      color("mediumaquamarine") gear_plate();
      new(3,"silver") susan_plate();
      hw_susan_top();
  }
  if (step >= 4) {
    color("lightgray") base(); color("gold") pan_motor(); color("seagreen") pinion_placed();
    hw_nut(); hw_pan_motor(); hw_susan_top(); hw_susan_bot();
    new(4,"silver") susan_plate();
    if (ghost) color("mediumaquamarine",0.25) gear_plate(); else new(4,"mediumaquamarine") gear_plate();
  }
  if (step >= 5) {
    hw_fork();
    new(5,"teal") { arm(); mirror([0,1,0]) arm(); tilt_bracket(); worm_post(); }
  }
  if (step >= 6) { new(6,"seagreen") worm_part(); new(6,"gold") tilt_motor_placed(); hw_tilt_motor(); }
  if (step >= 7) {
    new(7,"teal") cradle();
    new(7,"mediumseagreen") sector();
    new(7,"silver") translate([0,-65,za]) rotate([-90,0,0]) cylinder(d=8, h=130);
  }
  if (step >= 7) hw_cradle();
  if (step >= 8) hw_camera();
  if (step >= 8) new(8,"dimgray") scope_dummy();
  if (step == 9) color("darkorange") cable([[75,-40,za+saddle_z+saddle_t+38],[0,-40,za+saddle_z+saddle_t+10],[0,-40,za],[0,-30,zp+10],[0,0,zp],[0,0,-base_h+wall+10]]);
}
scene();
