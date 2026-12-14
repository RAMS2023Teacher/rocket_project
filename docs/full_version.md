# Full version (D12 motor, control fins)

A 3D-printed model rocket with a **clamshell nose that opens on a servo** to release the
parachute, and **two servo-driven control fins**. Everything is one parametric OpenSCAD file,
so sizes can be changed by editing numbers.

![assembly](../renders/assembly.png)

| Nose open | Cutaway | Electronics sled |
|---|---|---|
| ![open](../renders/nose_open.png) | ![cut](../renders/cutaway.png) | ![sled](../renders/internals.png) |

58 mm diameter, 368 mm long (plus fins), about 215 g without a motor.

## Read this first: the motor

With three servos, a controller and a battery, this rocket weighs about **240 g at lift-off**.
Estes lists 113 g as the maximum lift-off weight for a C6-5.
`tools/flight_check.py` predicts:

| Motor | Fin can to print | Lift-off | Speed leaving a 1 m rod | Apogee |
|---|---|---|---|---|
| C6-5 | `fin_can_18mm.stl` | 242 g | 6.9 m/s (too slow to be stable) | 37 m |
| D12-5 | `fin_can_24mm.stl` | 260 g | 12.3 m/s | 114 m at 5.2 s |

**Fly it on a D12-5 (24 mm mount), not a C6.** A D12 uses the same launch controller and igniters.
The 18 mm fin can is included because that was the original ask, but on a C6 the rocket leaves the rod
at roughly half the speed it needs for the fins to keep it straight. These are simulated numbers, not
flight data: weigh the finished rocket and re-run the script.

The parachute is released by the servo, not by the motor. The motor's ejection charge still fires
(about 6.7 s after lift-off on a D12-5), so the sled floor is a solid bulkhead and the gas vents back out
of the tail around the motor tube. Cover the underside of that bulkhead with aluminium tape.

## How it works

- **Nose**: two half shells hinge on the crown. A rubber band on each side pulls its shell open. Each
  shell has a finger that sits under a disc (the *keeper*) on the latch servo. Turn the disc 90 degrees and
  the notches line up with the fingers, so both shells spring open.
- **Control fins**: two micro servos sit back to back on the sled with their shafts poking out through
  notches in the body tube. Each control fin pushes onto a servo horn.
- **Fixed fins**: four swept fins, printed flat (much stronger than printing them upright) and glued
  into slots.
- **Sled**: all the electronics build up on one removable frame. Two screws and the tube lifts off.

## Parts to print

PLA or PETG, 0.4 mm nozzle, 0.2 mm layers. No supports needed.

| File | Qty | Orientation | Notes |
|---|---|---|---|
| `fin_can_24mm.stl` (or `_18mm`) | 1 | tail on bed | 2 walls |
| `fin.stl` | 4 | flat | 100% infill |
| `sled.stl` | 1 | round floor on bed | brim helps |
| `avionics_tube.stl` | 1 | as exported | 2 walls |
| `crown.stl` | 1 | deck on bed | |
| `nose_shell.stl` | 2 | rim on bed | brim helps, print slowly |
| `control_fin.stl` | 2 | hub on bed | 100% infill |
| `keeper.stl` | 1 | flat side on bed | |
| `motor_clip.stl` | 1 | flat | |

## Parts to buy

- Circuit Playground Express (recommended over the micro:bit, see below)
- 3 x SG90 9 g micro servos with their horns and screws
- 3.7 V LiPo, 350 to 500 mAh, JST-PH plug
- Optional: BMP280 barometer breakout, for real apogee detection
- 9 x M3 x 8 screws (self-tapping into the plastic), 1 x M3 x 10 for the motor clip
- 2 x M3 x 6 screws as rubber-band anchors, 2 small rubber bands
- 2 pieces of 1.75 mm filament, 20 mm long, as hinge pins
- 45 cm (18 in) parachute, 1 m of Kevlar or elastic shock cord
- Launch rod: 3/16 in (the lugs also fit 1/8 in, but that is too whippy for this weight)

## Assembly

1. Glue the four fins into the fin-can slots (CA or epoxy). Check they are straight.
2. Screw the two fin servos into the sled panels from the outside, shaft end down, using the screws
   that came with the servos. Zip-tie or foam-tape the controller to one side of the plate and the
   battery to the other, battery as high as possible.
3. Drop the latch servo through the crown deck from above, shaft in the centre. Tie the shock cord
   through the two holes in the deck.
4. Plug everything in (see `firmware/code.py` for the pins). Slide the avionics tube down over the sled
   so the notches drop over the servo shafts, and fit two M3 screws at the bottom. Screw the crown on top
   with four M3 screws.
5. Screw the sled into the fin can with three M3 screws.
6. Power up in SAFE mode so the servos go to centre. Glue a single-arm servo horn into the pocket of
   each control fin, push it on the shaft with the fin straight, and fit the horn screw through the hole
   down the middle of the fin.
7. Put the keeper disc on the latch servo, then a two-arm horn into its channel, then the horn screw.
   In the closed position the notches must point at 90 degrees to the hinges.
8. Pin each nose shell to the crown with filament. Loop a rubber band over the two pegs on a shell and
   under the anchor screw below it.

## Electronics

A **Circuit Playground Express** suits this better than a micro:bit: it takes a LiPo directly, has a
VOUT pad to power servos, and has I2C pads for a barometer. Neither board can measure height by itself,
so without the barometer the nose opens on a timer started by the launch acceleration.

A micro:bit also fits the plate, but it needs a separate 4.5 V supply for the servos and an edge-connector
breakout to add a barometer.

Neither board has a gyro, so the fins cannot truly steer the rocket in flight. The code uses them for a
bench demo (tilt the rocket and they steer against it) and holds them straight in flight.

## Before you fly

- Ground-test the nose release at least ten times with the parachute packed. Pack it loosely and tie a
  short string from the top of the parachute to one shell so the shell drags it out.
- Check balance: with motor loaded it should balance about 120 mm or more above the tail end of the
  body tube. If it balances lower, add clay inside the nose tip.
- Do a swing test, and make the first flight with the fins held straight.
- Fit the motor clip so it overlaps the motor's rear edge.
- Follow the NAR Model Rocket Safety Code. Calm day, big field.

## Changing the design

Open `cad/rocket.scad` in OpenSCAD and set `part = "assembly";` to see the whole rocket, or any part
name to export it. Useful numbers: `OD`, `z0` (body length), `fin_span`, `motor_d`.
After a change, update the matching numbers at the top of `tools/flight_check.py` and run it:

    pip install trimesh numpy
    python3 tools/flight_check.py

Nothing here has been printed or flown yet. Expect to adjust fit clearances on the first print.
