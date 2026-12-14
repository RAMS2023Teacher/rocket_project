#!/usr/bin/env python3
"""Mass, stability and altitude check for the C6 Lite rocket.
Run:  python3 tools/flight_check_c6.py     (needs: pip install trimesh numpy)
Weigh your real parts and edit the numbers below."""
import os
import flight_check as fc

fc.STL = os.path.join(fc.HERE, "..", "stl_c6")
fc.OD, Z0, fc.NOSE = 54.0, 124.2, 83.0
fc.LENGTH = Z0 + fc.NOSE
fc.FIN = dict(n=3, root=55, tip=40, span=78, sweep=92, z_root_le=58)
FIN_CENTRE_Z = -12.0
fc.PARTS = [("fin_can", 1, 0), ("fin", 3, FIN_CENTRE_Z), ("tray", 1, 77), ("bay_tube", 1, 86),
            ("crown", 1, Z0 - 10.7), ("nose_shell", 2, Z0), ("keeper", 1, Z0 + 3), ("motor_cap", 1, -2.4)]
fc.EXTRAS = [("servo", 10, Z0 - 11), ("Circuit Playground Express", 9, 92),
             ("LiPo 150 mAh", 5, 81), ("wires", 2, 100),
             ("parachute + cord", 6, Z0 + 25), ("screws, pins, bands", 5.5, 90)]

if __name__ == "__main__":
    motor = "C6-5"
    _, mt, mp, curve = fc.MOTORS[motor]
    items = fc.dry_mass(18)
    print("%-30s %6s %6s" % ("part", "grams", "Z mm"))
    for n, g, z in items: print("%-30s %6.1f %6.0f" % (n, g, z))
    dry = sum(g for _, g, _ in items)
    total = dry + mt
    cg = (sum(g * z for _, g, z in items) + mt * 35) / total
    zcp = fc.cp()
    h, t, vr, vm = fc.fly(dry, motor)
    print("\nprinted parts %.0f g, everything without motor %.0f g" % (sum(g for n, g, _ in items[:8]), dry))
    print("lift-off mass %.0f g  (Estes max for a C6-5: 113 g)" % total)
    print("CG %.0f mm, CP %.0f mm above tail -> margin %.1f calibers" % (cg, zcp, (cg - zcp) / fc.OD))
    print("apogee %.0f m at %.1f s   speed leaving a 1 m rod %.1f m/s   top speed %.0f m/s" % (h, t, vr, vm))
    print("motor ejection charge fires at %.1f s" % (curve[-1][0] + 5))
