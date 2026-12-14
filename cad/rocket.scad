// =====================================================================
//  Servo-deploy model rocket  -  parametric OpenSCAD model
//  Clamshell nose (servo-released parachute) + two servo control fins
//  Units: mm.  Z = 0 is the tail, +Z is toward the nose.
//
//  Pick a part with  part = "...";  (or  openscad -D 'part="fin_can"')
//    assembly | open | cutaway | fin_can | fin | sled | avionics_tube | crown |
//    nose_shell | keeper | control_fin | motor_clip | plate
// =====================================================================

part    = "assembly";
motor_d = 18;        // 18 = A/B/C motors (C6),  24 = D12/E12

/* [Airframe] */
OD      = 58;        // body outside diameter
wall    = 0.8;       // body wall (2 perimeters with a 0.4 nozzle)
clr     = 0.15;      // radial clearance on sliding fits
fnb     = 120;       // facets on big cylinders

/* [Motor mount] */
motor_len = 70;      // C6 and D12 are both 70 mm long
fc_h      = 90;      // fin can height

/* [Fixed fins] */
fin_n     = 4;
fin_root  = 67;     // root chord (the edge glued into the slot)
fin_tip   = 45;
fin_span  = 75;
fin_sweep = 100;    // how far the tip leading edge sits behind the root leading edge
fin_t     = 1.6;
fin_root_z = 72;    // Z of the root leading edge
fin_slot  = 5;      // slot depth

/* [Control fins] */
cf_span   = 38;
cf_t      = 1.6;

/* [Nose] */
z0        = 250;     // Z of the nose-shell rim (hinge line)
nose_cyl  = 8;       // straight section at the base of the shells
nose_len  = 110;     // ogive length

// ---------------- derived ----------------
R   = OD/2;
Ri  = R - wall;
Rs  = Ri - clr;              // sled ring outside radius
sled_z   = fc_h - 10;        // sled floor (the ejection-gas bulkhead)
flange_z = fc_h;             // 2 mm flange sits between fin can and tube
tube_z   = fc_h + 2;         // bottom of the avionics tube
deck_t   = 2.5;
deck_top = z0 - 8.2;         // top face of the crown deck
tube_top = deck_top - deck_t;
spine_top = z0 - 26;

// SG90 / MG90 class micro servo
sv_l = 22.5; sv_w = 12.2; sv_h = 22.7;
sv_tab_z = 15.9; sv_tab_t = 2.5; sv_tab_l = 32.3; sv_hole = 27.8;
sv_off = 5.9;                // shaft distance from the near end of the case
sv_boss_d = 11.8; sv_boss_h = 4; sv_spl_h = 3.2;

// fin servos: shaft along +X, offset in Y, case-top just inside the wall
fs_y  = 1.2 + sv_w/2;                                   // 7.3
fs_x  = sqrt(Ri*Ri - pow(1.2 + sv_w, 2)) - 0.2;         // X of the case top
fs_zb = tube_z + 8 + 2.5 + (sv_tab_l - sv_l)/2;         // bottom of the case
fs_z  = fs_zb + sv_off;                                 // shaft height
pan_x1 = fs_x - (sv_h - sv_tab_z - sv_tab_t) - sv_tab_t; // tab seat face
pan_top = fs_zb + sv_l + 0.3 + 6;
cf_x0 = R + 0.4;             // inner face of the control-fin hub

// hinge
hp_x = R + 2.8;              // pivot X
hp_z = z0 + 3;               // pivot Z
band_z = hp_z - 32;          // rubber-band anchor screw

lug_az = 70;                 // launch lug azimuth
lug_r  = R + 3.4;

// ---------------- helpers ----------------
module ring(ro, ri, h) difference() {
    cylinder(r=ro, h=h, $fn=fnb);
    translate([0,0,-1]) cylinder(r=ri, h=h+2, $fn=fnb);
}
module radial_hole(az, z, d, r0, r1)
    rotate([0,0,az]) translate([r0,0,z]) rotate([0,90,0]) cylinder(d=d, h=r1-r0, $fn=20);

module lug(z1, len) rotate([0,0,lug_az-90]) difference() {
    hull() {
        translate([0,lug_r,z1]) cylinder(d=7.6, h=len, $fn=32);
        translate([-3.8,R-0.8,z1]) cube([7.6,0.8,len]);
        if (z1 > 0) translate([-0.5,R-0.8,z1-9]) cube([1,0.6,1]);
    }
    translate([0,lug_r,z1-10]) cylinder(d=5.2, h=len+20, $fn=32);
    translate([0,0,z1-10]) cylinder(r=Ri, h=len+20, $fn=fnb);
}

// SG90: origin on the shaft axis at the top of the case, shaft +Z, long axis +X
module sg90() {
    color("RoyalBlue") {
        translate([-sv_off,-sv_w/2,-sv_h]) cube([sv_l,sv_w,sv_h]);
        translate([-sv_off-(sv_tab_l-sv_l)/2,-sv_w/2,-sv_h+sv_tab_z]) cube([sv_tab_l,sv_w,sv_tab_t]);
        cylinder(d=sv_boss_d, h=sv_boss_h, $fn=40);
    }
    color("white") cylinder(d=4.8, h=sv_boss_h+sv_spl_h, $fn=20);
}
module fin_servo_place() translate([fs_x, fs_y, fs_z]) rotate([0,90,0]) rotate([0,0,180]) children();
module both() { children(); rotate([0,0,180]) children(); }

// =====================================================================
//  FIN CAN  (motor mount + 4 fixed fins)   print: tail on the bed
// =====================================================================
mt_ri = motor_d/2 + 0.25;
mt_ro = mt_ri + 0.8;
module fin_can() {
    difference() {
        union() {
            ring(R, Ri, fc_h);
            // motor tube with a 45 deg cone as the thrust stop
            difference() {
                cylinder(r=mt_ro, h=motor_len+5, $fn=fnb);
                translate([0,0,-1]) cylinder(r=mt_ri, h=motor_len+1, $fn=fnb);
                translate([0,0,motor_len-0.01]) cylinder(r1=mt_ri, r2=mt_ri-2.5, h=2.5, $fn=fnb);
                translate([0,0,motor_len]) cylinder(r=mt_ri-2.5, h=10, $fn=fnb);
            }
            // webs (in line with the fins)
            for (i=[0:fin_n-1]) rotate([0,0,45+i*360/fin_n])
                rotate([90,0,0]) linear_extrude(1.2, center=true) {       // two spoke sets, 45 deg undersides
                    polygon([[mt_ro-0.3,0],[Ri+0.3,0],[Ri+0.3,14],[mt_ro-0.3,14]]);
                    polygon([[mt_ro-0.3,motor_len-22],[Ri+0.3,motor_len-22+(Ri-mt_ro)],[Ri+0.3,motor_len+5],[mt_ro-0.3,motor_len+5]]);
                }
            // boss for the motor-clip screw
            rotate([0,0,0]) translate([mt_ro+2.8,0,0]) cylinder(d=8, h=12, $fn=30);
            // slot rails for the fins (fins are printed flat and glued in)
            for (i=[0:fin_n-1], sgn=[-1,1]) rotate([0,0,45+i*360/fin_n])
                translate([R-0.3, sgn*(fin_t/2+0.1+0.6)-0.6, 0]) cube([fin_slot+0.3, 1.2, fin_root_z+2]);
            lug(0, 30);
        }
        translate([mt_ro+2.8,0,-1]) cylinder(d=2.7, h=12, $fn=16);     // clip screw
        for (a=[0,120,240]) radial_hole(a, fc_h-5, 3.4, Ri-1, R+1);    // joint screws
    }
}

// FIN (print 4, flat on the bed).  Drawn in the rocket's (radius, Z) plane.
module fin2d() polygon([[R+0.1,fin_root_z],[R+fin_span,fin_root_z-fin_sweep],
                        [R+fin_span,fin_root_z-fin_sweep-fin_tip],[R+0.1,fin_root_z-fin_root]]);
module fin() linear_extrude(fin_t, center=true) fin2d();

module motor_clip() difference() {
    hull() { cylinder(d=9, h=2.4, $fn=30); translate([-(motor_d/2+1),0,0]) cylinder(d=7, h=2.4, $fn=30); }
    translate([0,0,-1]) cylinder(d=3.4, h=5, $fn=16);
}

// =====================================================================
//  SLED  (bulkhead + fin-servo mounts + board / battery plate)
//  print: floor on the bed
// =====================================================================
module sled_panel() {
    // mounting panel for the +X fin servo
    wy0 = 1.0; wy1 = 1.2 + sv_w + 0.3;
    difference() {
        translate([pan_x1-3, wy0, sled_z+1]) cube([3, 16.6-wy0, pan_top-sled_z-1]);
        translate([pan_x1-4, wy0-0.01, fs_zb-0.3]) cube([5, wy1-wy0, sv_l+0.6]);       // case window
        for (dz=[-sv_hole/2, sv_hole/2])
            translate([pan_x1-4, fs_y, fs_zb+sv_l/2+dz]) rotate([0,90,0]) cylinder(d=1.6, h=5, $fn=12);
        translate([pan_x1-4, 4, sled_z+5]) cube([5, 9.5, fs_zb-sled_z-14]);                // wire pass / lightening
    }
}
module sled() {
    difference() {
        union() {
            translate([0,0,sled_z]) cylinder(r=Rs, h=1.6, $fn=fnb);                    // bulkhead
            translate([0,0,sled_z]) ring(Rs, Rs-1.0, 20);
            translate([0,0,flange_z]) ring(R, Rs-1.0, 2);                              // flange
            // screw pads
            intersection() {
                translate([0,0,sled_z]) cylinder(r=Rs-0.5, h=30, $fn=fnb);
                union() {
                    for (a=[0,120,240]) rotate([0,0,a]) translate([Rs-4.6,-4,sled_z]) cube([5,8,9.5]);
                    for (a=[90,270])    rotate([0,0,a]) translate([Rs-4.6,-4,sled_z]) cube([5,8,20]);
                }
            }
            // spine plate
            translate([-24,-0.8,sled_z]) cube([48,1.6,spine_top-sled_z]);
            both() sled_panel();
        }
        for (a=[0,120,240]) radial_hole(a, fc_h-5, 2.7, Rs-6, R+1);
        for (a=[90,270])    radial_hole(a, tube_z+4, 2.7, Rs-6, R+1);
        // zip-tie / rubber-band slots in the board area
        for (x=[-18,-6,6,18], z=[pan_top+4 : 17 : spine_top-14])
            translate([x-2,-2,z]) cube([4,4,12]);
        // lightening holes low in the spine
        for (x=[-18,-6,6,18], z=[sled_z+6, sled_z+24, sled_z+42]) translate([x-2.5,-2,z]) cube([5,4,13]);
    }
}

// =====================================================================
//  AVIONICS TUBE   print: either end on the bed
// =====================================================================
module avionics_tube() {
    h = tube_top - tube_z;
    difference() {
        union() {
            translate([0,0,tube_z]) ring(R, Ri, h);
            // bosses for the crown screws
            for (a=[45:90:359]) rotate([0,0,a]) intersection() {
                hull() {
                    translate([Ri-2.6,0,tube_top-18]) cylinder(d=7, h=18, $fn=24);
                    translate([Ri-0.5,-0.5,tube_top-28]) cube([0.5,1,1]);
                    translate([Ri-0.5,-4,tube_top-18]) cube([0.5,8,18]);
                }
                translate([0,0,tube_z]) cylinder(r=Ri+0.5, h=h, $fn=fnb);
            }
            // pads for the rubber-band anchor screws
            for (a=[0,180]) rotate([0,0,a]) intersection() {
                hull() {
                    translate([Ri-3,-4,band_z-4]) cube([3.5,8,8]);
                    translate([Ri-0.5,-0.5,band_z-9]) cube([0.5,1,1]);
                }
                translate([0,0,tube_z]) cylinder(r=Ri+0.5, h=h, $fn=fnb);
            }
            lug(150, 30);
        }
        for (a=[45:90:359]) rotate([0,0,a]) translate([Ri-2.6,0,tube_top-14]) cylinder(d=2.7, h=15, $fn=16);
        for (a=[0,180]) radial_hole(a, band_z, 2.7, Ri-4, R+1);
        for (a=[90,270]) radial_hole(a, tube_z+4, 3.4, Ri-1, R+1);
        // notches that drop over the fin-servo shafts
        both() translate([R-8, fs_y-6.2, tube_z-1]) cube([12, 12.4, fs_z+6.2-tube_z+1]);
    }
}

// =====================================================================
//  CROWN  (nose base: latch-servo deck + hinge lugs)   print: deck down
// =====================================================================
module crown() {
    difference() {
        union() {
            translate([0,0,tube_top]) cylinder(r=R, h=deck_t, $fn=fnb);
            translate([0,0,tube_top]) ring(R, Ri, z0-tube_top);
            // hinge lugs (centre knuckle)
            both() {
                translate([R-0.3,-3.8,tube_top]) cube([hp_x+2.5-R+0.3, 7.6, z0-tube_top]);
                translate([hp_x-2.5,-3.8,z0-0.01]) cube([5, 7.6, 3.01]);
                translate([hp_x,3.8,hp_z]) rotate([90,0,0]) cylinder(r=2.5, h=7.6, $fn=30);
            }
        }
        both() translate([hp_x,5,hp_z]) rotate([90,0,0]) cylinder(d=1.9, h=10, $fn=16);   // pin
        // latch servo: shaft on the axis, long side along +Y
        translate([-sv_w/2-0.2, -sv_off-0.3, tube_top-1]) cube([sv_w+0.4, sv_l+0.6, deck_t+2]);
        for (dy=[-sv_hole/2, sv_hole/2])
            translate([0, sv_l/2-sv_off+dy, tube_top-1]) cylinder(d=1.6, h=deck_t+2, $fn=12);
        for (a=[45:90:359]) rotate([0,0,a]) translate([Ri-2.6,0,tube_top-1]) cylinder(d=3.4, h=deck_t+2, $fn=16);
        // shock-cord tie holes
        for (x=[-5,5]) translate([x,-19,tube_top-1]) cylinder(d=4, h=deck_t+2, $fn=20);
    }
}

// =====================================================================
//  NOSE SHELL  (print 2, rim on the bed)   modelled for the +X side
// =====================================================================
function ogive_r(Rb, L, z) = let(rho=(Rb*Rb+L*L)/(2*Rb)) sqrt(rho*rho - z*z) - (rho - Rb);
module nose_body(Rb, L, cyl, n=48) rotate_extrude($fn=fnb)
    polygon(concat([[0,0],[Rb,0],[Rb,cyl]],
        [for (i=[1:n]) let(z=L*i/n) if (ogive_r(Rb,L,z) > 2.5) [ogive_r(Rb,L,z), cyl+z]],
        [[0, cyl+L-4]]));
module nose_shell() {
    intersection() {
        translate([0.15,-R-10,z0-1]) cube([R+20, 2*R+20, nose_cyl+nose_len+2]);
        union() {
            translate([0,0,z0]) difference() {
                nose_body(R, nose_len, nose_cyl);
                translate([0,0,-0.01]) nose_body(Ri, nose_len-4*wall, nose_cyl);
            }
            // latch finger: a bar on the rim that reaches in under the keeper disc
            translate([7,-1.5,z0]) cube([Ri-7+0.3, 3, 2.7]);
            // stiffening rib up the middle of the shell
            intersection() {
                translate([0,-0.8,z0]) cube([R, 1.6, nose_cyl+nose_len-20]);
                translate([0,0,z0]) difference() {
                    nose_body(R-0.3, nose_len, nose_cyl);
                    translate([0,0,-0.01]) nose_body(Ri-2, nose_len-4*wall, nose_cyl);
                }
            }
            // hinge knuckles + rubber-band pegs
            for (s=[-1,1]) translate([0, s*7, 0]) {
                difference() {
                    union() {
                        translate([R-0.6,-2.5,z0]) cube([hp_x+3-R+0.6, 5, 3]);
                        translate([hp_x,2.5,hp_z]) rotate([90,0,0]) cylinder(r=3, h=5, $fn=30);
                        translate([R-0.6,-2.5,hp_z]) cube([hp_x-R+0.6, 5, 3]);
                        hull() {                                   // peg
                            translate([hp_x+2,-2,hp_z-1.5]) cube([4.6,4,3]);
                            translate([hp_x+2,-2,z0]) cube([0.5,4,1]);
                        }
                        hull() {                                   // lip
                            translate([hp_x+5.4,-2,hp_z-1.5]) cube([1.2,4,5]);
                            translate([hp_x+4,-2,hp_z-1.5]) cube([1,4,1]);
                        }
                    }
                    translate([hp_x,3,hp_z]) rotate([90,0,0]) cylinder(d=2.3, h=6, $fn=16);
                }
            }
        }
    }
}

// =====================================================================
//  KEEPER  (latch disc that sits on the nose-servo horn)  print: flat
// =====================================================================
kp_z = z0 + 3.0;
module keeper() difference() {
    cylinder(r=11.5, h=3.6, $fn=60);
    translate([0,0,-1]) cylinder(d=7.6, h=6, $fn=30);
    for (s=[-1,1]) translate([s*10, 0, 1.8]) cube([9.5, 4.2, 6], center=true);   // release notches
    translate([-20,-3.2,2.0]) cube([40, 6.4, 3]);                                // horn channel
}

// =====================================================================
//  CONTROL FIN  (print 2, hub face on the bed)
//  local frame: +Z outward along the servo shaft, +X toward the nose
// =====================================================================
module control_fin() {
    hub_h = 3.6;
    difference() {
        union() {
            cylinder(d=18, h=hub_h, $fn=50);
            translate([-23,-5,0]) cube([23,10,hub_h]);
            cylinder(d=7.6, h=hub_h+cf_span, $fn=30);                       // screwdriver tube
            rotate([90,0,0]) linear_extrude(cf_t, center=true)
                polygon([[14,hub_h-0.01],[4,hub_h+cf_span],[-20,hub_h+cf_span],[-26,hub_h-0.01]]);
        }
        translate([0,0,-1]) cylinder(d=7.4, h=2.9+1, $fn=30);               // horn hub
        translate([-21,-3.2,-1]) cube([21,6.4,2.9+1]);                      // horn arm
        translate([0,0,-1]) cylinder(d=5, h=hub_h+cf_span+2, $fn=24);       // screwdriver access
    }
}
module control_fin_place() translate([cf_x0, fs_y, fs_z]) rotate([0,90,0]) rotate([0,0,180]) children();

// =====================================================================
//  ASSEMBLY
// =====================================================================
module electronics() {
    both() fin_servo_place() sg90();
    translate([0,0,z0-1.4]) rotate([0,0,90]) sg90();
    // Circuit Playground Express
    color("DimGray") translate([0,1.2,pan_top+2+25.4]) rotate([-90,0,0]) cylinder(d=50.8, h=1.6, $fn=60);
    // LiPo
    color("Silver") translate([-13,-9,spine_top-40]) cube([26,7.5,36]);
    // motor
    color("Peru") translate([0,0,-3]) cylinder(d=motor_d-0.4, h=motor_len, $fn=40);
}
module assembly(open=0) {
    color("OrangeRed") fin_can();
    color("WhiteSmoke") for (i=[0:fin_n-1]) rotate([0,0,45+i*360/fin_n]) rotate([90,0,0]) fin();
    color("Gold") sled();
    color("WhiteSmoke", 0.95) avionics_tube();
    color("OrangeRed") crown();
    for (a=[0,180]) rotate([0,0,a])
        translate([hp_x,0,hp_z]) rotate([0,open,0]) translate([-hp_x,0,-hp_z]) color("WhiteSmoke") nose_shell();
    color("Gold") translate([0,0,kp_z]) rotate([0,0,open>0?0:90]) keeper();
    color("OrangeRed") both() control_fin_place() control_fin();
    color("Gold") translate([mt_ro+2.8,0,-2.4]) motor_clip();
    electronics();
}

if (part == "assembly") assembly();
else if (part == "open") assembly(open=70);
else if (part == "cutaway") difference() { assembly(); translate([-100,-200,-10]) cube([200,200,400]); }
else if (part == "fin_can") fin_can();
else if (part == "sled") translate([0,0,-sled_z]) sled();
else if (part == "avionics_tube") translate([0,0,-tube_z]) avionics_tube();
else if (part == "crown") translate([0,0,-tube_top]) crown();
else if (part == "nose_shell") translate([-R/2,0,-z0]) nose_shell();
else if (part == "keeper") keeper();
else if (part == "control_fin") control_fin();
else if (part == "motor_clip") motor_clip();
else if (part == "fin") translate([-R,-fin_root_z+fin_sweep+fin_tip,fin_t/2]) fin();
else if (part == "internals") { sled(); electronics(); crown(); translate([0,0,kp_z]) rotate([0,0,90]) keeper(); }
