# Assembly guide

Orange in each picture = the part(s) added in that step. Renders are schematic: bearings, screws, washers and nuts are simple shapes without threads (light blue = hardware, orange = added in this step), and the cable in step 9 is a rough route. Screw heads and positions follow the SCAD holes; head styles and the lazy susan's own plate thickness are assumptions. All screws are M3 self-tapping unless stated. Screw lengths follow the README BOM (owner's stock kits).

**You need:** all printed parts and bought parts from the [README](README.md), a 2.5 mm hex or Phillips driver for M3, a 13 mm spanner for the M8 nylocs.

## 1. Base
![step 1](images/steps/step1.png)
- Drop the 1/4"-20 hex nut into the hex pocket in the centre boss (from inside).
- Tape both ULN2003 boards to the floor with foam tape.

## 2. Pan motor and pinion
![step 2](images/steps/step2.png)
- Set the 28BYJ-48 on the motor wing, shaft up. Screw its two tabs to the standoffs.
- Press the pinion onto the D-shaft. Route the motor cable through the wall hole.

## 3. Gear plate on the lazy susan
![step 3](images/steps/step3.png)
![step 3 close-up: screw and washer](images/steps/step3_zoom.png)
- Work upside down: gear plate teeth-side down, susan on top.
- Screw the susan's top plate to the gear plate, 4 × M3 × **6** (+ washer) into the pilot holes on the X/Y axes. Don't use longer screws here: M3 × 10 pokes through the gear plate.

## 4. Susan onto the base
![step 4](images/steps/step4.png)
- Turn the gear plate until its four access holes line up with the bottom-plate holes.
- Screw down through them into the base posts (4 × M3 × 10 + washer).
- Check: it turns freely and the pinion meshes with the ring teeth without binding.

## 5. Fork, bracket and worm post
![step 5](images/steps/step5.png)
- Press a 608 bearing into each arm from the outside.
- Screw both arms to the gear plate from above (M3 × 10), then the tilt bracket and worm post (M3 × 8; a × 10 bottoms out in the 6 mm pilot).

## 6. Tilt drive
![step 6](images/steps/step6.png)
- Screw the tilt motor to the bracket with 2 × M3 × 6 self-tapping screws into the 2.6 mm pilots (no nut), rotated 45° as modelled.
- Slide the worm onto the motor shaft, then fit the worm post so its hole catches the worm's tip pin.

## 7. Cradle and axle
![step 7](images/steps/step7.png)
![axle stack cross-section](images/axle_stack.png)
![step 7 close-up: nyloc nut, washer, bearing and sector bolts](images/steps/step7_zoom.png)
- Bolt the sector inside the −y cheek (M3 × 20 button head + washer + nut).
- Feed the M8 rod through: arm, spacer, cheek, sector, axle tube, cheek, spacer, arm.
- Tighten the nylocs only until play is gone. The stack clamps the bearing inner races, so the cradle turns with the rod.
- Check: the wheel meshes with the worm at the tilt limits (±30°) by turning the cradle by hand.

## 8. Scope
![step 8](images/steps/step8.png)
- Fix the scope's foot with the 1/4" screw + washer through the saddle slot.
- Slide it until the scope balances front to back, then tighten.

## 8b. Optional: GoPro quick-release socket
![GoPro socket](images/gopro_socket.png)
![GoPro socket and buckle on the saddle](images/gopro_on_saddle.png)
Use this instead of step 8 to click the scope on and off. The stack is scope | 1/4" screw | bought GoPro buckle | printed `gopro_socket` | saddle.
- Set the socket on the saddle with its rails along the scope. It is open at both ends, so the buckle can go in from either end.
- Drop 2 × M5 × 16 hex bolts into the hex pockets (heads sit just below the floor and can't turn), down through the slot. Under the saddle: M5 washer + nut on each. Tighten the nuts with an 8 mm spanner, gently.
- Screw the buckle onto the scope foot with the 1/4" screw, then slide the buckle in until its arms click over the rail ends. Squeeze the arms to release.
- To balance, loosen the M5s and slide the socket along the slot (centre range ±27 mm), then tighten.
- Check: tilt to ±30° by hand. Nothing should touch.

## 9. Cables
![step 9](images/steps/step9.png)
- Tilt motor cable: down through the gear plate's centre hole into the base.
- 10-way bundle from the Pi: along the −y cheek, leave a ~5 cm slack loop at the tilt axle, then down through the centre hole to the drivers.
- Feed 5 V into the base and up the bundle to the Pi, so only one cable leaves the head. Wiring table: see the README.

## First power-up
1. Pan and tilt each by a few degrees at a time (`software/pan_tilt.py`), watching for rubbing.
2. Check directions (`PAN_INVERT`, `TILT_INVERT`) and `STEP_DELAY` under load.
3. Software limits: pan ±170° (cable wind-up), tilt ±30°.

Rebuild the pictures with `tools/run bresser-pan-tilt-head/tools/build_steps.sh` (source: `scad/assembly_steps.scad`).
