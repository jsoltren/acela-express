// Amtrak Acela Express in HO (1:87.1): what the coaches (acela.scad) and the power car (power.scad) have in common:
// scale, screws, wheels, the running gear's mechanics, couplers. Nothing to render here, except the couplers, through acela.scad.
//
// Prototype dimensions are in INCHES and pass through s().
// Mechanical things (walls, clearances, screws) are in real MILLIMETERS.

/* [Printing] */
scale_ratio = 87.1;
wall   = 1.3;    // shell thickness
clr    = 0.25;   // chassis-to-shell clearance, per side
line   = 0.45;   // narrowest raised or engraved line
relief = 0.35;   // height of raised trim

/* [Hardware] */
journal_d   = 3.6;   // what turns in the truck: the printed axle
clip_grip   = 0.32;  // truck: how much narrower than the axle the mouth of its bearings is. More holds the axle tighter; over .4 the clips may break
axle_fit    = 0.02;  // how much wider than the axle the recess in the back of a wheel is, where it grips. Settled in print, among -0.06, -0.02, 0.02, and 0.06; 0.12 was too loose. It leaves room for axles that are a hair wider at the end with the brim
axle_press  = -0.02; // the same for the tighter wheels, with two dots, which may hold without glue. Every car's plate has both kinds
wheel_hole  = 1.8;   // wheels_hollow: hole through each wheel. The screw cuts into it
axle_bore   = 2.0;   // wheels_hollow: bore of the axle. It prints narrower, so an M2 self-tapping screw grips
hub_out     = -0.7;  // wheels_hollow: where the screw head sits, from the face of the wheel: sunk, to clear the side frames of the truck
metal_d     = 2.38;  // shaft of a bought HO wheelset between its wheels, for truck_metal: 3/32 in. Some have 2.0 mm: measure yours.
screw_l     = 6;     // all screws are M2 x 6 with a pan head 5 mm across
screw_pilot = 1.7;   // hole that the thread cuts into
screw_clear = 2.4;   // hole that it passes through
screw_head  = 5.7;   // room for the head

/* [Hidden] */
$fn = 64;
e = 0.01;
function s(in) = in * 25.4 / scale_ratio;
function s_in(mm) = mm * scale_ratio / 25.4;
function has(a, w) = len([for (i=[0:1:len(a)-len(w)]) if ([for (j=[0:len(w)-1]) a[i+j]] == [for (c=w) c]) 1]) > 0;

z_sill = 41;                        // where shell and chassis meet, inches: bottom edge of the red stripe, where the color changes from silver to gray  [M]
z_coup = 11.52;                     // coupler pads, mm: for a Kadee-type box near NMRA height, or for the couplers below
x_pin  = 7;                         // coupler screw, mm from the end of the body
floor_t = 2.0;                      // chassis thickness, mm
gap_sk = .15;                       // between the shell and the skirts below it, mm
foot   = .6;                        // the inside of the bottom edge of the shell is cut back by this much at 45 degrees, mm, and the skirts reach out into it

// ---- Helpers ----
function unit(v) = v/norm(v);
function cr(a,b) = a[0]*b[1]-a[1]*b[0];
function ctrl(a,da,b,db) = abs(cr(da,db))<1e-4 ? (a+b)/2 : a + da*cr(b-a,db)/cr(da,db);
// Smooth curve through points, which starts straight at the first two and ends level
facet_deg = 4;                      // the curve turns by at most about this much from one facet to the next
function curve(p) = let(n=len(p),
    d=[for (i=[0:n-1]) i==0 ? unit(p[1]-p[0]) : i==n-1 ? [-1,0] : let(a=p[i]-p[i-1], b=p[i+1]-p[i]) unit(a*norm(b)/norm(a) + b*norm(a)/norm(b))])
  concat([for (i=[0:n-2]) let(a=p[i], b=p[i+1], da=d[i], db=d[i+1], c=ctrl(a,da,b,db), m=max(1, ceil(acos(min(1,da*db))/facet_deg)))
      for (j=[0:m-1]) let(t=j/m) a*(1-t)*(1-t)+c*2*t*(1-t)+b*t*t], [p[n-1]]);
module along_mm(x) translate([x[0],0,0]) rotate([90,0,90]) linear_extrude(x[1]-x[0]) children();
module along(x) along_mm([s(x[0]),s(x[1])]) children();
module rrect(w, h, r) offset(r) offset(-r) square([w,h], center=true);
module rbox(x0, x1, z0, z1, r) translate([s((x0+x1)/2), s((z0+z1)/2)]) rrect(s(x1-x0), s(z1-z0), s(r));
module both_sides() rotate([90,0,0]) linear_extrude(60, center=true) children();
module one_side(k) translate([0,k*15,0]) rotate([90,0,0]) linear_extrude(30, center=true) children();
module ring(t) difference() { offset(t) children(); children(); }
module inch(x, y, z) translate([s(x[0]),s(y[0]),s(z[0])]) cube([s(x[1]-x[0]),s(y[1]-y[0]),s(z[1]-z[0])]);
module side(k) scale([1,k,1]) children();
module mx() for (i=[-1,1]) scale([i,1,1]) children();
module rod(a, b, d) hull() { translate(a*s(1)) sphere(d=d, $fn=24); translate(b*s(1)) sphere(d=d, $fn=24); }
module touch() for (i=[1:$children-1]) intersection() { children(0); children(i); }
// The core of the thread is thinner than its hole, so whatever this touches is really in the way
head_d = 5;                                                  // for check_screws
module screw(tool=30) { cylinder(d=1.5, h=screw_l); translate([0,0,-1.7]) cylinder(d=head_d, h=1.7-e); translate([0,0,-1.7-tool]) cylinder(d=head_d, h=tool); }

// ================= Trucks =================
// Both types have their bearings outside the wheels. The model's axles turn in clips inside the wheels, as on the M3 and the Amfleet, and the
// outside frames are for show; they are open behind, for the screws of hollow axles and for the points of bought wheelsets.
// All in one piece, which prints upside down, flat on the tops of its frames, springs and center plate. Origin: pivot at rail level.
// The rest hangs on a few heights, all in mm:
//   piv: top of the truck, which bears against the chassis. wd: wheel diameter. xa: half the wheelbase
tr_y   = 6.45;                      // half width over the inside frame, mm: the wheels are 14.4 apart
bowl_d = 6.4;                       // center plate
y_fr   = [11.7, 13.1];              // outside frame: clear of the screw heads, and of the play of the axles
y_cap  = 14.5;                      // outside of the journal boxes
y_tip  = 13.75;                     // room for the points of bought axles
function z_dip(piv) = piv-2.6;      // top of the inside frame, around the socket on the chassis
function z_bol(piv) = piv-1.8;      // underside of that socket
function z_seat(piv) = piv-2.8;     // where the head of the truck screw bears
// Bearing hole with its snap-in mouth
module mouth_2d(za, r, m, fl) { translate([0,za]) circle(r=r); polygon([[-m,za],[-m,za-fl],[-r*1.12,za-fl-1.2],[-r*1.12,0],[r*1.12,0],[r*1.12,za-fl-1.2],[m,za-fl],[m,za]]); }
module inner_2d(piv, za, xa) let(d=z_dip(piv)) mx() offset(-.5) offset(.5) {
  difference() { translate([xa,za]) circle(r=3.6); translate([xa-5,0]) square([10,za-1.9]); }                                            // around the bearing, cut level below the axle
  polygon([[-.1,d],[4.3,d],[4.3+piv-d,piv],[xa+1.4,piv],[xa+3.2,za+1],[xa-3,za-1.7],[5,za-1.4],[-.1,za-1.4]]);
}
// jd: diameter of what turns in it. grip: how much narrower than that the mouth is, so the axle snaps past it. land: height of the narrowest
// part, two or three layers so that it prints at full width; 0 = a sharp edge. Children: 0 the outside frame's outline, 1 what stands on its face
module truck_core(piv, wd, xa, jd=journal_d, grip=clip_grip, land=.25, tr_x=[5.2,8.2]) {
  za = wd/2;  r = jd/2+.15;  m = (jd-grip)/2;  fl = land > 0 ? sqrt(r*r-m*m)+land : r*.5;  st = 2.2;  d = z_dip(piv);
  difference() {
    union() {
      for (k=[-1,1]) side(k) {
        translate([0,tr_y,0]) rotate([90,0,0]) linear_extrude(st) difference() { inner_2d(piv, za, xa); for (i=[-1,1]) translate([i*xa,0]) mouth_2d(za, r, m, fl); }
        difference() {
          union() {
            translate([0,y_fr[1],0]) rotate([90,0,0]) linear_extrude(y_fr[1]-y_fr[0]) children(0);
            children(1);
          }
          mx() translate([xa,0,za]) {                                                                 // open behind, from below
            hull() for (z=[0,-20]) translate([0,0,z]) rotate([-90,0,0]) cylinder(d=3.0, h=y_tip, $fn=32);
          }
        }
        mx() translate([tr_x[0],tr_y-1,za-.6]) cube([tr_x[1]-tr_x[0],y_fr[0]-tr_y+1.2,piv-za+.6]);     // transoms: carry the outside frames
        mx() hull() { translate([0,0,za-1.3]) cylinder(d=4, h=d-za+1.3); translate([5.6,tr_y-1.4,za-1.3]) cylinder(d=2.4, h=d-za+1.3); }                 // arms to the center plate
      }
      translate([-2.4,-tr_y+1,za-1.3]) cube([4.8,2*tr_y-2,d-za+1.3]);
      translate([0,0,za-1.3]) cylinder(d=bowl_d, h=piv-za+1.3);
      translate([0,0,za-1.3]) cylinder(d=8, h=d-za+1.3);
    }
    translate([0,0,-1]) cylinder(d=screw_clear, h=20);
    translate([0,0,-1]) cylinder(d=screw_head, h=1+z_seat(piv));
  }
}
// Coil spring standing on the face of the frame. Its turns rise and fall at 45 degrees, to print without supports
module coil(z0, z1, d=1.9) let(n=floor((z1-z0)/.75), t=(z1-z0)/n) for (i=[0:n-1]) translate([0,0,z0+i*t]) {
  cylinder(d1=d-.7, d2=d, h=t/2+e, $fn=32); translate([0,0,t/2]) cylinder(d1=d, d2=d-.7, h=t/2+e, $fn=32); }
// The chassis side of it: a socket around the center plate. The truck turns in it on one screw
module socket(piv, zc) difference() {
  translate([0,0,z_bol(piv)]) cylinder(d=bowl_d+2.9, h=zc-z_bol(piv)+.2);
  translate([0,0,z_bol(piv)-1]) cylinder(d=bowl_d+.5, h=piv-z_bol(piv)+1);
}

// ================= Wheels =================
// Wheel, back face at z=0, flange first. Tread and flange as on the Amfleet, LIRR M3 and R46 models. wd: tread diameter, 10.5 mm for the
// 36 in wheels of the coaches, 11.66 mm for the 40 in ones of the power cars
module tread(wd, $fn=128) {
  cylinder(d1=wd+.9, d2=wd+1.4, h=.3);
  translate([0,0,.3]) cylinder(d=wd+1.4, h=.3);
  translate([0,0,.6]) cylinder(d1=wd+1.2, d2=wd, h=.3);
  cylinder(d=wd, h=2.6);
}
wheel_gap = 14.4;                                            // between the backs of the wheels
hub_h     = 3.5;                                             // the hub, from the back of the wheel. The truck's frame starts at 4.5, and the axle can slide .75 sideways
socket_d  = 3.1;                                             // depth of the recess in the back of each wheel: leaves .4 of the hub behind it
hub_d     = 5.4;                                             // leaves two lines of plastic around the recess
lobe      = .1;                                              // the recess grips the axle along three lines, and is this much wider between them: room for glue and air
// Dished plate, hub, and the end of the axle standing out of it. disc: brake disc on the face, as on the power cars. solid: without the recess, as when glued up
// fit: see axle_fit. dots: marks on the back, to tell the fits apart: 1 is the tightest, 2 axle_press, 3 axle_fit, 4 the loosest
module wheel(wd, disc=false, solid=false, fit=axle_fit, dots=0) difference() {
  union() {
    difference() {
      tread(wd);
      translate([0,0,disc ? 2.25 : 1.9]) difference() { cylinder(d1=wd-(disc ? 1.7 : 2.6), d2=wd-1.4, h=.8); translate([0,0,-1]) cylinder(d=hub_d, h=3); }
      if (disc) for (a=[0:30:330]) rotate(a) translate([wd/2-1.7,0,2.0]) cylinder(d=.6, h=2, $fn=16);                                   // bolts of the disc
    }
    cylinder(d=hub_d, h=2.6);  translate([0,0,2.6-e]) cylinder(d1=hub_d, d2=hub_d-.5, h=hub_h-2.6+e);
  }
  if (!solid) {
    translate([0,0,-1]) linear_extrude(1+socket_d) polygon([for (a=[0:3:357]) ((journal_d+fit)/2 + lobe*(1-cos(3*a))/2)*[cos(a),sin(a)]]);
    translate([0,0,-e]) cylinder(d1=journal_d+.95, d2=journal_d+.25, h=.35);       // against the squashed first layer
  }
  for (i=[1:1:dots]) rotate(90+i*25) translate([3.75,0,-1]) cylinder(d=1, h=1.5, $fn=16);
}
// Axle: both ends go into the recesses, down to the bottom, which sets the gauge. The dimples hold glue and clear a sagging recess
module axle() difference() {
  l = wheel_gap+2*socket_d;
  union() { cylinder(d1=journal_d-.6, d2=journal_d, h=.3); translate([0,0,.3]) cylinder(d=journal_d, h=l-.6); translate([0,0,l-.3]) cylinder(d1=journal_d, d2=journal_d-.6, h=.3); }
  for (z=[-1,l-.3]) translate([0,0,z]) cylinder(d=1.8, h=1.3);
}
// For one truck: 4 wheels and 2 axles; and 4 of the tighter wheels for the same axles
module wheels(wd, disc=false, fits=[axle_fit,axle_fit,axle_fit,axle_fit], dots=[3,3,3,3], axles=true) {
  for (i=[0,1], j=[0,1]) translate([i*(wd+3.5), j*(wd+3.5), 0]) wheel(wd, disc, fit=fits[2*i+j], dots=dots[2*i+j]);
  if (axles) for (i=[0,1]) translate([2*wd+7+i*7, wd/2+1.75, 0]) axle();
}
module wheels_tight(wd, disc=false) wheels(wd, disc, [axle_press,axle_press,axle_press,axle_press], [2,2,2,2], false);
// The same for one truck, to screw together: 4 wheels and 2 hollow axles. The axle butts against the backs of the wheels, which sets the gauge,
// and an M2 x 6 pan head self-tapping screw goes in through each wheel
module hollow_wheel(wd) difference() {
  union() {
    difference() { tread(wd); translate([0,0,2.6+min(-.5,hub_out)]) cylinder(d=wd-1.6, h=2); }
    cylinder(d=journal_d, h=2.6+hub_out);
  }
  translate([0,0,-1]) cylinder(d=wheel_hole, h=9);
}
module hollow_axle() difference() {
  cylinder(d=journal_d, h=wheel_gap);
  translate([0,0,-1]) cylinder(d=axle_bore, h=wheel_gap+2);
}
module wheels_hollow(wd) {
  for (i=[0,1], j=[0,1]) translate([i*(wd+3.5), j*(wd+3.5), 0]) hollow_wheel(wd);
  for (i=[0,1]) translate([2*wd+7+i*6, wd/2+1.75, 0]) hollow_axle();
}
// Snap-on sleeves, which bring the bare axle of a bought wheelset up to the 3.6 mm that the regular truck takes.
// Two for each of two shaft sizes: 3/32 in, and 2.0 mm (marked with a notch in the rim). A slot along each lets it click over the axle.
sleeve_l = 13.8;                                             // wheels are 14.2 to 14.6 apart, back to back
module sleeve(d, notch=false) difference() {
  cylinder(d=3.6, h=sleeve_l);
  translate([0,0,-1]) cylinder(d=d+.15, h=20);
  translate([0,-(d-.3)/2,-1]) cube([5,d-.3,20]);
  if (notch) translate([-5,-.4,sleeve_l-.8]) cube([5,.8,2]);
}
module wheels_metal() for (i=[0,1]) { translate([0,i*7,0]) sleeve(metal_d); translate([7,i*7,0]) sleeve(2.0, true); }
// One wheelset as put together
module axle_rod(d, len, tip) rotate([90,0,0]) { cylinder(d=d, h=len-2*tip, center=true); for (k=[0,1]) mirror([0,0,k]) translate([0,0,len/2-tip-e]) cylinder(d1=d, d2=.1, h=tip+e); }
module wheelset(wd, disc=false) rotate([90,0,0]) {
  cylinder(d=journal_d, h=wheel_gap+1, center=true);
  for (k=[0,1]) mirror([0,0,k]) translate([0,0,wheel_gap/2]) wheel(wd, disc, solid=true);
}
// Screwed together, with the heads of the screws: 5 mm across and up to 1.7 high
module hollow_wheelset(wd) rotate([90,0,0]) {
  cylinder(d=journal_d, h=wheel_gap, center=true);
  for (k=[0,1]) mirror([0,0,k]) translate([0,0,wheel_gap/2]) { hollow_wheel(wd); translate([0,0,.5]) cylinder(d=wheel_hole+.1, h=1); translate([0,0,2.6+hub_out-e]) cylinder(d=5, h=1.7+e); }
}
// A bought one, for the checks: RP-25 code 110 wheels, 14.5 mm apart, on a straight shaft with 55 degree points 1.018 in apart
module metal_wheelset(wd, d=metal_d, len=25.86) {
  axle_rod(d, len, len>21 ? d*.96 : .1);
  rotate([90,0,0]) for (k=[0,1]) mirror([0,0,k]) translate([0,0,7.25]) { cylinder(d=wd+1.42, h=.75); cylinder(d=wd, h=2.79); }
}
// The axle, in both of its wheels. push: shifts it along, for the control
push = 0;
module check_glue(wd) intersection() {
  translate([0,0,-socket_d+.01+push]) scale([1,1,(wheel_gap+2*socket_d-.02)/(wheel_gap+2*socket_d)]) axle();
  union() { mirror([0,0,1]) wheel(wd); translate([0,0,wheel_gap]) wheel(wd); }
}

// ================= Couplers =================
// Both kinds screw to the coupler pads with the same M2 x 6 as everything else, and turn on it. gap: distance between the bodies of the two cars, mm.
//   coupler_bar: one bar from car to car, for cars that stay together. Like the semi-permanent drawbars between the real cars
//   coupler_hook: two of these make the same bar, and come apart by lifting one car. Each has a tab and a slot, so that all are alike and either
//   end of a car goes to either end of another
// The pad is 11.52 mm above the rail, as on the Amfleet, LIRR M3 and R46 models, and a Kadee-type box fits here. These
// were not tried on those models, and the screws are elsewhere there: see RESEARCH.md, "For other projects".
// Both hang below the pad, so they can be tall without a change to the cars. The heads of the screws sink into them from below.
coup_h = 6;                                                  // height, mm: from 5.5 to 11.5 mm above the rail
coup_t = 2.8;                                                // height left above the screw head
coup_w = 8.8;                                                // width of the eye: flat against the pad, which is 10.4 wide
coup_fit = .16;                                              // detachable ones: play between tab and slot, each side, mm. More: looser. Printed: 0.16 is right, with the catch below; 0.2 without a catch fell apart, 0.12 with a hard catch was too tight for a child
coup_edge = .3;                                              // bevel along the top and bottom edges, mm, against the squashed first layer
hook_rim = [.2, .45, 1.8];                                   // detachable ones: toward the top and bottom the tab gets thinner by this much on each side, and the slot wider by this much, over this height. So they find each other, and can rock
coup_gaps = [5, 8, 11];                                      // 5: true to scale. For the radius that each one takes see README.md
function bevel(z) = max(0, coup_edge-z);
module layers(z0) for (i=[0:round(z0/.12)]) let($z=i*.12) translate([0,0,$z]) linear_extrude(coup_h-2*$z) children();       // a step for each layer of the print, $z from the top or bottom
module coup_screw(x) translate([x,0,-1]) { cylinder(d=screw_clear, h=coup_h+2); translate([0,0,1+coup_t]) cylinder(d=screw_head, h=coup_h); }                          // z = 0 is against the pad
module coupler_bar(gap) let(l=2*x_pin+gap) difference() {
  layers(coup_edge+.06) offset(delta=-bevel($z)) hull() for (i=[-1,1]) translate([i*l/2,0]) circle(d=coup_w);
  for (i=[-1,1]) coup_screw(i*l/2);
  translate([0,0,coup_h-.5]) linear_extrude(1) text(str(gap), size=4.5, halign="center", valign="center");
}
// The joint is halfway between the cars. Seen from above: a T-shaped tab beside a slot of the same shape. Turned by 180 degrees one fits the other.
// The shoulders of the T are square to the pull, so it does not spread the slot, and two tabs side by side cannot turn out of their slots.
// The slots must be open below as well as above: if A can be lifted out of B, then, as both are alike, B can be lifted out of A
hook_y = 2.35;                                               // middle of tab and slot, from the center line
hook_n = 2.2;  hook_h = 3.8;                                 // width of the tab's neck and of its head
hook_x = [2.3, 4.3];                                         // the head, from the joint
hook_f = .2;                                                 // each half ends this far before the joint
hook_w = 6.6;                                                // half width of the block around them
hook_b = 6.2;                                                // and its length
hook_c = [2.6, 2.1];                                         // its corners at the joint are cut back from this far along, by this much across: on tight S-curves they pass the skirt of the other car
module block_2d(i) hull() for (k=[-1,1]) { translate([i*hook_f-.005,k*(hook_w-hook_c[1])-.005]) square(.01); translate([i*hook_c[0]-.005,k*hook_w-.005]) square(.01); translate([i*hook_b-.005,k*hook_w-.005]) square(.01); }
module tab_2d() offset(r=.25) offset(delta=-.25) { translate([-1,hook_y-hook_n/2]) square([1+hook_x[1],hook_n]); translate([hook_x[0],hook_y-hook_h/2]) square([hook_x[1]-hook_x[0],hook_h]); }
module hook_2d(gap, z, fit) let(k=max(0, 1-z/hook_rim[2])) {
  difference() {
    offset(delta=-bevel(z)) hull() { translate([-x_pin-gap/2,0]) circle(d=coup_w); block_2d(-1); }
    intersection() { rotate(180) offset(delta=fit+k*hook_rim[1]) tab_2d(); translate([-hook_x[1]-fit,-20]) square(40); }
    translate([-hook_f-k*hook_rim[1],-20]) square([20,40]);
  }
  offset(delta=-k*hook_rim[0]) tab_2d();
}
// The catch, which keeps the halves from sliding apart up or down: the end of the slot is a leaf spring with a ridge across it, and the tip of the tab has a groove.
// It gives way when a car is lifted, and presses the shoulders of the tab against the slot, so that they do not rattle
leaf_t = .6;  leaf_gap = .75;                                // thickness of the spring (printed: .7 a little snug, .6 perfect, .5 a tiny bit loose), and the room behind it: more than it ever needs, 2*coup_fit+catch_g[0]+catch_p, or it jams when the cars are pushed together
assert(leaf_gap >= 2*coup_fit+catch_g[0]+catch_p+.15);
leaf_y = 2.6;                                                // it is rooted here, and its free end is at the outside of the slot. Longer would be softer, but the cut weakens the coupler
catch_g = [.2, .75];                                         // groove: depth, and half height of its bottom. More depth: holds harder
catch_r = .25;                                               // ridge: half height of its crest. The difference is how far one car can ride higher before it meets the slope
catch_s = 1.8;                                               // both slopes: height for each mm of depth. More: gentler
catch_p = .05;                                               // the spring is pressed back this far at rest
ridge = true;
module leaf_cut(fit, leaf_t=leaf_t) let(a=-hook_x[1]-fit, o=-hook_y-hook_h/2-fit) translate([0,0,-1]) linear_extrude(coup_h+2) offset(r=.2) offset(delta=-.2) {
  translate([a-leaf_t-leaf_gap,o]) square([leaf_gap,leaf_y-o]);
  translate([a-leaf_t-leaf_gap,o]) square([leaf_t+leaf_gap+.5,.7]);
  translate([a,-hook_y]) square([.5,leaf_y+hook_y]);
}
module across(y) translate([0,y[1],coup_h/2]) rotate([90,0,0]) linear_extrude(y[1]-y[0]) children();
module leaf_ridge(fit) let(h=2*fit+catch_g[0]+catch_p, x=-hook_x[1]-fit) across([-hook_y-1.3,-hook_y+1.3]) polygon([[x-.1,-catch_r-catch_s*h],[x,-catch_r-catch_s*h],[x+h,-catch_r],[x+h,catch_r],[x,catch_r+catch_s*h],[x-.1,catch_r+catch_s*h]]);
module tab_groove() let(x=hook_x[1], g=catch_g[0], w=catch_g[1]) across([0,2*hook_y]) polygon([[x+1,-w-catch_s*(g+1)+0],[x-g,-w],[x-g,w],[x+1,w+catch_s*(g+1)]]);
// dots: marks for the test pieces
module coupler_hook(gap, fit=coup_fit, dots=0, leaf=leaf_t) {
  difference() {
    layers(hook_rim[2]) hook_2d(gap, $z, fit);
    coup_screw(-x_pin-gap/2);  leaf_cut(fit, leaf);  tab_groove();
    for (i=[1:1:dots]) translate([-2-1.1*i,5.1,coup_h-.5]) cylinder(d=.8, h=1, $fn=16);
  }
  if (ridge) leaf_ridge(fit);
}
// For the plates: everything for one end of a car
module couplers(gap) for (i=[0,1]) translate([0,i*15,0]) coupler_hook(gap);
// The room that either kind takes up, from its screw toward a second one at this distance, and a little more than its height
module coup_room(l) translate([0,0,z_coup-coup_h-.02]) linear_extrude(coup_h) {
  hull() for (x=[0,l]) translate([x,0]) circle(d=coup_w);
  for (i=[0,1]) hull() { translate([i*l,0]) circle(d=coup_w); translate([l/2,0]) block_2d(2*i-1); }
}
