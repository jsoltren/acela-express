// Amtrak Acela Express, the power car of the first generation (Alstom/Bombardier, 1998-2001), numbers 2000 to 2039.
// Parametric HO model for 3D printing, made for a 0.4 mm nozzle. Output is in millimeters. The coaches are in acela.scad; what both share, in shared.scad.
//
// Prototype dimensions are in INCHES and pass through s(). Mechanical things (walls, clearances, screws) are in real MILLIMETERS.
//
// Axes: X along the car, Y across, Z up from top of rail. X = 0 is the tip of the nose.
// Four parts make the body: the nose cone, printed standing on its back so that its layers run around it, up to the seam in front of the cab
// where the real one has a joint too; the shell, printed standing on the edge above the red stripe; the chassis with the skirts, printed upside
// down; and the inside, with the cab. The nose does not open. The pantographs go on pegs on the roof.

include <shared.scad>

/* [What to render] */
part = "assembly_power"; // [assembly_power, assembled_power, shell_power, nose, chassis_power, interior_power, truck_power, truck_power_metal, wheels_power, wheels_power_hollow, pantograph_down, pantograph_up]
plate_angle = -45;

/* [Hidden] */
wheel_d = 11.66;                             // 40 in tread

// ---- Prototype dimensions (inches) ----
// [B] = published by Bombardier, [D] = measured from the drawings in the same data sheet, [P] = from photographs, [S] = simplified for printing. See RESEARCH.md.
Lp      = 827;     // body, tip of the nose to the rear end; the published 69' 7 3/8" is to the middle of the gap behind it  [B][D]
H       = 172;     // over the roof grilles; published: 14' 2" to the roof [B][D]
z_floor = 57.75;   //                                                 [B]
trucks  = [219.8, 642.8];                                           // 35' 3" apart  [B][D]
wheelb  = 112;     // 9' 4"                                           [B]
x_seam  = 66;                        // joint between the nose cone and the cab     [D][P]
// Nose and cab, traced from the side view and the plan and smoothed. Each line is one cross-section, made of an upper and a lower half, both
// superellipses: [x, half width, lowest point, height of the widest point, highest point, exponent below, exponent above]
stations = [
  [0,9.00,28.0,31.0,34.0,2.20,2.20],
  [0.25,10.56,27.3,31.2,35.1,2.21,2.20],
  [0.6,12.53,26.4,31.4,36.6,2.21,2.21],
  [1,14.58,25.5,31.7,38.0,2.22,2.21],
  [1.5,16.92,24.6,32.0,39.5,2.23,2.22],
  [2.2,19.77,23.5,32.5,41.2,2.24,2.23],
  [3,22.65,22.5,33.0,43.0,2.26,2.24],
  [4,25.50,21.5,33.7,45.0,2.28,2.25],
  [5,27.58,20.7,34.3,46.8,2.30,2.26],
  [6.5,30.09,19.7,35.4,49.3,2.33,2.28],
  [8,32.01,18.8,36.5,51.6,2.36,2.30],
  [9.5,33.49,18.0,37.6,53.8,2.39,2.32],
  [11,34.70,17.3,38.8,55.9,2.42,2.34],
  [13,36.13,16.7,40.5,58.5,2.46,2.37],
  [15,37.53,16.2,42.0,61.0,2.50,2.40],
  [17,38.86,15.8,43.4,63.5,2.54,2.43],
  [19,40.07,15.5,44.7,66.1,2.58,2.46],
  [21.5,41.45,15.1,46.2,69.1,2.64,2.50],
  [24,42.70,14.7,47.5,72.1,2.69,2.54],
  [26.5,43.82,14.4,48.5,75.0,2.75,2.58],
  [29,44.84,14.1,49.5,77.8,2.80,2.62],
  [31.5,45.76,13.9,50.4,80.6,2.85,2.66],
  [34,46.59,13.7,51.2,83.2,2.90,2.70],
  [36.5,47.37,13.5,51.9,85.8,2.94,2.74],
  [39,48.09,13.4,52.5,88.2,2.98,2.78],
  [42,48.90,13.3,53.1,91.0,3.03,2.83],
  [45,49.68,13.3,53.7,93.7,3.07,2.88],
  [48,50.44,13.2,54.3,96.2,3.12,2.93],
  [51,51.20,13.1,54.8,98.5,3.16,2.98],
  [54,51.94,13.1,55.2,100.8,3.19,3.02],
  [57,52.67,13.1,55.7,102.9,3.23,3.07],
  [60,53.38,13.0,56.2,105.0,3.26,3.12],
  [63,54.07,13.0,56.7,107.1,3.28,3.16],
  [66,54.73,13.0,57.2,109.1,3.30,3.20],
  [69,55.37,13.0,57.7,111.2,3.31,3.24],
  [72,55.98,13.0,58.2,113.2,3.33,3.28],
  [75.5,56.65,13.0,58.9,115.6,3.34,3.32],
  [79,57.28,13.0,59.5,118.0,3.36,3.36],
  [82.5,57.86,13.0,60.1,120.4,3.37,3.41],
  [86,58.40,13.0,60.7,122.8,3.38,3.45],
  [90,58.97,13.0,61.4,125.5,3.39,3.49],
  [94,59.49,13.0,62.0,128.3,3.40,3.53],
  [98,59.96,13.0,62.7,131.0,3.40,3.58],
  [102,60.39,13.0,63.3,133.7,3.40,3.62],
  [106,60.77,13.0,63.9,136.4,3.40,3.66],
  [110,61.11,13.0,64.5,139.0,3.40,3.71],
  [114,61.41,13.0,65.1,141.6,3.40,3.75],
  [118,61.67,13.0,65.7,144.2,3.40,3.79],
  [122,61.90,13.0,66.2,146.8,3.40,3.83],
  [126,62.10,13.0,66.8,149.3,3.40,3.87],
  [130,62.26,13.0,67.3,151.7,3.40,3.91],
  [134,62.39,13.0,67.9,154.0,3.40,3.95],
  [138,62.50,13.0,68.4,156.3,3.40,3.99],
  [142,62.50,13.0,68.9,158.4,3.40,4.03],
  [146,62.50,13.0,69.5,160.4,3.40,4.07],
  [150,62.50,13.0,70.0,162.2,3.40,4.10],
  [154,62.50,13.0,70.6,163.9,3.40,4.14],
  [158,62.50,13.0,71.2,165.3,3.40,4.17],
  [162,62.50,13.0,71.9,166.6,3.40,4.21],
  [166,62.50,13.0,72.5,167.7,3.40,4.25],
  [170,62.50,13.0,73.2,168.5,3.40,4.29],
  [175,62.50,13.0,73.9,169.2,3.40,4.34],
  [180,62.50,13.0,74.5,169.6,3.40,4.37],
  [185,62.50,13.0,74.9,169.6,3.40,4.39],
  [190,62.50,13.0,75.0,169.5,3.40,4.40],
  [195,62.50,13.0,75.0,169.1,3.40,4.40],
  [200,62.50,13.0,75.0,168.6,3.40,4.40],
  [207,62.50,13.0,75.0,167.8,3.40,4.40],
  [214,62.50,13.0,75.0,167.0,3.40,4.40],
  [222,62.50,13.0,75.0,166.4,3.40,4.40]
];
zf    = s(z_floor);
z_cb  = zf - floor_t;               // chassis underside, mm
z_cbi = s_in(z_cb);
z_piv = 11.6;                       // truck pivot, mm
xa    = s(wheelb)/2;
x_fr  = x_seam + 4.2;               // inside of the front wall of the shell
x_re  = Lp - 7.2;                   // inside of the rear wall
recess = .9;                        // the rear wall lies this far inside the end of the shell, mm
boss  = [5.2, 7.4, 5.0];            // shell screw blocks: width, inner edge from the center, height, mm
x_scr = [104, 797];  y_scr = 9.6;   // shell screws: inches from the nose, mm from the center line

// ================= Body =================
n_half = 40;                        // points along each half of a cross-section
function pw(v, p) = pow(abs(v), p);
// Cross-section i, moved in by g mm. The top gives way lengthwise too, by as much as its slope asks for
function slope(i, c) = let(a=stations[max(0,i-1)], b=stations[min(len(stations)-1,i+1)]) (b[c]-a[c])/(b[0]-a[0]);
function ring_pts(i, g=0) = let(t=stations[i], gi=s_in(g), w=t[1]-gi*sqrt(1+pow(slope(i,1),2)), zt=t[4]-gi*sqrt(1+pow(slope(i,4),2)), zb=t[2]+gi, zm=t[3])
  [for (j=[0:4*n_half-1]) let(a=j*90/n_half, c=cos(a), n=sin(a), up=n>=0, p=up?t[6]:t[5], h=up?zt-zm:zm-zb)
    [s(t[0]), s(w*sign(c)*pw(c,2/p)), s(zm+h*sign(n)*pw(n,2/p))]];
last = len(stations)-1;
module skinned(g=0, from=0) {
  m = 4*n_half;  r = [for (i=[from:last]) ring_pts(i, g)];  k = len(r);  end = [for (q=r[k-1]) [s(Lp), q[1], q[2]]];
  pts = concat([for (q=r) each q], end);
  polyhedron(pts, concat([[for (j=[0:m-1]) j]], [for (i=[0:k-1], j=[0:m-1]) each [[i*m+j, (i+1)*m+j, (i+1)*m+(j+1)%m], [i*m+j, (i+1)*m+(j+1)%m, i*m+(j+1)%m]]], [[for (j=[m-1:-1:0]) k*m+j]]), convexity=6);
}
// The body moved out by g, above height zb (mm)
module body(g=0, zb=s(z_sill)) intersection() { skinned(-g); translate([-5,-50,zb]) cube([400,100,100]); }
// How wide the body is at a height, at station i
function half_at(i, z) = let(t=stations[i], up=z>=t[3], p=up?t[6]:t[5], h=up?t[4]-t[3]:t[3]-t[2]) t[1]*pow(1-pow(min(1,abs(z-t[3])/h),p),1/p);
sill_y = [for (i=[0:last]) if (stations[i][0]>=x_seam-1) [stations[i][0], half_at(i, z_sill)]];
// Inside of the shell in plan, below the floor: what the chassis has to pass through. c: how far inside of that
module plan(c=0) intersection() {
  offset(delta=-wall-c) polygon(concat([for (q=sill_y) [s(q[0]),-s(q[1])]], [[s(Lp),-s(sill_y[len(sill_y)-1][1])],[s(Lp),s(sill_y[len(sill_y)-1][1])]], [for (i=[len(sill_y)-1:-1:0]) [s(sill_y[i][0]),s(sill_y[i][1])]]));
  translate([s(x_fr)+c,-30]) square([s(x_re-x_fr)-2*c,60]);
}
y_pl = s(sill_y[len(sill_y)-1][1])-wall;
module at_end(i) if (i==0) children(); else translate([s(Lp),0,0]) mirror([1,0,0]) children();

// Ceiling: as on the coaches, flat in the middle and rising at 30 degrees from the sides, solid up to the roof, to print with a single line of supports.
// In the cab the roof rises by itself up to this height. plates/make_plates.py reads the numbers down to rise
z_pan = 143;  y_pan = 36;  rise = 30;
module above_2d(up=0) translate([0,up]) scale(s(1)) let(w=70, zw=z_pan-(w-y_pan)*tan(rise)) polygon([[w,190],[-w,190],[-w,zw],[-y_pan,z_pan],[y_pan,z_pan],[w,zw]]);
module room(g=0) difference() {                              // inside of the shell above the floor
  intersection() { skinned(wall+g); inch([x_fr,x_re], [-80,80], [z_floor,190]); }
  along([0,Lp]) above_2d(-g);
}
module cavity() {
  room();
  translate([0,0,-1]) linear_extrude(zf+1+.6) plan();
  for (i=[0:4]) translate([0,0,-1]) linear_extrude(s(z_sill)+1+foot*(1-i/5)) plan(-foot*(i+.5)/5);                     // the cut back foot
}

// ================= 2D outlines =================
module door_2d() rbox(207.5, 229.5, z_floor-3, 132.6, 2);
rails = [203, 233.5];
module side_win_2d(g=0) offset(delta=g) offset(s(2)) offset(delta=-s(2)) polygon([[114,123],[112.5,130],[118,135.5],[141,142],[146,134]]*s(1));             // [P]
module belt_2d() polygon([[60,107],[172,149.5],[182,141.5],[30,78]]*s(1));                                              // dark blue band   [D]
module panes_2d(g=0) for (k=[-1,1]) scale([1,k]) offset(delta=g) offset(s(3)) offset(delta=-s(3)) polygon([[74,2.6],[127,2.6],[126,34],[74,40]]*s(1));   // windshield, from above  [D][P]
module diamond(d, h) rotate([0,-90,0]) rotate(45) translate([0,0,h/2-e]) cube([d,d,h], center=true);

// ================= Nose cone =================
pegs = [[-9, 62], [9, 62], [0, 88]];                          // y in mm, z in inches: they set the cone on the shell
lamps = [[-25.7,100], [-9.8,100.8], [9.8,100.8], [25.7,100]];                                        // y, z   [D]
module nose_all() difference() {
  union() {
    intersection() { skinned(); inch([-1,x_seam], [-80,80], [0,130]); }
    plow();
  }
  // hatch over the coupler: only its joints
  difference() {
    union() { inch([31.5,33], [-80,80], [0,82]);  difference() { inch([-1,33], [-80,80], [80.6,82]); } }
    skinned(.3);
  }
  for (l=lamps) {                                                                                    // headlights: bores with a lens at the bottom
    translate([s(62.5),s(l[0]),s(l[1])]) rotate([0,-90,0]) difference() { cylinder(d=s(10.5), h=20); translate([0,0,-s(3)]) sphere(d=s(12)); }
  }
  difference() {                                                                                     // ditch lights: sunk, with a lens
    both_sides() offset(s(1.5)) offset(delta=-s(1.5)) polygon([[43,40],[59,48],[62.5,46],[61,38.5]]*s(1));
    skinned(.8);
    for (k=[-1,1]) side(k) translate([s(58),s(51),s(42.8)]) rotate([90,0,0]) cylinder(d=s(5.5), h=4, center=true);
  }
}
module nose() difference() {
  nose_all();
  for (p=pegs) translate([s(x_seam)+e,p[0],s(p[1])]) diamond(3.3, 3.6);
}
module plow_2d() polygon([[34,40],[36,44],[60,48],[88,48],[88,-48],[60,-48],[36,-44],[34,-40]]*s(1));
module plow() intersection() { translate([0,0,s(5.5)]) linear_extrude(s(10)) plow_2d();  inch([30,x_seam], [-60,60], [0,40]); }

// ================= Shell =================
z_deck = 150;                                                 // floor of the open part of the roof, between the side fairings  [P]
y_well = 38.5;                                                // half width of it
box_x  = [274,540];                                           // cooling equipment, with grilles on its slanted sides   [D]
ins    = [[236,-14],[236,14],[258,-20],[258,6]];              // insulators in front of it   [P][S]
heads  = [[626,1],[679,-1]];                                  // pantographs: middle of the head when lowered, and which way its knee points (1: forward)   [D]
module roof_cut() {                                           // what the fairings leave open
  difference() {
    inch([222,Lp+5], [-y_well,y_well], [z_deck,200]);
    along(box_x) translate([-50,0]) square(100);
  }
  translate([0,50,0]) rotate([90,0,0]) linear_extrude(100) {  // toward the rear the fairings come down
    polygon([[772,167],[784,162.7],[792,159],[799,157],[808,155.3],[Lp+5,155.3],[Lp+5,190],[772,190]]*s(1));
    for (h=heads) translate([s(h[0]),s(164)]) circle(d=s(22));                                     // notches for the horns of the lowered pantographs
  }
}
module box_2d() scale(s(1)) polygon([[-55,140],[-54.5,146],[-34,171],[-33,H],[33,H],[34,171],[54.5,146],[55,140]]);
module cooling() difference() {
  intersection() { along(box_x) box_2d(); along(box_x) above_2d(); }                                 // not below the ceiling, or it starts in midair there
  for (k=[-1,1]) side(k) for (i=[0:7]) along([box_x[0]+3,box_x[1]-3]) translate([s(37)+i*.72,s(167.5)-i*.72*1.22]) rotate(-50.7) translate([-.2,-.35]) square([.42,1.5]);
  for (x=[box_x[0]+66:67:box_x[1]-10]) translate([s(x)-.2,-s(33),s(H)-.3]) cube([.4,s(66),1]);
  translate([s(box_x[0])-1,-.3,s(H)-.3]) cube([s(box_x[1]-box_x[0])+2,.6,1]);
}
module insulator(h=3.6, d=2.2) for (i=[0:3]) translate([0,0,i*h/4]) { cylinder(d1=d-.7, d2=d, h=h/8+e, $fn=32); translate([0,0,h/8]) cylinder(d1=d, d2=d-.7, h=h/8+e, $fn=32); }
// Pegs for the pantographs: four insulators each. Their places from the middle of the head, toward the knee
pan_ix = [13,49];  pan_iy = 20;  pan_h = 1.7;                 // inches, inches, height of the insulators in mm
module pan_pegs() for (h=heads, x=pan_ix, k=[-1,1]) translate([s(h[0]-h[1]*x),k*s(pan_iy),s(z_deck)-e]) {
  cylinder(d1=1.7, d2=2.4, h=pan_h/2, $fn=32);  translate([0,0,pan_h/2-e]) cylinder(d1=2.4, d2=1.7, h=pan_h/2+e, $fn=32);  cylinder(d=1.0, h=pan_h+1.0, $fn=24); }
module ribs_2d() intersection() {                             // stainless side panel, ribbed from top to bottom
  translate([s(248),s(78.6)]) square([s(368),s(52.4)]);
  for (i=[0:120]) translate([s(249)+i*.95,0]) square([line,60]);
}
module trim() {
  intersection() {
    body(relief);
    union() {
      both_sides() { ribs_2d(); difference() { translate([s(246.5),s(77)]) square([s(371),s(55.5)]); translate([s(248),s(78.6)]) square([s(368),s(52.4)]); } }
      along([190,Lp-3]) for (k=[-1,1]) translate([k*s(62)-2,s(142)-.25]) square([4,.5]);            // edge between the side and the fairings
      both_sides() ring(line) door_2d();
      along([Lp-4,Lp]) square(200, center=true);
    }
  }
  intersection() { body(.6); both_sides() for (x=rails) translate([s(x)-.35,s(64)]) square([.7,s(51)]); }    // handrails
  intersection() { body(relief); both_sides() for (x=[592,650]) rbox(x-7, x+27, 41, 49, 1); }
}
module seams() difference() {                                 // engraved: joints between the panels, and hatches
  union() {
    inch([183.5,184.9], [-80,80], [0,142]);
    inch([686,687.4], [-80,80], [0,142]);  inch([805,806.4], [-80,80], [0,157]);
    both_sides() { ring(-.4) offset(s(2)) offset(delta=-s(2)) polygon([[68,56.6],[96.5,56.6],[96.5,90],[68,85.5]]*s(1));                   // sand hatches
      for (q=[[72.5,71],[113,91]]) translate([s(q[0]),s(q[1])]) difference() { circle(d=s(7)); circle(d=s(7)-.8); }
      ring(-.4) polygon([[88,111],[92,120],[107,127],[107,118.5]]*s(1));  ring(-.4) rbox(770, 783, 104, 119, 1.5); }
    for (x=[320,430,520,600,700]) inch([x,x+1.4], [-80,80], [143.5,190]);
  }
  body(-.3, 0);
}
module mounts() {
  intersection() {                                            // ledges over the floor, and screw blocks
    difference() { intersection() { skinned(wall-.3); inch([x_fr-1,x_re+1], [-80,80], [z_floor,100]); }  translate([0,0,-1]) linear_extrude(100) plan(.55); }
    union() { for (x=[[130,196],[250,330],[380,460],[510,590],[640,720]]) inch(x, [-70,70], [z_floor,z_floor+3.5]); }
  }
  intersection() {
    skinned(wall-.3);
    for (x=x_scr, k=[-1,1]) side(k) translate([s(x)-boss[0]/2,boss[1],zf]) cube([boss[0],20,boss[2]]);
  }
}
module screw_holes() for (x=x_scr, k=[-1,1]) translate([s(x),k*y_scr,zf-e]) cylinder(d=screw_pilot, h=z_cb+screw_l-zf+.4);
module rear_frame() intersection() {                          // frame of the diaphragm; there is no way through to the power car
  difference() {
    translate([s(Lp)-recess-.2,-s(27),s(z_sill)]) cube([recess+.2+s(4),s(54),s(140-z_sill)]);
    translate([s(Lp)-1.0,-s(22),zf]) cube([10,s(44),s(134-z_floor)]);
  }
}
module shell() difference() {
  union() {
    difference() {
      union() { intersection() { union() { body(); trim(); } inch([x_seam,Lp], [-80,80], [z_sill,200]); } }
      cavity();
      seams();
      roof_cut();
      along([box_x[0],box_x[1]]) difference() { translate([-50,s(143)]) square([100,50]); box_2d(); }
      intersection() { linear_extrude(100) panes_2d(); inch([x_fr+.5,180], [-80,80], [90,200]); }    // windshield
      difference() { linear_extrude(100) panes_2d(.4); body(-.3, 0); }
      both_sides() side_win_2d();  difference() { both_sides() side_win_2d(.45); body(-.3, 0); }
      difference() { both_sides() door_2d(); body(-.5, 0); }
      difference() { both_sides() for (z=[72,110]) rbox(214, 221, z-4, z+4, .5); body(-.9, 0); }       // latches of the door
      translate([s(Lp)-recess,-50,0]) cube([10,100,100]);
    }
    intersection() { rim(); body(relief); }
    cooling();
    for (p=ins) translate([s(p[0]),s(p[1]),s(z_deck)-e]) insulator();
    pan_pegs();
    for (p=pegs) translate([s(x_seam)+.1,p[0],s(p[1])]) diamond(3.0, 3.2);
    rear_frame();
    intersection() { mounts(); inch([x_seam+1,Lp-1], [-80,80], [z_floor,190]); }
  }
  screw_holes();
}
module rim() difference() {                                   // around the rear end; the wall lies inside it
  inch([Lp-4,Lp], [-80,80], [z_sill,155.3]);
  skinned(.85);
}

// ================= Chassis =================
// Floor, skirts, and the belly under the nose, which is solid. Everything below the red stripe is dark gray. In front the stripe drops toward the nose, so
// the skirt there is silver above it: painted
op_f = [-76.8, 71.2];  op_r = [-74.8, 75.2];                   // openings for the trucks, at the top of the skirt; they widen toward the bottom   [D]
module truck_opening_2d(i) let(t=trucks[i], o=i==0?op_f:op_r) polygon([[t+o[0],60],[t+o[0],z_sill],[t+o[0]-21,20],[t+o[0]-21,-5],[t+o[1]+14,-5],[t+o[1]+14,20],[t+o[1],z_sill],[t+o[1],60]]*s(1));
module below(zt=s(z_sill)-gap_sk) intersection() { skinned(); inch([x_seam+.9,Lp], [-80,80], [20.5,60]); translate([0,-50,0]) cube([400,100,zt]); }
module bevel() for (i=[0:4]) translate([0,0,s(z_sill)-gap_sk-.6+i*.12]) linear_extrude(.13) difference() { square([800,100], center=true); difference() { plan(-wall+.06+i*.11); translate([-5,-50]) square([5+s(x_seam)+.06+i*.11,100]); } }      // the skirts start on the collar: no line of the first layer hangs outside of it
module skirts() difference() {
  union() {
    difference() { below(); difference() { skinned(wall-.1); inch([x_seam,126], [-80,80], [0,60]); }  inch([126,Lp+9], [-40,40], [0,60]); bevel(); }
    intersection() { skinned(); inch([x_seam+.9,122], [-80,80], [8,z_sill-1]); }                     // the belly
    collar();
    intersection() { translate([0,0,s(z_sill)-1]) linear_extrude(z_cb-s(z_sill)+1.1) plan(clr);  inch([x_seam,126], [-80,80], [0,100]); }      // solid up to the floor: turned over, nothing to bridge
  }
  both_sides() for (i=[0,1]) truck_opening_2d(i);
  difference() {
    for (x=[88,300.5,380,470,560]) inch([x,x+1.4], [-80,80], [0,z_sill]);
    skinned(.3);
  }
}
// From the floor down and out through the foot of the shell to the skirts
module collar() difference() {
  union() {
    translate([0,0,s(z_sill)-2.2]) linear_extrude(z_cb-s(z_sill)+2.3) plan(clr);
    for (i=[0:4]) translate([0,0,s(z_sill)-2.2]) linear_extrude(2.2-.15+foot*(1-i/5)-.1) plan(.1-foot*(i+.5)/5);
    translate([0,0,s(z_sill)-2.2]) linear_extrude(2.2-gap_sk) plan(-foot);
  }
  translate([0,0,-1]) linear_extrude(60) plan(1.9);
  inch([x_re-20,Lp+5], [-52,52], [0,70]);                                                            // open at the rear, for the coupler
}
module ebox(k, x, y, z0, z1=z_cbi+.5) side(k) inch(x, y, [z0,z1]);
module equipment() {                                                                                 // [S], after the dark shape under the skirts in the data sheet
  for (k=[-1,1]) {
    ebox(k, [312,372], [10,42], 14);  ebox(k, [380,470], [10,43], 13);  ebox(k, [478,546], [10,42], 13);
    for (x=[392:15:460]) ebox(k, [x,x+2.5], [42,45], 14.5, 26);
  }
  inch([308,548], [-10.5,10.5], [34,z_cbi+.5]);                                                      // center spine: not on the real car, stiffens the floor
  for (x=[309,376,474,547]) for (k=[-1,1]) ebox(k, [x-2,x+2], [8,54], 32);                            // ribs, out to the skirts
}
x_coup = s(Lp)-x_pin;
module chassis() difference() {
  union() {
    translate([0,0,z_cb]) linear_extrude(floor_t) plan(clr);
    intersection() { translate([0,0,-1]) linear_extrude(30) plan(clr); union() {
      for (t=trucks) translate([s(t),0,0]) truck_gear();
      equipment();
      translate([s(Lp)-15,-5.2,z_coup]) cube([15,10.4,z_cb-z_coup+.2]);                              // coupler pad
    } }
    skirts();
    intersection() { translate([0,0,s(5.5)]) linear_extrude(s(10)) plow_2d();  inch([x_seam+.9,100], [-60,60], [0,40]); }
  }
  for (t=trucks) translate([s(t),0,z_piv-1]) cylinder(d=screw_pilot, h=4.7);
  translate([x_coup,0,z_coup-1]) cylinder(d=screw_pilot, h=screw_l+.2-coup_t+1);
  for (x=x_scr, k=[-1,1]) translate([s(x),k*y_scr,0]) { cylinder(d=screw_clear, h=40); translate([0,0,-1]) cylinder(d=screw_head+.4, h=z_cb+1); }
}
y_spr = 12.4;                                                  // springs of the truck, mm from the center line
module truck_gear() {
  socket(z_piv, z_cb);
  for (k=[-1,1]) side(k) hull() for (i=[-1,1]) translate([i*2.1,y_spr-.4,z_piv+.45]) cylinder(d1=3.6, d2=4.2, h=z_cb-z_piv-.45+.2);
}

// ================= Interior =================
// One tray, printed flat without supports: the cab, and behind it a machinery room of which little shows. No drawing of the inside was found: the cab follows what photos show through the windshield, the cabinets are made up   [S]
yw = 14.4;  i_fl = .6;  part_t = .85;
module at_floor(x=0) translate([s(x),0,zf]) children();
module cab_seat(y) at_floor(140) translate([0,s(y),0]) {
  cylinder(d=s(9), h=s(12), $fn=32);
  translate([-s(10),-s(10),0]) hull() { translate([s(6),s(6),s(8)]) cube([s(8),s(8),.1]); translate([0,0,s(15)]) cube([s(20),s(20),s(4)]); }
  translate([s(6),-s(9.5),s(15)]) hull() { cube([s(5),s(19),s(4)]); translate([s(4),0,s(28)]) cube([s(4),s(19),.5]); }
}
module furniture() {
  at_floor() {
    hull() { translate([s(73),-20,0]) cube([s(14),40,s(33)]);  translate([s(73),-20,0]) cube([s(20),40,s(24)]); }          // desk across the cab, under the windshield
    for (y=[-24,24]) translate([s(80),s(y-13),s(20)]) cube([s(6),s(26),s(17)]);                                        // instruments
  }
  for (y=[-24,24]) cab_seat(y);
  at_floor(184) for (k=[-1,1]) side(k) translate([0,s(11),0]) cube([part_t,yw,45]);                                  // rear wall of the cab, with a doorway
  at_floor(238) for (k=[-1,1]) side(k) translate([0,s(11),0]) cube([part_t,yw,45]);
  for (k=[-1,1], x=[[244,318],[322,430],[434,520],[524,600],[606,688],[694,772]]) at_floor() side(k) difference() {         // cabinets along both sides
    translate([s(x[0]),s(12),0]) cube([s(x[1]-x[0]),yw-s(12),s(68)]);
    for (d=[x[0]+26:26:x[1]-8]) translate([s(d),s(11),s(4)]) cube([.45,s(1)+.35,s(60)]);
  }
}
module interior() difference() {
  union() {
    intersection() { furniture(); room(.35); linear_extrude(100) intersection() { plan(.4); translate([-5,-yw-e]) square([400,2*yw+2*e]); } }
    translate([0,0,zf]) linear_extrude(i_fl) intersection() { plan(.4); translate([-5,-yw]) square([400,2*yw]); }
  }
  for (x=x_scr, k=[-1,1]) side(k) translate([s(x)-boss[0]/2-.4,boss[1]-.4,zf-1]) cube([boss[0]+.8,20,40]);    // screw blocks
}

// ================= Truck =================
// After photos of 2005 and 2030: a fabricated frame that dips between the wheels, journal boxes in front of it with vertical dampers over them, and a
// traction rod along the side. Brake discs on the faces of the wheels   [P][S]
module power_frame_2d() mx() offset(.4) offset(-.8) offset(.4)
  polygon([[-.5,z_piv],[4.6,z_piv],[xa+2.4,z_piv],[xa+3.0,z_piv-.9],[xa+3.0,wheel_d/2+1.0],[xa+2.4,3.6],[xa-2.4,3.6],[xa-3.4,wheel_d/2+1.4],[xa-5.2,wheel_d/2+1.8],[8.4,3.4],[-.5,3.0]]);
module power_face() { za=wheel_d/2;
  mx() translate([xa,y_fr[1]-e,za]) rotate([-90,0,0]) { cylinder(d1=5.8, d2=4.6, h=.7); cylinder(d1=3.6, d2=3.0, h=y_cap-y_fr[1]); }           // journal box
  mx() translate([xa-.2,y_fr[1]+.05,0]) { translate([0,0,za+2.2]) cylinder(d=1.5, h=z_piv-za-2.2, $fn=24); translate([0,0,z_piv-1.7]) cylinder(d=1.9, h=1.7, $fn=24); }         // damper
  for (i=[-1,1]) translate([i*7.6,y_fr[1]-e,5.6]) cube([1.4,.7,z_piv-5.6], center=false);
  translate([-6.5,y_fr[1]+.1,6.4]) rotate([0,90,0]) cylinder(d=1.6, h=11, $fn=32);                                                                 // traction rod
  translate([3.4,y_fr[1]-e,4.9]) cube([2.4,1.1,3.0]);
  hull() for (i=[-1,1]) translate([i*2.1,y_spr-.2,z_piv-2.6]) { cylinder(d1=3.0, d2=3.4, h=.6); translate([0,0,2.2]) cylinder(d=3.4, h=.4); }        // secondary springs
}
module truck(jd=journal_d, grip=clip_grip, land=.25) truck_core(z_piv, wheel_d, xa, jd, grip, land) { power_frame_2d(); power_face(); }

// ================= Pantographs =================
// Faiveley single-arm type, simplified. X = 0 at the middle of the head when it is down, the knee toward +X; z = 0 at the top of the insulators.
// Both kinds go on the same pegs, in either place. pantograph_down is one flat piece. pantograph_up is three flat pieces that plug together: base,
// arm (printed lying on its side), and head
z_ins = s(z_deck)+pan_h;
module bar2d(a, b, w=1.1) hull() for (p=[a,b]) translate(p*s(1)) circle(d=w, $fn=24);
module peg_holes() for (x=pan_ix, k=[-1,1]) translate([s(x),k*s(pan_iy),-1]) cylinder(d=1.3, h=4, $fn=24);
module base_2d() for (k=[-1,1]) scale([1,k]) {
  bar2d([pan_ix[0],pan_iy], [pan_ix[1],pan_iy], 1.3);  for (x=pan_ix) { bar2d([x,0], [x,pan_iy], 1.3); translate([s(x),s(pan_iy)]) circle(d=2.8, $fn=32); }
}
module head_2d(x=0) for (k=[-1,1]) scale([1,k]) { for (i=[-1,1]) { bar2d([x+i*5.5,0], [x+i*5.5,26], 1.1); bar2d([x+i*5.5,26], [x,38], 1.1); } bar2d([x-5.5,17], [x+5.5,17], 1.1); }
module pantograph_down() difference() {
  union() {
    linear_extrude(1.2) { base_2d(); bar2d([pan_ix[0],0], [66,0], 2.0); for (k=[-1,1]) bar2d([66,k*1.5], [5.5,k*5], 1.1); bar2d([66,-3.5], [66,3.5], 1.8); }
    linear_extrude(1.8) head_2d();
    translate([s(38),-s(5),0]) cube([s(14),s(10),2.4]);                                             // air cylinder
  }
  peg_holes();
}
arm_t = 1.6;  slot_w = arm_t+.2;                                // thickness of the arm, and of the slots for it
p_foot = [pan_ix[0]+4,0];  p_knee = [62,39];  p_top = [3,74];   // the arm raised: foot, knee, top; inches over the insulators
module arm_2d() {
  bar2d(p_foot+[0,2.5], p_knee, 1.9);  bar2d(p_knee, p_top, 1.6);  translate(p_knee*s(1)) circle(d=2.6, $fn=32);
  bar2d(p_foot+[9,4], p_knee+[3,-7], .9);  bar2d(p_knee+[3,-7], p_knee, 1.2);                        // rod beside the lower arm
  translate([s(p_foot[0])-1.6,0]) square([4.6,2.4]);  translate([s(p_foot[0])-.8,-1.25]) square([3.0,1.4]);          // foot, with the tab for the base
  translate([s(p_top[0])-1.5,s(p_top[1])-.3]) square([3.0,1.2]);  translate([s(p_top[0])-1.0,s(p_top[1])]) square([2.0,2.0]);      // and the tab for the head
}
module pan_base() difference() {
  linear_extrude(1.2) { base_2d(); hull() for (x=[pan_ix[0],pan_ix[0]+18]) translate([s(x),0]) circle(d=4.4, $fn=32); bar2d([pan_ix[0],0],[pan_ix[1],0],2.4); }
  peg_holes();
  translate([s(p_foot[0])-.8-.1,-slot_w/2,-1]) cube([3.2,slot_w,5]);
}
module pan_head() difference() {
  linear_extrude(1.2) { head_2d(0); hull() for (y=[-1,1]) translate([0,y*.8]) square([s(11),2.8], center=true); }
  translate([-1.1,-slot_w/2,-1]) cube([2.2,slot_w,5]);
}
module pantograph_up() {                                        // on the plate
  pan_base();
  translate([0,s(pan_iy)+4,0]) linear_extrude(arm_t) arm_2d();
  translate([s(82),0,0]) pan_head();
}
module pan_raised() {                                           // put together
  pan_base();
  translate([0,arm_t/2,1.2]) rotate([90,0,0]) linear_extrude(arm_t) arm_2d();
  translate([s(p_top[0]),0,1.2+s(p_top[1])+.9]) pan_head();
}
module pan_at(i) translate([s(heads[i][0]),0,z_ins]) scale([-heads[i][1],1,1]) children();       // the arm is symmetrical, so mirroring it changes nothing

// ================= Output =================
pre = "";  fresh = "";
gear = "";  swing = [0,6,12];  lower = [1,3,6,10];
module the_shell()    if (pre=="" || fresh=="shell") shell(); else import(str(pre, "/shell_power.nef3"));
module the_chassis()  if (pre=="" || fresh=="chassis") chassis(); else import(str(pre, "/chassis_power.nef3"));
module the_interior() if (pre=="" || fresh=="interior") interior(); else import(str(pre, "/interior_power.nef3"));
module trucks_on(a=0) for (i=[0,1]) translate([s(trucks[i]),0,0]) rotate(a) children();
module axles() for (i=[-1,1]) translate([i*xa,0,wheel_d/2]) children();
module on_axle() if (gear=="hollow") hollow_wheelset(wheel_d); else if (gear=="metal") metal_wheelset(wheel_d); else wheelset(wheel_d, true);
module running() { if (gear=="metal") truck(metal_d); else truck(); axles() on_axle(); }
module the_running() if (pre=="" || fresh=="running") running(); else import(str(pre, "/running_power", gear=="" ? "" : "_", gear, ".nef3"));
module assembly() {
  color("silver") { the_shell(); nose(); }
  color("#444") the_chassis();
  color("#456") the_interior();
  color("#a33") { pan_at(0) pantograph_down(); pan_at(1) pan_raised(); }
  trucks_on() { color("#333") truck(); color("#987") axles() wheelset(wheel_d, true); }
}
module assembled() {
  the_shell();
  translate([.02,0,0]) nose_all();
  translate([0,0,.02]) the_chassis();
  translate([0,0,-.01]) the_interior();
  translate([0,0,-.02]) { pan_at(0) pantograph_down(); pan_at(1) { pan_raised(); translate([s(p_foot[0])+.4,0,.5]) cube([3.6,2.2,1], center=true); translate([s(p_top[0]),0,1.2+s(p_top[1])+1.4]) cube([2.4,2.2,.8], center=true); } }
  trucks_on() translate([0,0,.03]) {
    truck();
    axles() { wheelset(wheel_d, true); for (k=[-1,1]) translate([0,k*(tr_y-1.1),0]) rotate([90,0,0]) cylinder(d=journal_d+.6, h=1.2, center=true); }
  }
}
module diag() rotate(plate_angle) translate([-s(Lp)/2,0,0]) children();
function is(name) = part == name;
if (has(part, "assembly_"))       assembly();
else if (has(part, "assembled_")) assembled();
else if (has(part, "save_shell")) render() shell();
else if (has(part, "save_chassis")) render() chassis();
else if (has(part, "save_interior")) render() interior();
else if (has(part, "save_running")) render() running();
else if (is("shell_power"))    diag() translate([0,0,-s(z_sill)]) the_shell();
else if (is("chassis_power"))  diag() rotate([180,0,0]) translate([0,0,-zf]) the_chassis();
else if (is("interior_power")) diag() translate([0,0,-zf]) the_interior();
else if (is("nose"))           rotate([0,90,0]) translate([-s(x_seam),0,-s(60)]) nose();
else if (is("truck_power"))         rotate([180,0,0]) translate([0,0,-z_piv]) truck();
else if (is("truck_power_metal"))   rotate([180,0,0]) translate([0,0,-z_piv]) truck(metal_d, .23, 0);
else if (is("wheels_power"))        wheels(wheel_d, true);
else if (is("wheels_power_hollow")) wheels_hollow(wheel_d);
else if (is("pantograph_down"))     pantograph_down();
else if (is("pantograph_up"))       pantograph_up();
// interference checks: each should come out empty
else if (is("check_power_chassis"))  intersection() { union() { the_shell(); nose(); } translate([0,0,-.02]) the_chassis(); }
else if (is("check_power_insert"))   intersection() { union() { the_shell(); nose(); } for (z=[1,3]) translate([0,0,-z]) the_chassis(); }
else if (is("check_power_nose"))     intersection() { the_shell(); translate([-.02+push,0,0]) nose(); }
else if (is("check_power_interior")) touch() { translate([0,0,.02]) the_interior(); the_shell(); the_chassis(); }
else if (is("check_power_lower"))    for (z=lower) intersection() { the_shell(); translate([0,0,-z]) the_interior(); }
else if (is("check_power_swing"))    for (a=swing) touch() { trucks_on(a) the_running(); translate([0,0,.02]) the_chassis(); the_shell(); }
else if (is("check_power_axles"))    intersection() { if (gear=="metal") truck(metal_d); else truck(); axles() on_axle(); }
else if (is("check_power_screws"))   touch() {
  union() {
    for (x=x_scr, k=[-1,1]) translate([s(x),k*y_scr,z_cb]) screw();
    for (t=trucks) translate([s(t),0,z_seat(z_piv)]) screw();
    translate([x_coup,0,z_coup-coup_t]) screw();
  }
  the_shell();  the_chassis();  the_interior();  trucks_on() truck();
}
// pantographs on their pegs, down and up, at both places; and the parts of the raised one in each other
else if (is("check_power_pan"))      for (i=[0,1]) touch() { translate([0,0,.02+push]) pan_at(i) { pantograph_down(); pan_raised(); } the_shell(); }
else if (is("check_power_arm"))      intersection() { translate([0,arm_t/2,1.2+.01]) rotate([90,0,0]) linear_extrude(arm_t) arm_2d(); union() { pan_base(); translate([s(p_top[0]),0,1.2+s(p_top[1])+.92]) pan_head(); } }
else if (is("check_power_glue"))     check_glue(wheel_d);
