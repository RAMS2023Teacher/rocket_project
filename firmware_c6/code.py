# C6 Lite rocket  -  CircuitPython for the Circuit Playground Express
#
# Wiring (see docs/wiring.png)
#   servo orange -> A1     servo red -> VOUT     servo brown -> GND
#   optional BMP280 barometer: VIN -> 3.3V, GND -> GND, SCK -> A4, SDI -> A5
#
# Copy to CIRCUITPY/lib:  adafruit_motor  (and adafruit_bmp280.mpy if used)
#
# How to use
#   Slide switch LEFT  = SAFE (blue lights).  Button A opens / closes the nose latch.
#   Slide switch RIGHT = ARMED (red lights, slow beep).  Launch is detected by
#                        acceleration.  The nose opens at apogee (barometer) or
#                        DEPLOY_SECONDS after lift-off, whichever comes first.

import time
import math
import board
import pwmio
from adafruit_motor import servo
from adafruit_circuitplayground import cp

# ---------------- settings you will tune ----------------
LATCH_CLOSED = 0        # servo angle that holds the nose shut
LATCH_OPEN = 90         # servo angle that releases it
DEPLOY_SECONDS = 4.8    # seconds after lift-off (apogee time from flight_check_c6.py)
LAUNCH_G = 2.5          # g's needed to call it a launch
# ---------------------------------------------------------

latch = servo.Servo(pwmio.PWMOut(board.A1, frequency=50))

baro = None
try:
    import adafruit_bmp280
    baro = adafruit_bmp280.Adafruit_BMP280_I2C(board.I2C(), address=0x76)
except Exception:          # no sensor or no library: timer only
    baro = None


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
        time.sleep(0.02)


def fly():
    latch.angle = LATCH_CLOSED
    cp.pixels.fill((30, 0, 0))
    # ---- wait on the pad ----
    hits = 0
    last_beep = time.monotonic()
    while hits < 5:                           # 5 readings in a row = 0.05 s of thrust
        if not cp.switch:
            return                            # disarmed
        hits = hits + 1 if g_force() > LAUNCH_G else 0
        if time.monotonic() - last_beep > 3:  # "I am armed" beep
            cp.play_tone(880, 0.05)
            last_beep = time.monotonic()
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
            break                             # timer
        time.sleep(0.01)
    # ---- deploy ----
    latch.angle = LATCH_OPEN
    cp.pixels.fill((0, 30, 0))
    print("deployed at %.1f s, max altitude %.0f m" % (time.monotonic() - t0, highest))
    while cp.switch:                          # beep so you can find it
        cp.play_tone(2000, 0.2)
        time.sleep(0.8)


while True:
    safe_mode()
    fly()
