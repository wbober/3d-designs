// Per-step renders for ASSEMBLY.md. Reuses pan_tilt.scad unchanged.
//   openscad -D 'part="none"' -D tilt_view=0 -D pan_view=0 -D 'step=5' -o out.png scad/assembly_steps.scad
// Parts added in the current step are orange; earlier parts keep their normal colours.
// Render with -D 'part="none"' -D tilt_view=0 -D pan_view=0 (see tools/build_steps.sh)
include <pan_tilt.scad>
step = 9;

function c(n, normal) = (step == n) ? "darkorange" : normal;
module new(n, normal) { color(c(n, normal)) children(); }

module susan_plate() {
  difference() {
    translate([-susan_size/2,-susan_size/2,0]) cube([susan_size,susan_size,susan_t]);
    translate([0,0,-1]) cylinder(d=60,h=10);
  }
}
module pan_motor() { rotate(pm_ang) translate([pan_cd,0,pan_pad_top()+m_body_h]) motor_dummy(); }
module pinion_placed() { rotate(pm_ang) translate([pan_cd,0,zp0]) rotate(180/pin_teeth) pinion(); }

module cable(pts) {
  for (i=[0:len(pts)-2]) hull() { translate(pts[i]) sphere(d=5,$fn=12); translate(pts[i+1]) sphere(d=5,$fn=12); }
}

module scene() {
  if (step == 1) new(1,"lightgray") base();
  if (step == 2) { color("lightgray") base(); new(2,"gold") pan_motor(); new(2,"seagreen") pinion_placed(); }
  if (step == 3) rotate([180,0,0]) translate([0,0,-zp]) {   // upside down, as you work on it
      color("mediumaquamarine") gear_plate();
      new(3,"silver") susan_plate();
  }
  if (step >= 4) {
    color("lightgray") base(); color("gold") pan_motor(); color("seagreen") pinion_placed();
    new(4,"silver") susan_plate();
    new(4,"mediumaquamarine") gear_plate();
  }
  if (step >= 5) {
    new(5,"teal") { arm(); mirror([0,1,0]) arm(); tilt_bracket(); worm_post(); }
  }
  if (step >= 6) { new(6,"seagreen") worm_part(); new(6,"gold") tilt_motor_placed(); }
  if (step >= 7) {
    new(7,"teal") cradle();
    new(7,"mediumseagreen") sector();
    new(7,"silver") translate([0,-56,za]) rotate([-90,0,0]) cylinder(d=8, h=112);
  }
  if (step >= 8) new(8,"dimgray") scope_dummy();
  if (step == 9) color("darkorange") cable([[75,-40,za+saddle_z+saddle_t+38],[0,-40,za+saddle_z+saddle_t+10],[0,-40,za],[0,-30,zp+10],[0,0,zp],[0,0,-base_h+wall+10]]);
}
scene();
