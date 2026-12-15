// =====================================================================
//  "C6 Lite" servo-deploy rocket  -  parametric OpenSCAD model
//  One servo opens a clamshell nose to release the parachute.
//  Sized for an 18 mm C6-5 motor and a Circuit Playground Express.
//  Units: mm.  Z = 0 is the tail, +Z is toward the nose.
//
//  part = assembly | open | cutaway | fin_can | fin | tray | bay_tube |
//         crown | nose_shell | keeper | motor_cap
// =====================================================================

part    = "assembly";

/* [Airframe] */
OD      = 54;        // set by the 50.8 mm Circuit Playground board
wall    = 0.8;       // 2 perimeters with a 0.4 nozzle
clr     = 0.15;
fnb     = 120;

/* [Motor mount] */
motor_d   = 18;
motor_len = 70;
fc_h      = 84;      // fin can height

/* [Fins] */
fin_n     = 3;
fin_az0   = 45;      // azimuth of the first fin
fin_root  = 55;
fin_tip   = 40;
fin_span  = 78;
fin_sweep = 92;
fin_t     = 1.4;
fin_root_z = 58;
fin_slot  = 4;

/* [Nose] */
nose_cyl  = 8;
nose_len  = 75;

// ---------------- derived ----------------
R   = OD/2;
Ri  = R - wall;
Rs  = Ri - clr;
F        = fc_h - 7;         // tray floor (ejection-gas bulkhead)
tube_z   = fc_h + 2;         // bottom of the bay tube
ledge_z  = F + 14;           // the board sits here
deck_t   = 2.5;
floor_t  = 2.0;             // bulkhead thickness (takes the ejection-charge blast)
deck_top = ledge_z + 25;     // top face of the crown deck
tube_top = deck_top - deck_t;
z0       = deck_top + 8.2;   // nose-shell rim / hinge line

sv_l = 22.5; sv_w = 12.2; sv_h = 22.7;
sv_tab_z = 15.9; sv_tab_t = 2.5; sv_tab_l = 32.3; sv_hole = 27.8;
sv_off = 5.9; sv_boss_d = 11.8; sv_boss_h = 4; sv_spl_h = 3.2;

hp_x = R + 2.8;  hp_z = z0 + 3;          // hinge pivot
lug_az = 110;    lug_r = R + 3.4;
boss_az = [15, 135, 255];                // crown screws
usb_az = 45;     jst_az = 225;           // board orientation
mt_ri = motor_d/2 + 0.25;  mt_ro = mt_ri + 0.8;
cap_r = mt_ro + 2.8;                     // motor-cap screw radius

// ---------------- helpers ----------------
module ring(ro, ri, h) difference() {
    cylinder(r=ro, h=h, $fn=fnb);
    translate([0,0,-1]) cylinder(r=ri, h=h+2, $fn=fnb);
}
module radial_hole(az, z, d, r0, r1)
    rotate([0,0,az]) translate([r0,0,z]) rotate([0,90,0]) cylinder(d=d, h=r1-r0, $fn=20);
module both() { children(); rotate([0,0,180]) children(); }
module lug(z1, len) rotate([0,0,lug_az-90]) difference() {
    hull() {
        translate([0,lug_r,z1]) cylinder(d=7.2, h=len, $fn=32);
        translate([-3.6,R-0.8,z1]) cube([7.2,0.8,len]);
        if (z1 > 0) translate([-0.5,R-0.8,z1-9]) cube([1,0.6,1]);
    }
    translate([0,lug_r,z1-10]) cylinder(d=5.2, h=len+20, $fn=32);
    translate([0,0,z1-10]) cylinder(r=Ri, h=len+20, $fn=fnb);
}
module sg90() {
    color("RoyalBlue") {
        translate([-sv_off,-sv_w/2,-sv_h]) cube([sv_l,sv_w,sv_h]);
        translate([-sv_off-(sv_tab_l-sv_l)/2,-sv_w/2,-sv_h+sv_tab_z]) cube([sv_tab_l,sv_w,sv_tab_t]);
        cylinder(d=sv_boss_d, h=sv_boss_h, $fn=40);
    }
    color("white") cylinder(d=4.8, h=sv_boss_h+sv_spl_h, $fn=20);
}

// =====================================================================
//  FIN CAN   print: tail on the bed
// =====================================================================
module fin_can() difference() {
    union() {
        ring(R, Ri, fc_h);
        difference() {                                   // motor tube, 45 deg cone = thrust stop
            cylinder(r=mt_ro, h=motor_len+4, $fn=fnb);
            translate([0,0,-1]) cylinder(r=mt_ri, h=motor_len+1, $fn=fnb);
            translate([0,0,motor_len-0.01]) cylinder(r1=mt_ri, r2=mt_ri-2.5, h=2.5, $fn=fnb);
            translate([0,0,motor_len]) cylinder(r=mt_ri-2.5, h=10, $fn=fnb);
        }
        for (i=[0:fin_n-1]) rotate([0,0,fin_az0+i*360/fin_n]) {
            rotate([90,0,0]) linear_extrude(1.2, center=true) {      // spokes
                polygon([[mt_ro-0.3,0],[Ri+0.3,0],[Ri+0.3,12],[mt_ro-0.3,12]]);
                polygon([[mt_ro-0.3,motor_len-20],[Ri+0.3,motor_len-20+(Ri-mt_ro)],[Ri+0.3,motor_len+4],[mt_ro-0.3,motor_len+4]]);
            }
            for (sgn=[-1,1])                                          // fin slot rails
                translate([R-0.3, sgn*(fin_t/2+0.1+0.5)-0.5, 0]) cube([fin_slot+0.3, 1.0, fin_root_z+2]);
        }
        both() translate([cap_r,0,0]) cylinder(d=8, h=12, $fn=30);   // motor-cap screw bosses
        lug(0, 25);
    }
    both() translate([cap_r,0,-1]) cylinder(d=2.7, h=12, $fn=16);
    for (a=[90,270]) radial_hole(a, F+3.5, 3.4, Ri-1, R+1);
}
module fin2d() polygon([[R+0.1,fin_root_z],[R+fin_span,fin_root_z-fin_sweep],
                        [R+fin_span,fin_root_z-fin_sweep-fin_tip],[R+0.1,fin_root_z-fin_root]]);
module fin() linear_extrude(fin_t, center=true) fin2d();
// MOTOR CAP: holds the motor in against the ejection charge.  Two M3 screws.
// The centre hole clears the nozzle; the gas vent around the motor tube stays open.
module motor_cap() difference() {
    hull() {
        cylinder(r=mt_ro+1, h=2.4, $fn=60);
        both() translate([cap_r,0,0]) cylinder(d=9, h=2.4, $fn=30);
    }
    translate([0,0,-1]) cylinder(d=motor_d-4, h=5, $fn=40);
    both() translate([cap_r,0,-1]) cylinder(d=3.4, h=5, $fn=16);
}

// =====================================================================
//  TRAY  (bulkhead; battery sits on the floor, board sits on the 4 pads)
//  print: floor on the bed
// =====================================================================
module tray() difference() {
    union() {
        translate([0,0,F]) cylinder(r=Rs, h=floor_t, $fn=fnb);
        translate([0,0,F]) ring(Rs, Rs-1, 14);
        translate([0,0,fc_h]) ring(R, Rs-1, 2);
        intersection() {
            translate([0,0,F]) cylinder(r=Rs-0.5, h=14, $fn=fnb);
            for (a=[0,90,180,270]) rotate([0,0,a]) translate([Rs-4.6,-4,F]) cube([5,8,14]);
        }
    }
    for (a=[90,270]) radial_hole(a, F+3.5, 2.7, Rs-6, R+1);        // to the fin can
    for (a=[0,180])  radial_hole(a, tube_z+2.5, 2.7, Rs-6, R+1);   // to the bay tube
    rotate([0,0,jst_az]) translate([Rs-3,-6,tube_z]) cube([6,12,10]);   // battery-lead notch
}

// =====================================================================
//  BAY TUBE   print: bottom edge on the bed
// =====================================================================
module blister(grow) hull() {              // bulge that makes room for the battery plug
    translate([R-2, -8-grow, tube_z-1]) cube([8+grow, 16+2*grow, 12]);
    translate([R-2, -1, tube_z+19+grow]) cube([1, 2, 0.5]);
}
module bay_tube() {
    h = tube_top - tube_z;
    difference() {
        union() {
            translate([0,0,tube_z]) ring(R, Ri, h);
            for (a=boss_az) rotate([0,0,a]) intersection() {
                hull() {
                    translate([Ri-2.6,0,tube_top-10]) cylinder(d=7, h=10, $fn=24);
                    translate([Ri-0.5,-0.5,tube_top-17]) cube([0.5,1,1]);
                    translate([Ri-0.5,-4,tube_top-10]) cube([0.5,8,10]);
                }
                translate([0,0,tube_z]) cylinder(r=Ri+0.5, h=h, $fn=fnb);
            }
            rotate([0,0,jst_az]) intersection() {
                blister(0.8);
                translate([0,-50,tube_z]) cube([100,100,h]);
            }
            lug(tube_z+4, h-4);
        }
        for (a=boss_az) rotate([0,0,a]) translate([Ri-2.6,0,tube_top-9]) cylinder(d=2.7, h=10, $fn=16);
        for (a=[0,180]) radial_hole(a, tube_z+2.5, 3.4, Ri-1, R+1);
        rotate([0,0,jst_az]) difference() {                       // hollow the blister
            blister(0);
            translate([0,0,tube_z-2]) cylinder(r=Ri-2, h=40, $fn=fnb);
        }
        rotate([0,0,usb_az]) translate([Ri-2,-7,ledge_z-1.5]) cube([6,14,9.5]);   // USB window
    }
}

// =====================================================================
//  CROWN  (open "spider" deck: reach the buttons and switch through it)
//  print: deck on the bed
// =====================================================================
module crown() difference() {
    union() {
        translate([0,0,tube_top]) ring(R, Ri, z0-tube_top);
        translate([0,0,tube_top]) ring(R, Ri-3, deck_t);
        intersection() {
            translate([0,0,tube_top]) cylinder(r=R-0.1, h=deck_t, $fn=fnb);
            union() {
                translate([-8.4,-12.5,tube_top]) cube([16.8, R+12.5, deck_t]);    // servo bridge
                translate([-3,-R,tube_top]) cube([6, R, deck_t]);                 // strut (tie the cord here)
                for (a=boss_az) rotate([0,0,a]) translate([Ri-2.6,0,tube_top]) cylinder(d=10, h=deck_t, $fn=30);
            }
        }
        both() {                                                                  // hinge lugs
            translate([R-0.3,-3.8,tube_top]) cube([hp_x+2.5-R+0.3, 7.6, z0-tube_top]);
            translate([hp_x-2.5,-3.8,z0-0.01]) cube([5, 7.6, 3.01]);
            translate([hp_x,3.8,hp_z]) rotate([90,0,0]) cylinder(r=2.5, h=7.6, $fn=30);
        }
    }
    both() translate([hp_x,5,hp_z]) rotate([90,0,0]) cylinder(d=1.9, h=10, $fn=16);
    translate([-sv_w/2-0.2, -sv_off-0.3, tube_top-1]) cube([sv_w+0.4, sv_l+0.6, deck_t+2]);
    for (dy=[-sv_hole/2, sv_hole/2])
        translate([0, sv_l/2-sv_off+dy, tube_top-1]) cylinder(d=1.6, h=deck_t+2, $fn=12);
    for (a=boss_az) rotate([0,0,a]) translate([Ri-2.6,0,tube_top-1]) cylinder(d=3.4, h=deck_t+2, $fn=16);
}

// =====================================================================
//  NOSE SHELL  (print 2, rim on the bed)
// =====================================================================
function ogive_r(Rb, L, z) = let(rho=(Rb*Rb+L*L)/(2*Rb)) sqrt(rho*rho - z*z) - (rho - Rb);
module nose_body(Rb, L, cyl, n=48) rotate_extrude($fn=fnb)
    polygon(concat([[0,0],[Rb,0],[Rb,cyl]],
        [for (i=[1:n]) let(z=L*i/n) if (ogive_r(Rb,L,z) > 2.5) [ogive_r(Rb,L,z), cyl+z]],
        [[0, cyl+L-4]]));
// Serrated seam: the split line zig-zags so the two halves guide each other shut.
// [height above the rim, sideways offset].  Flat (0) where the tongues and pockets sit.
seam_pts = [[-1,0],[10,0],[14,2],[21,-2],[25,0],[42,0],[46,-2],[50,2],[53,0],[70,0],[73,2],[76,0],[nose_cyl+nose_len+2,0]];
module seam_side(sgn, ypos) xz_prism(concat(
    [for (q=seam_pts) [sgn*q[1]+0.15, z0+q[0]]], [[R+20, z0+nose_cyl+nose_len+2], [R+20, z0-1]]), ypos);
module hinge_parts() difference() {
    for (s=[-1,1]) translate([0, s*7, 0]) difference() {
        union() {
            translate([R-5,-2.5,z0]) cube([hp_x+3-R+5, 5, 3]);                 // knuckle base
            translate([hp_x,2.5,hp_z]) rotate([90,0,0]) cylinder(r=3, h=5, $fn=30);
            translate([R-5,-2.5,hp_z]) cube([hp_x-R+5, 5, 3]);
            translate([hp_x+2,-2.5,z0]) cube([4.6, 5, 4.5]);                   // band peg, solid down to the rim
            translate([hp_x+5.4,-2.5,z0]) cube([1.2, 5, 6.5]);                 // lip that keeps the band on
            hull() {                                                           // gusset that follows the curve
                translate([R-5, s > 0 ? 2.49 : -2.5, z0]) cube([hp_x+3-R+5, 0.01, 6]);
                translate([sqrt(R*R-14.5*14.5)-3, s > 0 ? 7.49 : -7.5, z0]) cube([3, 0.01, 6]);
            }
        }
        translate([hp_x,3,hp_z]) rotate([90,0,0]) cylinder(d=2.3, h=6, $fn=16);
    }
    translate([0,0,z0-0.01]) nose_body(Ri, nose_len-4*wall, nose_cyl);         // trim flush with the inside
}
module nose_half() {
    intersection() {
        union() { seam_side(1, true); seam_side(-1, false); }
        union() {
            translate([0,0,z0]) difference() {
                nose_body(R, nose_len, nose_cyl);
                translate([0,0,-0.01]) nose_body(Ri, nose_len-4*wall, nose_cyl);
            }
            translate([7,-1.5,z0]) cube([Ri-7+0.3, 3, 2.7]);            // latch finger
        }
    }
    hinge_parts();
}

// --- seam alignment: each shell has 2 tongues on one edge and 2 pockets on the other,
// so two identical shells lock into each other and line up as they close.
Li = nose_len - 4*wall;                                   // inner ogive length
function rin(h) = h <= nose_cyl ? Ri : ogive_r(Ri, Li, h - nose_cyl);   // inside radius at height h
module nose_in(a) translate([0,0,z0]) rotate_extrude($fn=fnb)           // inside surface, moved in by a
    polygon(concat([[0,0],[Ri-a,0],[Ri-a,nose_cyl]],
        [for (i=[1:48]) let(z=Li*i/48, r=ogive_r(Ri,Li,z)-a) if (r > 1) [r, nose_cyl+z]],
        [[0, nose_cyl+Li]]));
module xz_prism(pts, ypos) translate([0, ypos ? R+1 : 0, 0]) rotate([90,0,0]) linear_extrude(R+1) polygon(pts);
module ramp(h) translate([0,0,z0+h]) cylinder(r1=rin(h)+0.3, r2=0, h=rin(h)+0.3, $fn=fnb);  // 45 deg underside
seam_h = [28, 56];                                        // heights of the tongue/pocket pairs
module seam_tongue(h) { z1 = z0 + h;
    intersection() {
        difference() {
            union() {
                intersection() { nose_in(-0.2); translate([0.15,-50,0]) cube([10,100,400]); }
                intersection() { nose_in(0.2);  translate([-10,-50,0]) cube([10.15,100,400]); }
            }
            nose_in(1.4);
            ramp(h-1.55);
        }
        xz_prism([[3,z1-1.5],[0,z1-1.5],[0,z1],[-3.65,z1+3.65],[-3.65,z1+9.5],[-2.5,z1+11],[3,z1+11]], true);
    }
}
module seam_pocket(h) { zb = z0 + h - 2; zt = z0 + h + 13;
    difference() {
        intersection() {
            difference() { nose_in(-0.2); nose_in(2.9); }
            xz_prism([[5.6,zb],[5.6,zt],[0.6,zt],[0.6,zb+3.6],[4.2,zb]], false);
        }
        intersection() {
            difference() { nose_in(-1); nose_in(1.6); }
            translate([-10,-50,0]) cube([14.2,100,400]);
        }
        ramp(h-2.05);
    }
}
module nose_shell() {
    nose_half();
    for (h=seam_h) { seam_tongue(h); seam_pocket(h); }
}

// KEEPER: latch disc on the servo horn.  print flat
kp_z = z0 + 3.0;
module keeper() difference() {
    cylinder(r=11.5, h=3.6, $fn=60);
    translate([0,0,-1]) cylinder(d=7.6, h=6, $fn=30);
    for (s=[-1,1]) translate([s*10, 0, 1.8]) cube([9.5, 4.2, 6], center=true);
    translate([-20,-3.2,2.0]) cube([40, 6.4, 3]);
}

// =====================================================================
module electronics() {
    translate([0,0,z0-1.4]) rotate([0,0,90]) sg90();
    color("DimGray") translate([0,0,ledge_z]) cylinder(d=50.8, h=1.6, $fn=60);
    color("Silver") translate([-13,-10,F+floor_t+0.5]) cube([26,20,4]);
    color("Peru") cylinder(d=motor_d-0.4, h=motor_len, $fn=40);
}
module assembly(open=0) {
    color("DodgerBlue") fin_can();
    color("WhiteSmoke") for (i=[0:fin_n-1]) rotate([0,0,fin_az0+i*360/fin_n]) rotate([90,0,0]) fin();
    color("Gold") tray();
    color("WhiteSmoke") bay_tube();
    color("DodgerBlue") crown();
    for (a=[0,180]) rotate([0,0,a])
        translate([hp_x,0,hp_z]) rotate([0,open,0]) translate([-hp_x,0,-hp_z]) color("WhiteSmoke") nose_shell();
    color("Gold") translate([0,0,kp_z]) rotate([0,0,open>0?0:90]) keeper();
    color("Gold") translate([0,0,-2.4]) motor_cap();
    electronics();
}

if (part == "assembly") assembly();
else if (part == "open") assembly(open=75);
else if (part == "cutaway") difference() { assembly(); translate([-100,-200,-60]) cube([200,200,400]); }
else if (part == "fin_can") fin_can();
else if (part == "fin") translate([-R,-fin_root_z+fin_sweep+fin_tip,fin_t/2]) fin();
else if (part == "tray") translate([0,0,-F]) tray();
else if (part == "bay_tube") translate([0,0,-tube_z]) bay_tube();
else if (part == "crown") translate([0,0,-tube_top]) crown();
else if (part == "nose_shell") translate([-R/2,0,-z0]) nose_shell();
else if (part == "keeper") keeper();
else if (part == "motor_cap") motor_cap();
else if (part == "seam_check") intersection() { nose_shell(); rotate([0,0,180]) nose_shell(); }
else if (part == "seam_view") difference() { union() { color("WhiteSmoke") nose_shell(); color("Orange") rotate([0,0,180]) nose_shell(); } translate([-100,-100,z0+34]) cube([200,200,300]); }
