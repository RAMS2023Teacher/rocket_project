# Nose cone latch test for the Circuit Playground Express (CircuitPython)
# Save this as code.py on the board.  Needs the adafruit_motor library in lib.
#
# Wiring:  servo orange -> A1    servo red -> VOUT    servo brown -> GND
#
# Press button A: the latch turns and the nose opens.  Press again to lock it.

import time
import board
import pwmio
from adafruit_motor import servo
from adafruit_circuitplayground import cp

LATCH_CLOSED = 0     # angle that holds the nose shut (change if yours is off)
LATCH_OPEN = 90      # angle that lets the nose open

latch = servo.Servo(pwmio.PWMOut(board.A1, frequency=50))
closed = True
latch.angle = LATCH_CLOSED
cp.pixels.fill((0, 0, 20))           # blue = locked

while True:
    if cp.button_a:
        closed = not closed
        if closed:
            latch.angle = LATCH_CLOSED
            cp.pixels.fill((0, 0, 20))
        else:
            latch.angle = LATCH_OPEN
            cp.pixels.fill((0, 30, 0))   # green = open
        time.sleep(0.4)              # wait so one press counts once
    time.sleep(0.02)
