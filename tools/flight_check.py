#!/usr/bin/env python3
"""Mass, stability and altitude check for the servo-deploy rocket.

Reads the STL files to get printed mass, adds the electronics, then
 - finds the centre of gravity (CG)
 - finds the centre of pressure (CP) with the Barrowman equations
 - simulates a straight-up flight on a C6 and a D12

Run:  python3 tools/flight_check.py        (needs: pip install trimesh numpy)
Edit the numbers below after you weigh your real parts!
"""
import math, os, sys
import numpy as np, trimesh

HERE = os.path.dirname(os.path.abspath(__file__))
STL = os.path.join(HERE, "..", "stl")
PLA = 1.24          # g/cm^3
FILL = 0.92         # prints are a little lighter than a solid STL

# geometry (keep in step with cad/rocket.scad)
OD, Z0, NOSE = 58.0, 250.0, 118.0
LENGTH = Z0 + NOSE
FIN = dict(n=4, root=67, tip=45, span=75, sweep=100, z_root_le=72)    # fixed fins
CFIN = dict(n=2, root=40, tip=24, span=38, sweep=10, z_root_le=127)   # control fins

# printed parts: file, how many, Z of the part's origin in the rocket
# (fin and control_fin: Z of the centre instead)
PARTS = [("fin_can_%dmm", 1, 0), ("fin", 4, -6.0), ("sled", 1, 80), ("avionics_tube", 1, 92),
         ("crown", 1, Z0 - 10.7), ("nose_shell", 2, Z0), ("keeper", 1, Z0 + 3),
         ("control_fin", 2, 113.0), ("motor_clip", 1, 0)]
# bought parts: name, grams, Z of its centre
EXTRAS = [("fin servos x2", 21, 120), ("nose servo", 10.5, Z0 - 11),
          ("Circuit Playground Express", 9, 165), ("LiPo 350 mAh", 9, 200),
          ("barometer + wires", 4, 190), ("parachute + cord", 9, Z0 + 30),
          ("screws, pin, bands", 7, 150)]
MOTORS = {  # name: (mount mm, total g, propellant g, [(t, N), ...])
    "C6-5": (18, 25.8, 11.0, [(0, 0), (.03, 1), (.1, 6), (.19, 14.1), (.25, 9), (.3, 5),
                              (.35, 4.5), (1.8, 4.3), (1.86, 0)]),
    "D12-5": (24, 43.1, 21.1, [(0, 0), (.05, 3), (.2, 14), (.29, 29.7), (.33, 20), (.37, 12),
                               (.42, 10), (1.55, 9.5), (1.65, 0)]),
}

def dry_mass(mount):
    items = []
    for name, n, z in PARTS:
        f = (name % mount) if "%d" in name else name
        m = trimesh.load(os.path.join(STL, f + ".stl"))
        g = m.volume / 1000 * PLA * FILL * n
        zc = z if "fin" in f and "can" not in f else z + m.center_mass[2]
        items.append((f + (" x%d" % n if n > 1 else ""), g, zc))
    return items + EXTRAS

def fin_cn(f, d):
    r, s = d / 2, f["span"]
    cr, ct, xr = f["root"], f["tip"], f["sweep"]
    lf = math.hypot(s, xr + ct / 2 - cr / 2)                # mid-chord line
    cn = (1 + r / (s + r)) * 4 * f["n"] * (s / d) ** 2 / (1 + math.sqrt(1 + (2 * lf / (cr + ct)) ** 2))
    x = xr / 3 * (cr + 2 * ct) / (cr + ct) + (cr + ct - cr * ct / (cr + ct)) / 6
    return cn, f["z_root_le"] - x                            # CP height above the tail

def cp(include_control=False):
    cn_n, z_n = 2.0, LENGTH - 0.466 * NOSE
    parts = [(cn_n, z_n), fin_cn(FIN, OD)]
    if include_control:
        parts.append(fin_cn(CFIN, OD))
    return sum(c * z for c, z in parts) / sum(c for c, _ in parts)

def fly(mass_g, motor, cd=0.75, rod=1.0):
    _, mt, mp, curve = MOTORS[motor]
    t_, f_ = zip(*curve)
    area = math.pi * (OD / 2000) ** 2
    dt, t, h, v, off_rod, vmax = 0.001, 0, 0, 0, None, 0
    while True:
        thrust = float(np.interp(t, t_, f_)) if t < t_[-1] else 0
        m = (mass_g + mt - mp * min(t / t_[-1], 1)) / 1000
        a = (thrust - 0.5 * 1.2 * cd * area * v * abs(v)) / m - 9.81
        if h <= 0 and a < 0 and t < 0.3: a = 0
        v += a * dt; h += v * dt; t += dt; vmax = max(vmax, v)
        if off_rod is None and h >= rod: off_rod = v
        if v < 0 and t > 0.3: return h, t, off_rod or 0, vmax

if __name__ == "__main__":
    for motor, (mount, mt, mp, curve) in MOTORS.items():
        items = dry_mass(mount)
        dry = sum(g for _, g, _ in items)
        if motor == "C6-5":
            print("%-30s %6s %6s" % ("part", "grams", "Z mm"))
            for n, g, z in items: print("%-30s %6.1f %6.0f" % (n, g, z))
        total = dry + mt
        cg = (sum(g * z for _, g, z in items) + mt * 35) / total
        zcp = cp()
        h, t, vr, vm = fly(dry, motor)
        peak = max(f for _, f in curve)
        print("\n=== %s  (fin_can_%dmm) ===" % (motor, mount))
        print("lift-off mass %.0f g   CG %.0f mm, CP %.0f mm above tail -> margin %.1f calibers"
              % (total, cg, zcp, (cg - zcp) / OD))
        print("apogee %.0f m at %.1f s   speed leaving a 1 m rod %.1f m/s   top speed %.0f m/s"
              % (h, t, vr, vm))
