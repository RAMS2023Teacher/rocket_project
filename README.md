# Servo-deploy rocket, C6 Lite

A 3D-printed model rocket for an **18 mm C6-5 motor**. One servo opens a clamshell nose to
release the parachute, controlled by a Circuit Playground Express.

![assembly](renders/c6_assembly.png)

| Nose open | Cutaway | Wiring |
|---|---|---|
| ![open](renders/c6_nose_open.png) | ![cut](renders/c6_cutaway.png) | ![wiring](docs/wiring.png) |

54 mm diameter, 207 mm long plus swept fins. The diameter is set by the Circuit Playground board,
which is 51 mm across.

The bigger version with two servo control fins needs a D12 motor. It lives in
[docs/full_version.md](docs/full_version.md) (`cad/rocket.scad`, `stl/`, `firmware/`).

## Expected flight (simulated, not yet flown)

From `tools/flight_check_c6.py`:

| | |
|---|---|
| Lift-off mass | 141 g (printed parts 78 g, electronics and parachute 37 g, motor 26 g) |
| Speed leaving a 1 m rod | 11.5 m/s |
| Apogee | 93 m at 4.8 s |
| Stability margin | 0.7 body diameters (36 mm) |

Two things to know:

- **Weight.** 141 g is over the 113 g that Estes lists as the maximum for a C6-5. The simulation says it
  still leaves the rod fast enough, but treat 141 g as the ceiling: weigh the finished rocket, and do not
  add anything. A lighter battery, parachute or fewer screws all help.
- **Stability.** 0.7 is under the usual target of 1.0. Short, fat rockets are normally more stable than
  this calculation says, but do the swing test below before flying. If it fails, add 5 to 10 g of clay
  inside the nose tip.

The motor's ejection charge fires at about 6.9 s, two seconds after the servo has already opened the nose.
The tray floor is a solid 2 mm bulkhead, so the gas turns around and vents out of the tail through the
space around the motor tube. Cover the underside of the bulkhead with aluminium tape. The motor cap
stops the charge from pushing the motor out of the back; it does not seal the vent, and must not.

## Parts to print

Files are in `stl_c6/`. PLA or PETG, 0.4 mm nozzle, 0.2 mm layers, no supports.

| File | Qty | Orientation | Notes |
|---|---|---|---|
| `fin_can.stl` | 1 | tail on bed | 2 walls |
| `fin.stl` | 3 | flat | 100% infill |
| `tray.stl` | 1 | round floor on bed | |
| `bay_tube.stl` | 1 | as exported | 2 walls |
| `crown.stl` | 1 | deck on bed | |
| `nose_shell.stl` | 2 | rim on bed | brim helps, print slowly. Both shells are the same file; the zigzag edges and tabs lock into each other |
| `keeper.stl` | 1 | flat side on bed | |
| `motor_cap.stl` | 1 | flat | PETG if you have it (it sits next to the exhaust) |

## Parts to buy

- Circuit Playground Express
- 1 x SG90 9 g micro servo with its horns and screws
- 3.7 V LiPo with JST-PH plug, 150 mAh for lowest weight (up to 350 mAh fits)
- Optional: BMP280 barometer breakout, for real apogee detection instead of a timer
- 7 x M3 x 8 screws (self-tapping into the plastic), 2 x M3 x 10 for the motor cap
- 2 rubber bands about 32 mm (1 1/4 in) long, size #10, 2 pieces of 1.75 mm filament 20 mm long (hinge pins)
- 38 cm (15 in) parachute, 60 cm of Kevlar or elastic cord
- Double-sided foam tape, aluminium tape
- Launch rod: 1/8 in or 3/16 in, 1 m long

## Wiring

See the diagram above (`docs/wiring.svg`).

| Servo wire | Board pad |
|---|---|
| orange or yellow (signal) | A1 |
| red (+) | VOUT |
| brown or black (ground) | GND |

Use VOUT, not 3.3V: VOUT comes straight from the battery and can supply the servo. The battery plugs
into the board's battery connector. Solder the servo wires to the pads, or bolt them on with M3 screws
and nuts. Alligator clips are too heavy and can shake loose.

Optional barometer: VIN to 3.3V, GND to GND, SCK to A4 (SCL), SDI to A5 (SDA).

## Assembly

1. Glue the three fins into the fin-can slots (CA or epoxy). Check they are straight.
2. Stick the battery to the tray floor with foam tape. Put foam tape on the four pads and press the
   board down on them, battery plug pointing at the notch in the tray rim, USB opposite.
3. Drop the servo through the crown from above with the shaft in the centre, and screw it down with its
   own screws. Tie the parachute cord around the narrow strut of the crown.
4. Wire the servo to the board and plug in the battery.
5. Slide the bay tube down over the tray. The bulge on the side goes over the battery plug and the
   window lines up with the USB port. Fit two M3 screws at the bottom (these are also the rubber-band
   anchors, so leave the heads 1 mm proud).
6. Screw the crown onto the bay tube with three M3 screws.
7. Screw the tray into the fin can with two M3 screws.
8. Switch to SAFE so the servo goes to its closed position. Put the keeper disc on the servo, then a
   two-arm horn into its channel, then the horn screw. The notches must point at 90 degrees to the hinges.
9. Pin each nose shell to the crown with a piece of filament. Loop a rubber band over the two pegs on
   each shell and under the screw head below.

The buttons and slide switch are reached through the openings in the crown when the nose is open. Use a
pencil for the buttons.

## Code

Copy `firmware_c6/code.py` to the board (CircuitPython), and `adafruit_motor` into its `lib` folder.

- Switch left: SAFE, blue lights. Button A opens and closes the latch for packing.
- Switch right: ARMED, red lights and a beep every 3 seconds. It waits for lift-off, then opens the nose
  at apogee (barometer) or after `DEPLOY_SECONDS` (4.8 s).

## Before you fly

- Ground-test the nose release at least ten times with the parachute packed. Pack it loosely, and tie a
  short string from the top of the parachute to one shell so the shell drags it out. A disc of card under
  the parachute keeps it out of the crown openings.
- Swing test: tie a 2 m string around the rocket at its balance point (motor loaded) and swing it in a
  circle. It must fly nose first. If it tumbles, add clay in the nose tip and try again.
- Slide the motor in until it stops, then screw the motor cap over it with two M3 x 10 screws. The
  nozzle shows through the hole in the cap. Never fly without the cap.
- Before the first real flight, do one static test: rocket clamped down outdoors with no electronics
  inside, fire a motor, then check the bulkhead and cap for scorching or softening.
- Follow the NAR Model Rocket Safety Code. Calm day, big field.

## Changing the design

Open `cad/rocket_c6.scad` in OpenSCAD. Set `part = "assembly";` to see the whole rocket, or a part name
to export it. After a change, update the numbers at the top of `tools/flight_check_c6.py` and run:

    pip install trimesh numpy
    python3 tools/flight_check_c6.py

Nothing here has been printed or flown yet. Expect to adjust fit clearances on the first print.
