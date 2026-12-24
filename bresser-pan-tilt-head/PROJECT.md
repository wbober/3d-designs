# PROJECT.md – handoff for a new session

Motorised pan-tilt head for Wojciech's Bresser scope. Status: **designed and checked in CAD, not yet printed.**

## 1. Goal and constraints
- Slow pan and tilt for digiscoping, driven by the **Pi Zero that already sits on the scope** (camera mount, see `../bresser-scope-camera-mount`). The Pi is not in the head's base.
- Simple to assemble, easy-to-buy parts, speed not important.
- Scope: **Bresser Zoom-Spektiv 20-60×60, art. 96-12600**. Bresser lists it at 998 g net and 350 mm long. It has a 1/4" tripod thread (confirmed by owner).

## 2. Architecture
- Pan: 28BYJ-48 on a fixed base → 10T pinion (mod 2, auto profile shift) → 76T gear plate on a 4" square lazy susan. ±170° (software limit, cable wind-up).
- Tilt: U-fork on the gear plate, M8 rod through 2× 608 bearings, cradle + saddle clamped to the rod. 28BYJ-48 → single-start worm (mod 1, Ø12) → 60T wheel sector bolted inside the −y cheek. Self-locking. ±30° (checked for mesh and collisions at −30/0/+30).
- Tilt motor sits rotated 45° about its shaft (`m_rot`) so its bracket clears the −y fork arm.
- Wiring: 10-way bundle from the Pi on the scope down through the gear plate's centre hole to both ULN2003 boards in the base. Single 5 V supply in the base. GPIO map in README and `software/pan_tilt.py`.

## 3. Measured data (owner)
| Item | Value | Parameter |
|---|---|---|
| Lazy susan plate width | 94 mm | `susan_size` |
| Hole spacing on one plate, across outer edges | 86.4 mm | `susan_hole_edge` |
| Hole diameter | 4 mm | `susan_hole_d` → centre spacing 82.4 mm |

## 3b. Test-fit feedback (owner)
- Susan top plate → gear plate: M3 × 10 went slightly through on a test fit. Owner chose **M3 × 6** (section 7) over M3 × 8. The pilot is 6 mm deep with a 2 mm skin (`gp_t-2`).

## 4. Assumptions (not measured yet)
- Lazy susan total thickness **8 mm** (`susan_t`). 7–9 mm works; outside that the pinion/ring-gear height needs checking.
- 28BYJ-48 dimensions are typical datasheet values (body Ø28, shaft offset 8, tab spacing 35, D-shaft 5 × 3).
- Gear `backlash = 0.15` untested on a print.
- Total moving mass ~1.1 kg (scope + camera mount); fine for the 12 mm fork arms. For an 80 mm scope (1.6–2 kg), thicken the arms to 15 mm and print with 5 walls.

## 5. Printability (tools/check_stl.py, last run 2026-12-15)
OK: pinion, sector, spacer, axle_tube.
Flagged, accepted as bridges for now but should be improved (they break the repo's teardrop-hole rule):
- `base` 88 mm²: horizontal Ø10 cable hole through the wall/motor wing.
- `cradle` 42 mm²: horizontal Ø8.4 axle hole and Ø3.4 sector bolt holes through the cheeks.
- `gear_plate` 27 mm²: ceilings of the blind pilot holes from below.
- `arm` 12 mm², `worm_post` 6.5 mm², `tilt_bracket` 4 mm²: short horizontal holes.
- `worm` 12 mm²: the thread starts abruptly above the Ø10 hub; add a 45° cone at the start.
Fixed: `base.stl` was exported 30 mm below the bed (z = −30); now on the bed.

## 6. Open items
1. Turn horizontal round holes into teardrops (base, cradle, arm, worm_post, tilt_bracket) and add a cone at the worm thread start.
2. Measure lazy susan thickness; confirm 28BYJ-48 tab spacing on the owner's motors.
3. First print: check pinion mesh, worm mesh, D-bore grip on the shafts, axle-stack clamping.
4. Software is untested on hardware: verify directions (`PAN_INVERT`, `TILT_INVERT`) and `STEP_DELAY` under load.

## 6b. Docs added
- `ASSEMBLY.md` + `images/steps/step1-9.png` (rendered by `tools/build_steps.sh` from `scad/assembly_steps.scad`, which includes `pan_tilt.scad` unchanged). Hardware (608s, M3 screws/nuts, M8 washers + nylocs, 1/4" camera screw, tripod nut) is drawn schematically in the step renders only, not in `pan_tilt.scad`; screw heights and susan plate thickness are assumptions; step 9 cable is a schematic route. Guide text is unverified against a real build.

## 7. Fasteners (revised 2026-12-16 to the owner's stock)
All M3 now comes from the owner's two kits: carbon-steel hex socket button head M2–M5 × 8/12/16/20 + nuts + washers, and cross pan-head self-tapping M2–M3 (M3 × 6/8/10/12/14). No SCAD change; screws chosen to fit the existing holes.
- Susan top plate → gear plate: M3 × 10 was too long (blind pilot is 6 mm, 2 mm skin; with ~1.5 mm plate + washer it would pierce the gear-plate top). Now M3 × 6.
- Tilt bracket and worm post (4 mm feet): M3 × 10 reached the bottom of the 6 mm pilot. Now M3 × 8.
- Tilt motor → bracket: BOM said M3 × 8 + nut, but the bracket holes are 2.6 mm pilots. Now M3 × 6 self-tapping, no nut. If it strips in the 3 mm wall, open the holes to 3.4 and use M3 × 8 button head + nut (check the nuts clear the sector first).
- Unchanged: susan bottom plate, arms, pan motor (M3 × 10 self-tapping); sector bolts (M3 × 20 button head + nut).
- Assumption: lazy-susan plate steel ~1 mm thick (not measured).
- Still to buy: M8 rod, nylocs and washers; 1/4"-20 nut and camera screw; 608 bearings.

## 7b. GoPro quick-release socket (added 2026-12-24, optional, not printed yet)
Owner's request: click the scope on and off. Stack top to bottom: scope | 1/4" screw | bought GoPro quick-release buckle with a 1/4"-20 nut (owner has one) | printed `gopro_socket` | saddle. The existing parts and STLs are unchanged.
- **Part:** `part="gopro_socket"` → `stl/gopro_socket.stl`, 40 × 32 × 14 mm (W × L × H), ~9 g. Preview with `-D gopro=true` (assembly: socket + buckle dummy, scope raised by `gp_stack_h` = 21.65 mm) or `part="gopro_preview"` (cradle + socket + buckle + M5 hardware). The default assembly is unchanged (`gopro = false`).
- **Orientation:** slides along x. Open entrance at the rear (+x, eyepiece side), end stop at the front (−x, objective side), so the buckle goes in from where the user stands.
- **Latch:** works like a GoPro base. The entrance is flange width + clearance. The buckle's spring arms flex in on entry, then their outward teeth spring into through-windows in both side walls; the tooth back faces catch on 3 mm shoulders (`gp_tooth_x`). The 4 mm front wall is the end stop. Squeeze the buckle's arms to release. There's a 1 mm 45° lead-in on the entrance side walls.
- **Fixing:** 2 × M5 × 16 hex socket button head + washer, from below through the saddle slot into M5 nuts dropped into hex pockets from the channel floor. 3 mm of socket material is clamped between the nut and the saddle. Screw spacing is 16 mm (`gp_screw_dx`), so the socket still slides along the slot to balance: socket centre `gopro_x` = ±27 mm. Stack: 8 mm saddle + 1 mm washer → the tip ends 7 mm above the saddle, flush with the nut top, 1.5 mm below the channel floor (8.5 mm). Without the washer the tip is at 8 mm, still below the floor. M5 × 12 doesn't reach the nut; M5 × 20 pokes into the channel. M5 was chosen over M6 because it is in the owner's kit and the 6.6 slot fits it.
- **Supports:** the owner allowed supports for this part (overrides the repo rule for this part only). The design avoids them anyway: it prints upright as exported. `check_stl.py`: `32x40x14 mm, ~9 g -> CHECK: unsupported 195.2 mm2 @ z=11.9`. The flag is the two rail lips (2.75 mm horizontal cantilever over the flange slot, 28 mm long) plus the 5 mm bridges over the latch windows. These are accepted. If the lip undersides droop and the buckle binds, use supports for the lips or raise `gp_clr_z`.
- **Collision check** (scratch `intersection()`, trimesh volume): socket + buckle dummy + M5 hardware + raised scope dummy against both arms, tilt bracket, worm post, worm and tilt motor, at tilt −30/0/+30 × `gopro_x` = −27/0/+27 (screws at the slot ends, x = ±35). Result: empty in all 9 cases. M5 heads/washers/shanks + socket against the cradle, sector, M8 rod and axle tube at `gopro_x` = ±27: 0 mm³ (face contact only). Socket ∩ buckle dummy: empty. A positive control (a worm post moved into the socket) gave 142 mm³, so the check does detect overlaps.

**Assumed GoPro buckle dimensions (ASSUMPTIONS, typical values, nothing measured)**; all are parameters at the top of `scad/pan_tilt.scad`:
| Parameter | Value | What |
|---|---|---|
| `gp_flange_w` | 31.0 | buckle flange (rail) width |
| `gp_flange_t` | 3.0 | flange thickness |
| `gp_len` | 28.0 | flange length inside the socket (entrance → stop) |
| `gp_lip_w` | 3.0 | socket lip overlap on the flange, each side (→ 25.5 opening for the buckle body) |
| `gp_tooth_h` | 1.2 | latch tooth protrusion beyond the flange edge |
| `gp_tooth_l` | 4.0 | tooth length along the slide (window = 5.0 with `gp_win_slack`) |
| `gp_tooth_x` | 3.0 | entrance face → tooth back face when latched (catch shoulder) |
| `gp_body_w` / `gp_body_h` / `gp_tail` | 24 / 10 / 8 | buckle body above the flange, arms sticking out (dummy and scope height only) |
| `gp_clr` / `gp_clr_z` | 0.25 per side / 0.3 total | fit clearances (design choice, untested) |

**Open items (GoPro socket):**
1. Measure the owner's buckle (flange width and thickness, tooth position and protrusion, overall height) and update the `gp_*` values.
2. Print a fit test first (PLA is fine; it's ~9 g): check the slide fit, the click, release, and wobble. Tune `gp_clr`, `gp_clr_z`, `gp_tooth_x`.
3. The scope sits ~21.7 mm higher than with the plain screw (assumed buckle height), so the centre of gravity rises above the tilt axle. Check that the tilt motor still holds and drives it (the worm is self-locking).

## 8. Design history
- Sector hub cut flat 11 mm above the axle (`hub_cut = saddle_z - 1`): the Ø32 hub reached +16 mm and overlapped the cradle saddle (underside +12 mm) by about 346 mm³ at every tilt angle. After the cut: cradle ∩ sector = 0 at −30/0/+30°. Still open: sector ∩ worm shows about 25 mm³ at the wheel's lowest teeth (z ≈ 58–61); likely tolerance or helical-mesh artefact, judge on the first print (backlash 0.15).
- Tilt wheel went from 30T to 60T (slower, finer, self-locking).
- Pi standoffs removed from the base (`pi_in_base = false`) when the owner chose to keep the Pi on the scope; the 30 cm CSI ribbon was dropped from the BOM.
- Lazy susan first guessed at 100 mm / 86 mm spacing, replaced by measurements; pilot holes became 1.5 mm radial slots to absorb measuring error.
