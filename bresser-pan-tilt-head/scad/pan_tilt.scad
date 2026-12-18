// Bresser 20-60 pan-tilt head — parametric, Pi Zero driven (2x 28BYJ-48)
// Requires BOSL2: https://github.com/BelfrySCAD/BOSL2 (put it in your OpenSCAD library folder)
// Render one part (from the project folder):  openscad -D 'part="base"' -o stl/base.stl scad/pan_tilt.scad
// All parts:  tools/build_stl.sh
// part = assembly | base | gear_plate | pinion | arm | cradle | sector | worm
//        | tilt_bracket | worm_post | spacer | axle_tube | plate_check

include <BOSL2/std.scad>
include <BOSL2/gears.scad>

part = "assembly";
tilt_view = 15;     // assembly preview only
pan_view  = 20;     // assembly preview only

$fn = 64;
eps = 0.01;

pi_in_base = false;      // true = Pi Zero standoffs in the base (default: Pi sits on the scope)

// ---------- MEASURE THESE ON YOUR PARTS ----------
susan_size      = 94;    // lazy-susan plate width (measured)
susan_t         = 8;     // total lazy-susan thickness
susan_hole_edge = 86.4;  // hole spacing on ONE plate, measured across the OUTER edges of the holes (measured)
susan_hole_d    = 4;     // hole diameter on the plate (measured)
susan_hole_sq   = susan_hole_edge - susan_hole_d;   // centre-to-centre spacing
susan_slot      = 1.5;   // radial slot length on each pilot hole to absorb measuring error
susan_screw_d   = 2.6;   // pilot for M3 self-tapping (or 3.2 for wood screws)
// ---------------------------------------------------

// 28BYJ-48
m_body_d   = 28.2;
m_body_h   = 19;
m_shaft_off = 8;        // shaft offset from body centre
m_tab_span = 35;        // tab hole spacing
m_tab_hole = 4.2;
m_boss_d   = 9.5;
shaft_d    = 5.1;       // D-shaft, double flat
shaft_flat = 3.1;

// gears
pan_mod   = 2;   ring_teeth = 76;  pin_teeth = 10;
pin_shift = auto_profile_shift(pin_teeth);
pan_cd    = gear_dist(mod=pan_mod, teeth1=ring_teeth, teeth2=pin_teeth,
                      profile_shift1=0, profile_shift2=pin_shift);
tilt_mod  = 1;   wheel_teeth = 60; worm_d = 12;
tilt_cd   = worm_dist(mod=tilt_mod, d=worm_d, starts=1, teeth=wheel_teeth);
backlash  = 0.15;

// layout (z = 0 is base top / lazy-susan seat)
base_h   = 30;   base_r = 75;  wall = 3;
gp_t     = 8;    zp0 = susan_t;  zp = susan_t + gp_t;   // gear plate bottom/top
za       = 90;   // tilt axle height
arm_in   = 42;   arm_t = 12;  arm_w = 24;  arm_top_r = 16;
brg_d    = 22.15; brg_t = 7;
cheek_in = 28;   cheek_t = 8;              // cradle cheeks at |y| = 28..36
sector_y = -cheek_in + 3;   // 6 mm wheel sector against inner face of -y cheek (y -28..-22)
worm_z   = za - tilt_cd;
worm_y   = sector_y;
brk_x    = -32;  brk_t = 3;                // tilt bracket face (motor on -x side)
post_x   = 13;
saddle_l = 110;  saddle_t = 8;  saddle_z = 12;   // saddle underside above axle
hole_r   = susan_hole_sq / sqrt(2);

module dshaft(h) { intersection() { cylinder(d=shaft_d, h=h); cube([shaft_flat, 10, 2*h+1], center=true); } }
module m3_cb(h=20) { cylinder(d=3.4, h=h); }   // M3 clearance
module pilot_slot(h) { hull() for (dx=[-susan_slot/2, susan_slot/2]) translate([dx,0,0]) cylinder(d=susan_screw_d, h=h, $fn=24); }

// 28BYJ-48 dummy, origin at shaft axis on mounting face, shaft along +Z
module motor_dummy() {
  color("orange") {
    translate([m_shaft_off,0,-m_body_h]) cylinder(d=m_body_d, h=m_body_h);
    translate([m_shaft_off,0,-1]) linear_extrude(1) hull() for (s=[-1,1]) translate([0,s*m_tab_span/2]) circle(d=7);
    cylinder(d=m_boss_d, h=1.5);
    dshaft(10.5);
    translate([m_shaft_off+12,-8.5,-m_body_h+2]) cube([7,17,15]);
  }
}
// motor mount pattern (in the mounting plane, origin at shaft)
module motor_holes(h) {
  for (s=[-1,1]) translate([m_shaft_off, s*m_tab_span/2, 0]) cylinder(d=2.6, h=h);
}

// ================= BASE (fixed, sits on tripod) =================
pm_ang = 180;                                   // pan motor direction
module base() {
  pad_top = pan_pad_top();
  difference() {
    union() {
      translate([0,0,-base_h]) cylinder(r=base_r, h=base_h);
      // motor wing
      rotate(pm_ang) hull() {
        translate([base_r-15,-26,-base_h]) cube([1,52,pad_top+base_h]);
        translate([pan_cd+m_shaft_off,0,-base_h]) cylinder(r=26, h=pad_top+base_h);
      }
    }
    // cavity
    translate([0,0,-base_h+wall]) difference() {
      cylinder(r=base_r-wall-6, h=base_h);
      for (a=[45:90:359]) rotate(a) translate([hole_r,0,0]) cylinder(d=12, h=base_h);
      cylinder(d=20, h=8);                     // tripod nut boss
    }
    // lazy-susan bottom plate screws
    for (a=[45:90:359]) rotate(a) translate([hole_r,0,-14]) pilot_slot(15);
    // tripod 1/4"-20 nut (11.1 AF), dropped into the boss from inside the cavity
    translate([0,0,-base_h-eps]) cylinder(d=6.6, h=20);
    translate([0,0,-base_h+wall+8-6]) cylinder(d=11.4/cos(30), h=7, $fn=6);
    // motor pocket clearance: shaft/pinion area above pad not needed; wire hole into cavity
    rotate(pm_ang) translate([base_r-20,0,-base_h+wall+6]) rotate([0,90,0]) cylinder(d=10, h=30);
    // motor screw holes in pad
    // power cable notch (+x)
    translate([base_r-10,-5,-base_h+wall+2]) cube([20,10,8]);
    // Pi Zero standoff holes (M2.5 pilot)
    if (pi_in_base) for (x=[-29,29], y=[14.5,37.5]) translate([x,y,-base_h+0.8]) cylinder(d=2.2, h=12);
  }
  // motor standoffs (tabs sit at pad_top + m_body_h - 1)
  rotate(pm_ang) translate([pan_cd,0,pad_top])
    for (s=[-1,1]) translate([m_shaft_off, s*m_tab_span/2, 0]) difference() {
      cylinder(d=6.4, h=m_body_h-1); cylinder(d=2.5, h=m_body_h);
    }
  // Pi Zero standoffs
  if (pi_in_base) for (x=[-29,29], y=[14.5,37.5]) translate([x,y,-base_h+wall-eps]) difference() {
    cylinder(d=5.5, h=4); cylinder(d=2.2, h=5);
  }
}
function pan_pad_top() = zp0 - 2 - m_body_h;   // motor top 2 mm below gear plate -> pinion on shaft lines up

// ================= GEAR PLATE (rotates on lazy susan) =================
module gear_plate() {
  difference() {
    translate([0,0,zp0]) spur_gear(mod=pan_mod, teeth=ring_teeth, thickness=gp_t,
                                   backlash=backlash, anchor=BOTTOM);
    translate([0,0,zp0-eps]) cylinder(d=20, h=gp_t+1);                   // cable hole
    for (a=[0:90:359]) rotate(a) translate([hole_r,0,zp0-eps]) pilot_slot(gp_t-2); // susan top plate
    for (a=[45:90:359]) rotate(a) translate([hole_r,0,zp0-eps]) cylinder(d=10, h=gp_t+1);          // access holes
    for (p=arm_screws()) translate([p[0],p[1],zp-6]) cylinder(d=2.6, h=7);
    for (p=bracket_screws()) translate([p[0],p[1],zp-6]) cylinder(d=2.6, h=7);
    for (p=post_screws()) translate([p[0],p[1],zp-6]) cylinder(d=2.6, h=7);
    // lightening
    for (a=[30,150,330]) rotate(a) translate([45,0,zp0-eps]) cylinder(d=18, h=gp_t+1);
  }
}
function arm_screws() = [for (s=[-1,1], x=[-16,16]) [x, s*(arm_in+arm_t+6)]];
function bracket_screws() = [[brk_x+9, -30], [brk_x+9, -8]];
function post_screws() = [[post_x+9, worm_y]];

// ================= PAN PINION =================
module pinion() {
  difference() {
    spur_gear(mod=pan_mod, teeth=pin_teeth, thickness=gp_t, profile_shift=pin_shift,
              backlash=backlash, anchor=BOTTOM);
    translate([0,0,-eps]) dshaft(gp_t+1);
  }
}

// ================= FORK ARM (print 2, lying flat) =================
// local: built at +y side; mirror for -y
module arm() {
  h = za - zp;
  difference() {
    union() {
      translate([0,arm_in,zp]) rotate([-90,0,0]) linear_extrude(arm_t) hull() {
        translate([-arm_w,-1]) square([2*arm_w, 1]);
        translate([0,-h]) circle(r=arm_top_r);
      }
      translate([-arm_w, arm_in, zp]) cube([2*arm_w, arm_t+12, 5]);          // foot
      for (x=[-arm_w, arm_w-4]) translate([x, arm_in, zp])                   // gussets
        hull() { cube([4, arm_t+12, 5]); cube([4, arm_t, 30]); }
    }
    translate([0, arm_in+arm_t-brg_t, za]) rotate([-90,0,0]) cylinder(d=brg_d, h=brg_t+1);
    translate([0, arm_in-eps, za]) rotate([-90,0,0]) cylinder(d=15, h=arm_t);
    for (p=arm_screws()) if (p[1]>0) translate([p[0],p[1],zp-1]) m3_cb();
  }
}

// ================= CRADLE / SADDLE (print upside down) =================
module cradle() {
  difference() {
    union() {
      translate([-saddle_l/2, -(cheek_in+cheek_t), za+saddle_z]) cube([saddle_l, 2*(cheek_in+cheek_t), saddle_t]);
      for (s=[-1,1]) translate([0, s>0 ? cheek_in : -cheek_in-cheek_t, za]) rotate([-90,0,0])
        linear_extrude(cheek_t) hull() {
          circle(r=16);
          translate([-22,-saddle_z-1]) square([44,1]);
        }
    }
    translate([0,-60,za]) rotate([-90,0,0]) cylinder(d=8.4, h=120);              // axle
    hull() for (x=[-35,35]) translate([x,0,za]) cylinder(d=6.6, h=40);            // 1/4" balance slot
    for (x=[-10,10]) translate([x,-60,za]) rotate([-90,0,0]) cylinder(d=3.4, h=40); // sector bolts
  }
}

// ================= WORM WHEEL SECTOR (print flat) =================
hub_cut = saddle_z - 1;   // hub flat 1 mm below the saddle underside (r16 hub would reach +16 and hit the saddle)
module sector() {
  difference() {
    translate([0,sector_y,za]) rotate([90,0,0]) intersection() {
      union() {
        worm_gear(mod=tilt_mod, teeth=wheel_teeth, worm_diam=worm_d, worm_starts=1, backlash=backlash);
        cylinder(r=16, h=6, center=true);
      }
      union() {
        rotate(-90) linear_extrude(10, center=true) polygon([[0,0], for (a=[-42:6:42]) 40*[cos(a),sin(a)]]);
        cylinder(r=16, h=10, center=true);
      }
      // hub cut flat at hub_cut above the axle so it clears the saddle underside (saddle_z = 12)
      translate([-50, -50, -10]) cube([100, 50 + hub_cut, 20]);
    }
    translate([0,-60,za]) rotate([-90,0,0]) cylinder(d=8.4, h=120);
    for (x=[-10,10]) translate([x,-60,za]) rotate([-90,0,0]) cylinder(d=3.4, h=120);
  }
}

// ================= WORM (on tilt motor shaft) =================
module worm_part() {
  x0 = brk_x + brk_t + 0.5;    // hub starts just past the bracket
  translate([0,worm_y,worm_z]) rotate([0,90,0]) {
    difference() {
      union() {
        worm(mod=tilt_mod, d=worm_d, l=20, starts=1, backlash=backlash);
        translate([0,0,x0]) cylinder(d=10, h=-x0-10+eps);
        translate([0,0,10-eps]) cylinder(d=5, h=post_x-10+5);                  // tip pin
      }
      translate([0,0,x0-eps]) dshaft(6.5);
    }
  }
}

// ================= TILT MOTOR BRACKET =================
// motor is rotated 45 deg about its shaft (body offset down + inboard) so the bracket clears the fork arm
m_rot = 45;
brk_y0 = -37; brk_y1 = -1; brk_top = 66;
module tilt_bracket() {
  difference() {
    union() {
      translate([brk_x, brk_y0, zp]) cube([brk_t, brk_y1-brk_y0, brk_top-zp]);
      translate([brk_x, brk_y0, zp]) cube([16, brk_y1-brk_y0, 4]);
      for (y=[brk_y0, brk_y1-3]) translate([brk_x, y, zp]) hull() { cube([brk_t,3,28]); cube([15,3,4]); }
    }
    translate([brk_x-eps, worm_y, worm_z]) rotate([0,90,0]) cylinder(d=10.5, h=brk_t+1);
    translate([brk_x-eps, worm_y, worm_z]) rotate([0,90,0]) rotate(m_rot)
      for (s=[-1,1]) translate([m_shaft_off, s*m_tab_span/2, 0]) cylinder(d=2.6, h=brk_t+1);
    for (p=bracket_screws()) translate([p[0],p[1],zp-1]) m3_cb();
  }
}
module tilt_motor_placed() {
  translate([brk_x, worm_y, worm_z]) rotate([0,90,0]) rotate(m_rot) motor_dummy();
}

// ================= WORM TIP POST =================
module worm_post() {
  difference() {
    union() {
      translate([post_x, worm_y-7, zp]) cube([5, 14, worm_z+6-zp]);
      translate([post_x, worm_y-7, zp]) cube([14, 14, 4]);
    }
    translate([post_x-eps, worm_y, worm_z]) rotate([0,90,0]) cylinder(d=5.5, h=6);
    for (p=post_screws()) translate([p[0],p[1],zp-1]) m3_cb();
  }
}

// ================= SPACERS =================
spacer_len = (arm_in + arm_t - brg_t) - (cheek_in + cheek_t);   // bearing inner face -> cheek
module spacer()    { difference() { cylinder(d=12, h=spacer_len); translate([0,0,-1]) cylinder(d=8.4, h=spacer_len+2); } }
module axle_tube() { l = 2*cheek_in - 6; difference() { cylinder(d=12, h=l); translate([0,0,-1]) cylinder(d=8.4, h=l+2); } }

// ================= ASSEMBLY =================
module scope_dummy() {
  color("dimgray", 0.6) translate([0,0,za+saddle_z+saddle_t+38]) rotate([0,90,0]) {
    translate([0,0,-150]) cylinder(d=70, h=230);
    translate([0,0,80]) cylinder(d=40, h=70);
  }
}
module tilt_group() {
  color("teal") cradle();
  color("mediumseagreen") sector();
  color("silver") translate([0,-56,za]) rotate([-90,0,0]) cylinder(d=8, h=112);
}
module pan_group() {
  color("mediumaquamarine") gear_plate();
  color("teal") { arm(); mirror([0,1,0]) arm(); }
  color("teal") tilt_bracket();
  color("teal") worm_post();
  color("seagreen") worm_part();
  tilt_motor_placed();
  translate([0,0,za]) rotate(tilt_view*[0,1,0]) translate([0,0,-za]) { tilt_group(); scope_dummy(); }
}
module assembly() {
  color("lightgray") base();
  color("silver") translate([0,0,0]) difference() {
    translate([-susan_size/2,-susan_size/2,0]) cube([susan_size,susan_size,susan_t]);
    translate([0,0,-1]) cylinder(d=60,h=10);
  }
  rotate(pm_ang) translate([pan_cd,0,pan_pad_top()+m_body_h]) motor_dummy();
  rotate(pm_ang) translate([pan_cd,0,zp0]) color("seagreen") rotate(180/pin_teeth) pinion();
  rotate(pan_view) pan_group();
}

// --- print-oriented parts ---
if (part=="assembly") assembly();
else if (part=="base") translate([0,0,base_h]) base();   // floor on the bed
else if (part=="gear_plate") translate([0,0,-zp0]) gear_plate();
else if (part=="pinion") pinion();
else if (part=="arm") rotate([90,0,0]) translate([0,-arm_in,0]) arm();      // inner face down, print 2
else if (part=="cradle") rotate([180,0,0]) translate([0,0,-(za+saddle_z+saddle_t)]) cradle();
else if (part=="sector") translate([0,0,3]) rotate([90,0,0]) translate([0,-sector_y,-za]) sector();
else if (part=="worm") translate([0,0,-(brk_x+brk_t+0.5)]) rotate([0,-90,0]) translate([0,-worm_y,-worm_z]) worm_part();
else if (part=="tilt_bracket") translate([0,0,-zp]) tilt_bracket();
else if (part=="worm_post") translate([0,0,-zp]) worm_post();
else if (part=="spacer") spacer();
else if (part=="axle_tube") axle_tube();
