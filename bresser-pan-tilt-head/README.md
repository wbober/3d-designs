# Bresser pan-tilt head

Slow, motorised pan-tilt head for the Bresser Zoom-Spektiv 20-60×60 (art. 96-12600, ~1 kg). It's driven by the Pi Zero already on the scope's camera mount ([bresser-scope-camera-mount](../bresser-scope-camera-mount)).

![assembly](images/assembly.png)

- **Pan:** 28BYJ-48 → 10T pinion → 76T gear plate on a 4" lazy susan. ±170°, ~0.012°/step, ~40 s per 180°.
- **Tilt:** 28BYJ-48 → single-start worm → 60T wheel sector. ±30°, ~0.0015°/step, ~1.5°/s. Self-locking, so it holds without power.
- Status: designed and checked in CAD for collisions and gear mesh. **Not yet print-tested.**

## Files

| File | Purpose |
|---|---|
| `scad/pan_tilt.scad` | Parametric OpenSCAD source (needs [BOSL2](https://github.com/BelfrySCAD/BOSL2)). `part = "assembly"` shows the whole head |
| `stl/*.stl` | 11 printable parts + the optional `gopro_socket`, already in print orientation |
| `tools/build_stl.sh` | Re-exports all STLs from the SCAD |
| `software/pan_tilt.py` | Pi Zero controller: keyboard jog, `goto`, `home`, `zero` |
| `images/` | Renders: overview, exploded, drive close-ups, tilt range, lazy-susan fit |

## Lazy susan dimensions

Measured on the Tnfeeon 4" square turntable. Change these at the top of `scad/pan_tilt.scad` for a different one, then run `tools/build_stl.sh`:

| Parameter | Value | What |
|---|---|---|
| `susan_size` | 94 | plate width (measured) |
| `susan_t` | 8 | total thickness (assumed; 7–9 mm works without changes) |
| `susan_hole_edge` | 86.4 | hole spacing on one plate, across the outer hole edges (measured) |
| `susan_hole_d` | 4 | plate hole diameter (measured); centre spacing = 82.4 mm |
| `susan_screw_d` | 2.6 | pilot for M3 self-tapping; holes are 1.5 mm radial slots to absorb error |

![lazy susan fit](images/susan_fit.png)

## Printed parts

PETG, 0.2 mm layers, 4 walls, 30 % infill, no supports. Print `arm` and `spacer` twice.


| STL | Qty | Notes |
|---|---|---|
| base | 1 | tripod nut boss, pan-motor wing, driver boards inside |
| gear_plate | 1 | 76T ring gear, sits on the lazy susan |
| pinion | 1 | 10T, press onto pan motor shaft |
| arm | 2 | fork arms, 608 bearing seat |
| cradle | 1 | saddle + cheeks, printed upside down |
| sector | 1 | 60T worm-wheel sector |
| worm | 1 | on tilt motor shaft, tip pin into worm_post |
| tilt_bracket | 1 | tilt motor mount |
| worm_post | 1 | supports the worm tip |
| spacer | 2 | bearing → cheek |
| axle_tube | 1 | between sector and +y cheek |
| gopro_socket | 1 | optional GoPro quick-release socket on the saddle; prints upright, see below |

**gopro_socket (optional):** flat GoPro quick-release base (like the SmallRig base): a plate with two open-ended rails and a centre guide ridge, no end wall. The buckle stops and latches with its spring arms on the rail ends. The channel numbers come from Jay Abbott's community-measured socket ([j-h-a/go-pro-mounts](https://github.com/j-h-a/go-pro-mounts)): 28.6 mm wide, 4.9 mm entrance height, 3 mm lips, 25.6 mm rails. They are **not measured on your buckle**, so print a fit test first. Parameters (`gp_*`) are at the top of `scad/pan_tilt.scad`; `gp_fit` = 0.2 mm (try 0.0–0.4). Print upright as exported; the 3 mm lip overhangs are flagged by `check_stl.py`. Use supports under the lips if they droop (allowed for this part).

## Bought parts

| Part | Qty | Used for |
|---|---|---|
| 28BYJ-48 5 V stepper + ULN2003 driver board | 2 | pan + tilt |
| 4" (94 mm) square steel lazy susan | 1 | pan bearing |
| 608 bearing (8x22x7) | 2 | tilt axle |
| M8 threaded rod, 130 mm (or M8x130 bolt) | 1 | tilt axle |
| M8 nyloc nut + M8 washer | 2 + 2 | axle ends |
| 1/4"-20 hex nut | 1 | tripod thread in base |
| 1/4"-20 x 1/2" camera screw + washer | 1 | scope foot to saddle (or to the GoPro buckle, if fitted) |
| M3 x 10 self-tapping pan head | 10 | susan bottom plate to base 4, arms 4, pan motor 2 |
| M3 x 8 self-tapping pan head | 3 | tilt bracket 2, worm post 1 (4 mm feet; a x10 would bottom out in the 6 mm pilot) |
| M3 x 6 self-tapping pan head | 6 | susan top plate to gear plate 4 (6 mm blind pilot, 2 mm skin; a x10 pokes through), tilt motor to bracket 2 (2.6 mm pilots in the 3 mm wall, no nut) |
| M3 x 20 hex socket button head + M3 nut | 2 | worm sector to cheek (8 + 6 mm stack + nut) |
| M3 washer | 10 | susan screws 8, sector bolts 2 |
| GoPro quick-release buckle with 1/4"-20 nut (optional, owner has one) | 1 | scope to `gopro_socket` |
| M5 x 16 hex bolt head (ISO 4017) + M5 washer + M5 nut (optional) | 2 + 2 + 2 | `gopro_socket` to saddle slot: heads in hex pockets in the socket floor (can't spin), washer + nut under the saddle, 8 mm spanner |
| Raspberry Pi Zero + Camera Module 3 | 1 | already on the scope (digiscoping mount) |
| 10-way cable, ~50 cm, Dupont ends (or 2x 5-pin extension leads) | 1 | Pi -> both ULN2003 boards in base: 8 GPIO + 5 V + GND |
| Dupont F-F jumpers, 10 cm | ~6 | power split to the two ULN2003 boards |
| 5 V 2.5 A USB supply | 1 | Pi + motors |
| Double-sided foam tape | - | ULN2003 boards in base |

Filament: ~370 g PETG (+ ~6 g for the optional gopro_socket).

## Assembly

1. **Base:** drop the 1/4"-20 nut into the hex pocket in the centre boss. Tape both ULN2003 boards to the floor.
2. **Pan motor:** set it on the wing, shaft up, and screw the tabs to the standoffs. Press the pinion onto the shaft and route the cable through the wall hole.
3. **Gear plate + lazy susan:** with the susan upside down, screw its top plate to the underside of the gear plate (4× M3, holes on the X/Y axes).
4. **Susan onto base:** turn the gear plate until its four access holes line up with the bottom-plate holes, then screw down through them into the base posts. Check that it turns freely and the pinion meshes.
5. **Fork:** fit the 608s into the arms from the outside. Screw the arms, tilt bracket and worm post to the gear plate from above.
6. **Tilt drive:** screw the tilt motor to the bracket. Slide the worm onto the shaft, then fit the worm post so its hole catches the worm tip pin.
7. **Cradle:** bolt the sector inside the −y cheek (M3 × 20 + nuts). Feed the M8 rod through arm, spacer, cheek, sector, axle tube, cheek, spacer, arm. Tighten the nylocs only until play is gone; the stack clamps the bearing inner races, so the cradle turns with the rod.
8. **Scope:** fix the scope's foot with the 1/4" screw through the saddle slot. Slide it until it balances front to back, then tighten.
   *Optional GoPro quick release:* instead, bolt `gopro_socket` to the slot (2× M5 × 16 hex bolts down through its hex pockets and the slot, washer + nut under the saddle). Screw the buckle to the scope foot, then slide it in from either end until it clicks. See [ASSEMBLY.md](ASSEMBLY.md#8b-optional-gopro-quick-release-socket).
9. **Cables:** run the tilt motor cable down through the gear plate's centre hole into the base. Run the 10-way bundle from the Pi on the scope along the -y cheek, leave a ~5 cm slack loop at the tilt axle, then down through the centre hole to the drivers. Feed 5 V into the base and up the bundle to the Pi, so only one cable leaves the head.

![worm section at -30/0/+30°](images/tilt_worm_section.png)

## Wiring (BCM)

| ULN2003 | Pan | Tilt |
|---|---|---|
| IN1 | GPIO17 | GPIO5 |
| IN2 | GPIO18 | GPIO6 |
| IN3 | GPIO27 | GPIO13 |
| IN4 | GPIO22 | GPIO19 |
| + / − | 5 V / GND (from the supply, not the Pi's 3.3 V) | same |

The Pi Zero stays on the scope with the camera. Only the 10-way bundle crosses the pan and tilt axes. Pan is limited to ±170° in software so it doesn't wind up. (Set `pi_in_base = true` in the SCAD if you'd rather mount the Pi in the base.)

## Software

```sh
sudo apt install python3-gpiozero
python3 software/pan_tilt.py zero          # point the scope at your reference, declare 0/0
python3 software/pan_tilt.py       # arrow keys; +/- step size; h home; q quit
python3 software/pan_tilt.py goto 45 -10
```

There are no endstops. Position is dead-reckoned and saved to `~/.pan_tilt_pos.json`, and the coils are switched off between moves. If an axis moves the wrong way, set `PAN_INVERT` or `TILT_INVERT`. If a motor stalls, raise `STEP_DELAY`.

## Notes

- Gear backlash is set by `backlash = 0.15`. Raise it if the printed gears bind, lower it if there's too much play.
- The worm hub has a 6.5 mm D-bore grip on the motor shaft. If it slips, add a drop of CA glue.
- To see the whole model, render with `part = "assembly"` and adjust `pan_view` / `tilt_view` for preview.
