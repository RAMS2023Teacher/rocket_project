# Servo-deploy rocket  -  CircuitPython for the Circuit Playground Express
#
# Wiring
#   A1  -> nose latch servo signal      A2, A3 -> fin servo signals
#   VOUT -> all servo red wires         GND -> all servo brown wires
#   optional BMP280 barometer: SCL -> A4/SCL, SDA -> A5/SDA, 3.3V, GND
#
# Copy to CIRCUITPY/lib:  adafruit_motor  (and adafruit_bmp280.mpy if used)
#
# How to use
#   Slide switch LEFT  = SAFE (blue).  Button A opens/closes the nose latch.
#                        Button B wiggles the fins.  Tilt the rocket and the
#                        fins steer against the tilt (bench demo).
#   Slide switch RIGHT = ARMED (red).  Launch is detected by acceleration.
#                        Nose opens at apogee (barometer) or at DEPLOY_SECONDS.

import time
import math
import board
import pwmio
from adafruit_motor import servo
from adafruit_circuitplayground import cp

# ---------------- settings you will tune ----------------
LATCH_CLOSED = 0        # servo angle that holds the nose shut
LATCH_OPEN = 90         # servo angle that releases it
FIN_CENTER = (90, 90)   # trim each fin so it sits straight
FIN_THROW = 15          # max fin deflection in degrees
DEPLOY_SECONDS = 5.0    # backup timer: seconds after lift-off (see flight_check.py)
LAUNCH_G = 2.5          # g's needed to call it a launch
FINS_IN_FLIGHT = False  # keep False until the rocket has flown straight a few times
# ---------------------------------------------------------

latch = servo.Servo(pwmio.PWMOut(board.A1, frequency=50))
fins = [servo.Servo(pwmio.PWMOut(p, frequency=50)) for p in (board.A2, board.A3)]

baro = None
try:
    import adafruit_bmp280
    baro = adafruit_bmp280.Adafruit_BMP280_I2C(board.I2C(), address=0x76)
except Exception:          # no sensor or no library: timer only
    baro = None


def set_fins(a, b):
    """Deflections in degrees, each limited to +/- FIN_THROW."""
    for s, c, d in zip(fins, FIN_CENTER, (a, b)):
        s.angle = c + max(-FIN_THROW, min(FIN_THROW, d))


def g_force():
    x, y, z = cp.acceleration
    return math.sqrt(x * x + y * y + z * z) / 9.81


def safe_mode():
    cp.pixels.fill((0, 0, 20))
    closed = True
    latch.angle = LATCH_CLOSED
    while not cp.switch:                      # switch left = safe
        if cp.button_a:
            closed = not closed
            latch.angle = LATCH_CLOSED if closed else LATCH_OPEN
            time.sleep(0.4)
        if cp.button_b:
            for d in (FIN_THROW, -FIN_THROW, 0):
                set_fins(d, d)
                time.sleep(0.3)
        # bench demo: the board is mounted on edge, so sideways tilt shows up on X
        tilt = cp.acceleration[0] / 9.81 * 45
        set_fins(-tilt, tilt)
        time.sleep(0.02)


def fly():
    latch.angle = LATCH_CLOSED
    set_fins(0, 0)
    cp.pixels.fill((30, 0, 0))
    # ---- wait on the pad ----
    hits = 0
    while hits < 5:                           # 5 readings in a row = 0.05 s of thrust
        if not cp.switch:
            return                            # disarmed
        hits = hits + 1 if g_force() > LAUNCH_G else 0
        time.sleep(0.01)
    # ---- flight ----
    t0 = time.monotonic()
    cp.pixels.fill((30, 30, 0))
    ground = baro.altitude if baro else 0
    highest = 0
    while True:
        t = time.monotonic() - t0
        if baro:
            alt = baro.altitude - ground
            highest = max(highest, alt)
            if t > 1.5 and highest > 10 and alt < highest - 2:
                break                         # past apogee
        if t >= DEPLOY_SECONDS:
            break                             # backup timer
        if FINS_IN_FLIGHT and t > 2.0:
            w = FIN_THROW * math.sin(t * 6)   # gentle roll wiggle while coasting
            set_fins(w, w)
        time.sleep(0.01)
    # ---- deploy ----
    latch.angle = LATCH_OPEN
    set_fins(0, 0)
    cp.pixels.fill((0, 30, 0))
    print("deployed at %.1f s, max altitude %.0f m" % (time.monotonic() - t0, highest))
    while cp.switch:                          # beep so you can find it
        cp.play_tone(2000, 0.2)
        time.sleep(0.8)


while True:
    safe_mode()
    fly()
