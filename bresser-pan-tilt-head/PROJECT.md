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
- Susan top plate → gear plate: **M3 × 8**, not M3 × 10 (10 mm screws went slightly through). The pilot is 6 mm deep with a 2 mm skin (`gp_t-2`), and the susan plate thickness is still unmeasured; consider a shallower pilot or measuring the plate.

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

## 7. Design history
- Sector hub cut flat 11 mm above the axle (`hub_cut = saddle_z - 1`): the Ø32 hub reached +16 mm and overlapped the cradle saddle (underside +12 mm) by about 346 mm³ at every tilt angle. After the cut: cradle ∩ sector = 0 at −30/0/+30°. Still open: sector ∩ worm shows about 25 mm³ at the wheel's lowest teeth (z ≈ 58–61); likely tolerance or helical-mesh artefact, judge on the first print (backlash 0.15).
- Tilt wheel went from 30T to 60T (slower, finer, self-locking).
- Pi standoffs removed from the base (`pi_in_base = false`) when the owner chose to keep the Pi on the scope; the 30 cm CSI ribbon was dropped from the BOM.
- Lazy susan first guessed at 100 mm / 86 mm spacing, replaced by measurements; pilot holes became 1.5 mm radial slots to absorb measuring error.
