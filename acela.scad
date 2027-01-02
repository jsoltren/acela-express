// Amtrak Acela Express, the coaches of the first generation (Bombardier/Alstom, 1998-2001): Business class, End Business class, First class, Cafe car.
// Parametric HO model for 3D printing, made for a 0.4 mm nozzle. Output is in millimeters. The power car is in power.scad; what both share, in shared.scad.
//
// Prototype dimensions are in INCHES and pass through s().
// Mechanical things (walls, clearances, screws) are in real MILLIMETERS.
//
// Axes: X along the car, Y across, Z up from top of rail. X = 0 is the end of the body at the restrooms, which are on the side of negative Y.
// All four types are one body. They differ in the windows near the ends, the doors (First and End Business have none at the far end), and the interior.

include <shared.scad>

/* [What to render] */
part = "assembly_business"; // [assembly_business, assembly_end, assembly_first, assembly_cafe, assembled_business, assembled_end, assembled_first, assembled_cafe, shell_business, shell_end, shell_first, shell_cafe, chassis, interior_business_front, interior_business_rear, interior_end_front, interior_end_rear, interior_first_front, interior_first_rear, interior_cafe_front, interior_cafe_rear, truck, truck_metal, wheels, wheels_tight, wheels_hollow, wheels_metal, coupler_bar, coupler_hook, joint_test, coupler_test, joint_fits, coupler_fits, wheel_fits]
gap = 5;                                     // couplers: distance between the bodies of the cars, mm. 5 is true to scale
plate_angle = -45;                           // the long parts lie diagonally on a 256 mm bed, clear of the front left corner

/* [Hidden] */
wheel_d = 10.5;                              // 36 in tread
type = has(part,"first") ? "first" : has(part,"cafe") ? "cafe" : has(part,"end_") || has(part,"_end") ? "end" : "business";
one  = type=="first" || type=="end" || has(part,"_one");     // doors at one end only

// ---- Prototype dimensions (inches) ----
// [B] = published by Bombardier, [D] = measured from the drawings in the same data sheet, [P] = from photographs, [S] = simplified for printing. See RESEARCH.md.
Lb      = 1032;    // body, between its ends; with a gap of 17 in from car to car this makes the published 87' 5"   [B][D]
H       = 155.6;   // over the roof                                   [D]
z_pod   = 166.6;   // 13' 10 5/8" over the air conditioning           [B]
z_floor = 51;      //                                                 [B]
truck_c = 714;     // 59' 6"                                          [B]
wheelb  = 118;     // 9' 10"                                          [B]
trucks  = [(Lb-truck_c)/2, (Lb+truck_c)/2];
door_x  = 47;  door_w = 38;  door_t = 135.5;                       // doors, from the ends; their outline. The published opening is 32 1/2 in          [D][B]
win_z   = [81.6, 115];                                             // over the frame   [D]
z_belt  = 135.5;  z_gut = 145;                                     // line along the tops of the doors; gutter  [D]
doubles = [303.5, 387, 471.5, 557, 642.5, 726.5, 812.5, 897.5];    // centers of the wide windows  [D]
dbl_w   = 68.7;  sgl_w = 26;                                       // over the frames  [D]
// Narrow windows. k = -1: side of the restrooms
function singles(k) = type=="business" ? (k<0 ? [108.5,195,238.5] : [238])
                    : type=="end"      ? (k<0 ? [114,197,238.5] : [238])
                    : type=="first"    ? (k<0 ? [114,197,238.5] : [238])
                    :                    (k<0 ? [113.5,197] : [238]);
function wides(k)   = type=="business" || type=="end" ? doubles : [for (x=doubles) if (x<880) x-3];
function tails(k)   = type=="business" || type=="end" ? [] : [type=="cafe" && k<0 ? 876 : 876.5];
door_ends = one ? [0] : [0,1];                                     // which ends have doors

zf    = s(z_floor);
z_cb  = zf - floor_t;               // chassis underside, mm
z_cbi = s_in(z_cb);
z_piv = 9.6;                        // truck pivot, mm: the center plate of the truck turns in a socket on the chassis
xa    = s(wheelb)/2;
recess = .9;                        // the end walls lie this far inside the end of the shell, mm
x_in  = recess + 1.2;               // inside of the end walls, mm
boss  = [5.2, 7.4, 5.0];            // shell screw blocks in the vestibules: width, inner edge from the center, height, mm
y_scr = 9.6;                        // shell screws, mm from the center line: inside of the skirts
x_scr = s(door_x);

// ================= Body section =================
// Half widths and heights: from the section in the tilting diagram of the data sheet, which is to scale. It is 62.2 in at the widest, as published
sect = [[57.0,41],[58.1,46.4],[59.1,52.7],[60.1,58.9],[61.0,63.2],[61.7,67.4],[62.2,75],[62.2,80],[62.0,84.2],[61.6,90.5],[61,100],[60.4,109.4],[59.7,122],
        [59.0,132.5],[58.5,140.9],[57.8,144],[56.2,147],[52.5,149.6],[44.1,151.6],[32.9,153.5],[16,155.2],[0,H]];
function halfw(z) = lookup(z, [for (p=sect) [p[1], p[0]]]);
sect_c = curve(sect);
// The section moved out by g, above height zb (mm)
module sec(g=0, zb=s(z_sill)) intersection() {
  offset(delta=g) scale(s(1)) polygon(concat([[-57,10],[57,10]], sect_c, [for (i=[len(sect_c)-2:-1:0]) [-sect_c[i][0],sect_c[i][1]]]));
  translate([-50,zb]) square([100,100]);
}
module body(g=0, zb=s(z_sill)) along_mm([-g,s(Lb)+g]) sec(g, zb);
// Inside of the shell in plan, below the floor: what the chassis has to pass through. c: how far inside of that
y_pl = s(halfw(z_sill))-wall;
module plan(c=0) translate([x_in+c,-y_pl+c]) square([s(Lb)-2*(x_in+c),2*(y_pl-c)]);
module cavity() {
  along_mm([x_in,s(Lb)-x_in]) sec(-wall, zf);
  translate([0,0,-1]) linear_extrude(zf+1+e) plan();
  along_mm([x_in,s(Lb)-x_in]) translate([0,s(z_sill)]) polygon([[-y_pl-foot-1,-1],[y_pl+foot+1,-1],[y_pl-e,foot+e],[-y_pl+e,foot+e]]);      // the cut back foot
}
module at_end(i) if (i==0) children(); else translate([s(Lb),0,0]) mirror([1,0,0]) children();     // X measured from that end
module at_end2(i) if (i==0) children(); else translate([s(Lb),0]) mirror([1,0]) children();
module both_ends() for (i=[0,1]) at_end(i) children();

// ================= 2D outlines, seen from the side =================
module door_2d() rbox(door_x-door_w/2, door_x+door_w/2, z_floor, door_t, 5);
module door_win_2d() rbox(door_x-1.5-10.5, door_x-1.5+10.5, 86, 122, 7);
module wide_2d(x) rbox(x-dbl_w/2, x+dbl_w/2, win_z[0], win_z[1], 8);
module wide_panes_2d(x) for (k=[-1,1]) rbox(x+k*15.6-14.1, x+k*15.6+14.1, win_z[0]+3, win_z[1]-3, 5);
module single_2d(x) rbox(x-sgl_w/2, x+sgl_w/2, win_z[0], win_z[1], 8);
module single_pane_2d(x) rbox(x-sgl_w/2+3, x+sgl_w/2-3, win_z[0]+3, win_z[1]-3, 5);
module windows_2d(k) { for (x=wides(k)) wide_2d(x);  for (x=concat(singles(k),tails(k))) single_2d(x); }
module glass_2d(k)   { for (x=wides(k)) wide_panes_2d(x);  for (x=concat(singles(k),tails(k))) single_pane_2d(x); }
module end_door_2d() translate([0,s((z_floor+125)/2)]) rrect(s(28), s(125-z_floor), s(5));
module end_win_2d() translate([0,s(107)]) rrect(s(18), s(24), s(4));

// ================= Shell =================
x_col = 10;                                                         // seam of the collar at each end    [D]
module lines_2d(z, t) for (v=z) translate([-50,s(v)-t/2]) square([100,t]);
pods = [[94,233], [830,968]];                                       // air conditioning, over the lengths of the fairings   [D]
pod_g = [[109,201], [862,953]];                                     // their grilles   [D]
module pod_2d(y0, y1, z1) polygon([[-s(y0),s(150)],[-s(y1),s(z1)],[s(y1),s(z1)],[s(y0),s(150)]]);
module pod(i) {                                                      // the slope is longer on the side toward the middle of the car
  p = pods[i];  g = pod_g[i];  a = i==0 ? [12,28] : [28,12];
  difference() {
    hull() { along(p) pod_2d(49, 40, 155.3);  along([p[0]+a[0],p[1]-a[1]]) pod_2d(49, 32, z_pod); }
    for (k=[-1,1]) side(k) for (n=[0:3]) translate([s(g[0]),s(36.4)+n*.85,s(154.4)]) cube([s(g[1]-g[0]),.45,10]);        // slots along the sloping sides
  }
}
module roof_2d() intersection() { sec(relief); for (i=[-11:11]) translate([i*1.2-line/2,s(140)]) square([line,30]); }
module trim() intersection() {
  body(relief);
  union() {
    difference() {
      along([x_col,Lb-x_col]) intersection() { sec(relief); lines_2d([z_belt+1.5, z_gut], line); }                      // belt line and gutter
      both_sides() for (i=door_ends) at_end2(i) offset(s(2)) door_2d();
    }
    along([26,Lb-26]) roof_2d();
    for (k=[-1,1]) one_side(k) windows_2d(k);                                                                            // the frames stand out; the glass is cut later
    both_sides() for (i=door_ends) at_end2(i) { ring(line) door_2d(); translate([s(door_x+door_w/2+1.5),s(z_sill+3)]) square([.5,s(door_t-z_sill-3)]); }
    along([0,3]) sec(relief);                                                                                            // rim at the ends
    along([Lb-3,Lb]) sec(relief);
  }
}
module seams() difference() {                                                                                             // engraved
  union() {
    for (x=[x_col, Lb-x_col]) translate([s(x)-.2,-50,0]) cube([.4,100,100]);
    both_sides() for (x=[266, 429, 599, 770, 932]) translate([s(x)-.2,s(z_sill)]) square([.4,s(win_z[0]-z_sill-4)]);      // between the panels   [S]
  }
  body(-.3, 0);
}
// End wall, a little inside the end of the shell, with the frame of the diaphragm around the end door
L_dia = 4;                                                                                                               // stands out beyond the end  [S]
module end_cut() difference() {
  along_mm([-5,recess]) sec(-.85, 0);
  translate([-10,-s(30),0]) cube([20,s(60),100]);
}
module end_trim() difference() {
  translate([-s(L_dia),-s(27),s(z_sill)]) cube([s(L_dia)+recess+.2,s(54),s(140-z_sill)]);
  translate([-10,-s(16),zf]) cube([10+recess+.21,s(32),s(129-z_floor)]);
  translate([-10,-s(22),zf]) cube([10-s(L_dia)+.8,s(44),s(134-z_floor)]);
}
// Ledges and screw blocks that the chassis seats against
module mounts() {
  intersection() {                                         // the ledges stand out only a little, so they print without supports
    difference() { along_mm([x_in-.3,s(Lb)-x_in+.3]) sec(-wall+.3, zf); translate([-5,-14.8,0]) cube([400,29.6,100]); }
    for (x=doubles) inch([x-30,x+30], [-70,70], [z_floor,z_floor+3.5]);
  }
  intersection() {
    along_mm([x_in-.3,s(Lb)-x_in+.3]) sec(-wall+.3, zf);
    both_ends() for (k=[-1,1]) side(k) translate([x_scr-boss[0]/2,boss[1],zf]) cube([boss[0],10,boss[2]]);
  }
}
module screw_holes() both_ends() for (k=[-1,1]) translate([x_scr,k*y_scr,zf-e]) cylinder(d=screw_pilot, h=z_cb+screw_l-zf+.4);

// Ceiling, after the section in the data sheet, simplified as on the M3 and the Amfleet to print with a single line of supports down the middle: flat in
// the middle, sides that rise at 30 degrees or more from the walls, and nothing that hangs lower than what is beside it. The closed luggage bins are
// part of it. Solid from here up to the roof. plates/make_plates.py reads the numbers down to rise, to place the supports.
z_pan  = 140;    y_pan  = 36;        // the ceiling: height, and half width of the flat middle        [D][S]
z_bin  = 135;                        // lower edge of the bins' doors; below it they slope 45 degrees to the wall  [S]
rise   = 30;                         // slope of the sides where there are no bins, degrees
bins   = type=="cafe" ? [[290,560]] : type=="first" ? [[222,900]] : [[214,930]];                      // over the seats; in the cafe over the counters
module above_2d(up=0) translate([0,up]) scale(s(1)) let(w=70, zw=z_pan-(w-y_pan)*tan(rise)) polygon([[w,170],[-w,170],[-w,zw],[-y_pan,z_pan],[y_pan,z_pan],[w,zw]]);
module bins_2d(g=0) for (k=[-1,1]) scale([k,1]) offset(delta=g) scale(s(1)) polygon([[y_pan,170],[y_pan,z_bin],[70,z_bin-70+y_pan],[70,170]]);
module above(up=0) along([-1,Lb+1]) above_2d(up);
// Joints between the panels are only drawn: fine lines across the flat middle, the way the bridges run. The light strips along the car would cut
// the bridges, so they are left to paint
module drawn(x) translate([s(x)-.25,-s(y_pan-1),s(z_pan)-1]) cube([.5,2*s(y_pan-1),1+.24]);         // two layers deep
module lights() for (x=[82:42.4:Lb-60]) drawn(x);
module bin_doors() for (b=bins, k=[-1,1]) for (x=[b[0]+42.4:42.4:b[1]-10]) translate([s(x)-.2,k*s(y_pan)-.3,s(z_bin-1)]) cube([.4,.6,s(4)]);
module ceiling() intersection() {
  along_mm([x_in-.2,s(Lb)-x_in+.2]) sec(-wall+.2, zf);
  difference() { union() { above(); for (b=bins) along(b) bins_2d(); } lights(); bin_doors(); }
}
module shell() difference() {
  union() {
    difference() {
      union() { body(); trim(); for (i=[0,1]) pod(i); }
      cavity();
      seams();
      for (k=[-1,1]) one_side(k) glass_2d(k);
      both_sides() for (i=door_ends) at_end2(i) door_2d();
      both_ends() { end_cut(); along_mm([-5,5]) end_win_2d(); along_mm([-5,.35+recess]) ring(line) end_door_2d(); }
    }
    both_ends() end_trim();
    difference() {                                                                                  // sunk door leaves
      intersection() { body(-.5, zf+e); both_sides() for (i=door_ends) at_end2(i) offset(.15) door_2d(); }
      body(-1.6, 0);
      both_sides() for (i=door_ends) at_end2(i) offset(line/2) door_win_2d();
    }
    difference() {                                                                                  // frame around the window in the door
      intersection() { body(-.25); both_sides() for (i=door_ends) at_end2(i) ring(line) door_win_2d(); }
      body(-1, 0);
    }
    for (i=door_ends, k=[-1,1]) at_end(i) translate([s(door_x),k*(s(halfw(z_floor))-.1),zf-.4]) cube([s(door_w-4),1.0,.8], center=true);   // door sills
    ceiling();
    mounts();
  }
  screw_holes();
}

// ================= Chassis =================
// Everything below the red stripe, in the dark gray of the real cars: the skirts are part of the chassis.
// Skirt in section, half: from the tilting diagram down to the stripe, below it from photos of a body under construction
skirt = [[57,41],[56.2,34],[54.6,28],[51.4,23],[47.5,20]];                                          // [P]
module skirt_out_2d(g=0) offset(delta=g) scale(s(1)) polygon(concat([[0,20]], [for (i=[len(skirt)-1:-1:0]) skirt[i]], [[0,41]]));
module skirt_in_2d() offset(delta=-wall+.1) scale(s(1)) polygon(concat([[-20,-20],[skirt[len(skirt)-1][0],-20]], [for (i=[len(skirt)-1:-1:0]) skirt[i]], [[57.4,60],[-20,60]]));
module skirt_2d() {
  zt = s(z_sill)-gap_sk;
  difference() {
    intersection() { skirt_out_2d(); translate([0,0]) square([50,zt]); }
    difference() { skirt_in_2d(); translate([y_pl-1.9,s(z_sill)-2.2]) square(10); }
    translate([s(57)-.3,zt]) rotate(-45) translate([0,-1]) square(5);                                // a small bevel makes the joint look like a line
  }
}
module collar_2d() let(zt=s(z_sill)-gap_sk) polygon([[y_pl-1.9,z_cb+.1],[y_pl-1.9,s(z_sill)-2.2],[y_pl+foot-.1,s(z_sill)-2.2],[y_pl+foot-.1,zt],[y_pl-clr,s(z_sill)+foot-.15],[y_pl-clr,z_cb+.1]]);    // up through the shell's foot to the floor
op  = [83, 88];                                                     // half length of the opening for a truck, at the top and at the bottom of the skirt  [D][S]
module truck_opening_2d(t) polygon([[t-op[0],60],[t-op[0],41],[t-op[1],20],[t-op[1],0],[t+op[1],0],[t+op[1],20],[t+op[0],41],[t+op[0],60]]*s(1));
module skirts() difference() {
  for (k=[-1,1]) side(k) { along([2,Lb-2]) skirt_2d();  along_mm([x_in+clr,s(Lb)-x_in-clr]) collar_2d(); }
  both_ends() hull() { translate([-1,-50,s(z_sill)]) cube([x_in+clr+1,100,1]);  translate([-1,-50,s(z_sill)-1.8]) cube([1.01,100,1]); }          // cut back at the ends, to print without supports
  both_sides() for (t=trucks) truck_opening_2d(t);
  difference() {                                                                                    // joints between the panels, and latches
    union() {
      for (x=[317,396,476,556,636,715]) translate([s(x)-.2,-50,0]) cube([.4,100,s(z_sill)]);
      for (x=[317,396,476,556,636,715], j=[-1,1]) both_sides() translate([s(x+j*8),s(35)]) square([s(4),.45], center=true);
      both_ends() translate([s(x_col)-.2,-50,0]) cube([.4,100,s(z_sill)]);
    }
    along([-5,Lb+5]) { for (k=[-1,1]) scale([k,1]) skirt_out_2d(-.3); translate([-5,-5]) square([10,40]); }
  }
  both_ends() translate([x_scr,0,0]) for (k=[-1,1]) translate([0,k*y_scr,0]) cylinder(d=screw_head+.4, h=z_cb);     // way in for the screwdriver
}
// Under the floor, between the skirts. No photo or drawing shows these boxes well: their lengths follow the dark shapes under the skirts in the data sheet  [S]
module ebox(k, x, y, z0, z1=z_cbi+.5) side(k) inch(x, y, [z0,z1]);
module equipment() {
  for (k=[-1,1]) {
    ebox(k, [262,322], [10,40], 14);  ebox(k, [330,410], [10,42], 13);  ebox(k, [424,500], [10,42], 13);
    ebox(k, [512,560], [10,38], 16);  ebox(k, [574,668], [10,42], 13);  ebox(k, [680,770], [10,40], 14);
    for (x=[345:15:400]) ebox(k, [x,x+2.5], [41,43.5], 14.5, 26);
    for (x=[590:15:655]) ebox(k, [x,x+2.5], [41,43.5], 14.5, 26);
  }
  inch([256,776], [-10.5,10.5], [31,z_cbi+.5]);                                                     // center spine: not on the real car, stiffens the floor
  for (x=[325.5,417,506,567,674]) for (k=[-1,1]) ebox(k, [x-2,x+2], [8,54], 30);                     // ribs, out to the skirts
}
// At each truck: the socket, and the seats of the air springs, which stand on the truck
y_air = 12.4;                                                       // air springs, mm from the center line  [P]
module truck_gear() {
  socket(z_piv, z_cb);
  for (k=[-1,1]) side(k) translate([0,y_air-.4,z_piv+.45]) cylinder(d1=5.6, d2=6.4, h=z_cb-z_piv-.45+.2);
}
x_coup = [x_pin, s(Lb)-x_pin];                                      // coupler screws
module chassis() difference() {
  union() {
    translate([0,0,z_cb]) linear_extrude(floor_t) plan(clr);
    intersection() { translate([0,0,-1]) linear_extrude(30) plan(clr); union() { for (t=trucks) translate([s(t),0,0]) truck_gear(); equipment(); } }
    skirts();
    intersection() {                                        // coupler pads
      both_ends() translate([0,-5.2,z_coup]) cube([15,10.4,z_cb-z_coup+.2]);
      linear_extrude(30) plan(clr);
    }
  }
  for (t=trucks) translate([s(t),0,z_piv-1]) cylinder(d=screw_pilot, h=4.7);
  for (x=x_coup) translate([x,0,z_coup-1]) cylinder(d=screw_pilot, h=screw_l+.2-coup_t+1);
  both_ends() for (k=[-1,1]) translate([x_scr,k*y_scr,z_cb-1]) cylinder(d=screw_clear, h=5);
}

// The same chassis in two pieces, for one build plate per car. The cut is where the chassis is stiffest, at a joint in the skirts and between seats and
// equipment. There the boxes are one solid block, and the halves interlock in it: hammerheads from the floor down to the plate, which hold against pulling, bending, and
// twisting. They slide together from above or below; the plate, flush in the block and glued or screwed on, keeps them from sliding apart again
x_cut = 476;
jt    = [4, 43, 13];                                                // hammerheads: half length in mm; half width and underside of the block in inches
jt_y  = s(jt[1])/2;                                                 // the front half has two tongues here, the rear half one between them and two cheeks outside
jt_w  = [4.8, 7.8];                                                 // width of a tongue at its neck and at its head, mm. The shoulder between them is at 45 degrees: the flatter, the more play
jt_c  = .025;                                                       // each half stays this far from the cut, mm. Settled in print: 0.025 is perfect. 0.02 needed a mallet, 0.03 just slid together, 0.06 was too loose
jt_b  = .12;                                                        // the same near the bed, for the squashed first layers
sp    = [43, 39, 2.6];                                              // the plate: half length and half width in inches, thickness in mm
sp_scr = 8.0;                                                       // its two screws, on the center line, mm from the middle
z_sp  = s(jt[2]);                                                   // its underside, flush with the block
module cut_2d(g=0) offset(delta=g) offset(r=.4) offset(delta=-.8) offset(r=.4) union() {                   // seen from above: what belongs to the front half
  difference() { translate([-60,-60]) square([60+s(x_cut),120]);  translate([s(x_cut)-jt[0],-s(jt[1])]) square([20,2*s(jt[1])]); }
  for (k=[-1,1]) translate([s(x_cut),k*jt_y]) let(n=jt_w[0]/2, h=jt_w[1]/2, d=(h-n)/2) polygon([[-jt[0]-2,-n],[-d,-n],[d,-h],[jt[0],-h],[jt[0],h],[d,h],[-d,n],[-jt[0]-2,n]]);
}
module cut_side(rear, g) { if (rear) difference() { translate([-55,-55]) square([400,110]); cut_2d(g); } else cut_2d(-g); }
module splice_at() for (i=[-1,1]) translate([s(x_cut)+i*sp_scr,0,0]) children();
module splice_hole(g=0) translate([s(x_cut-sp[0])-.15-g,-s(sp[1])-.15-g,-1]) cube([2*s(sp[0])+.3+2*g,2*s(sp[1])+.3+2*g,1+z_sp+sp[2]+.1+g]);
module chassis_cut(rear, c=jt_c) difference() {
  intersection() {
    union() { chassis(); inch([x_cut-46,x_cut+46], [-jt[1],jt[1]], [jt[2],z_cbi+.5]); }
    union() { translate([0,0,-5]) linear_extrude(5+zf-.4) cut_side(rear, c); translate([0,0,zf-.41]) linear_extrude(10) cut_side(rear, jt_b); }
  }
  splice_hole();
  splice_at() cylinder(d=screw_pilot, h=z_sp+sp[2]-1+screw_l+.4);
}
module splice() difference() {
  hull() for (i=[-1,1], j=[-1,1]) translate([s(x_cut)+i*(s(sp[0])-1),j*(s(sp[1])-1),z_sp]) cylinder(r=1, h=sp[2], $fn=24);
  splice_at() { translate([0,0,z_sp-1]) cylinder(d=screw_clear, h=10); translate([0,0,z_sp-1]) cylinder(d=screw_head, h=sp[2]); }
}

// ================= Interior =================
// One drop-in tray, printed flat on its floor without supports, in two halves. Heights h are inches above the floor.
// Places are measured in the plan "Acela Express Interior Layout", to about an inch; furniture from photos of the insides. See RESEARCH.md, "Interiors".
yw     = 14.5;                       // half width of the tray, mm: clears the shell's ledges
i_fl   = .6;                         // floor, mm
part_t = .85;                        // partitions, mm: two lines of a 0.4 nozzle
module at_floor(x=0) translate([s(x),0,zf]) children();
// Seat in section: depth out from the back, height
function seat_p(h, r=0) = [[0,0],[0,h-r],[4.4-r,h-r],[5.8-r,h-7],[5.0-r,h-9],[7-r,18-r],[23,18.5-r],[25.5-r,17],[25.5-r,13],[20-r,7],[20-r,0]] * s(1);
// n seats side by side from the wall, back at x, facing d. sw: width of one
module bench(x, d, k, n=2, sw=19.4) at_floor(x) scale([d,k,1]) translate([0,yw,0]) rotate([90,0,0]) {
  for (i=[0:n-1]) {
    translate([0,0,i*s(sw)]) linear_extrude(s(sw)) polygon(seat_p(44, 1.1));
    translate([0,0,i*s(sw)+.25]) linear_extrude(s(sw)-.5) polygon(seat_p(44));
  }
  translate([0,0,n*s(sw)-.1]) linear_extrude(.6) polygon([[2,0],[2,25],[19,25],[21,23],[18,12],[18,0]]*s(1));      // aisle end with armrest
}
// Table between two seats, from the wall out. The leg widens to the top at 45 degrees, to print without supports
module table(x, k, w=37, h=9.5) at_floor(x) side(k) translate([0,yw,0]) rotate([90,0,0]) linear_extrude(s(w)) scale(s(1))     // h: half its length along the car
  polygon([[-2,0],[2,0],[2,27.5-h],[h,25.5],[h,28.5],[-h,28.5],[-h,25.5],[-2,27.5-h]]);
// Top of anything that reaches the ceiling: it follows the shell's ceiling, .4 mm below it, and leaves the way up free for the bins
module under_ceiling() difference() {
  along_mm([x_in+.35,s(Lb)-x_in-.35]) sec(-wall-.35, zf);
  above(-.4);
  for (b=bins) along([b[0]-1.2,b[1]+1.2]) translate([0,-.1]) bins_2d(.35);
}
module cross_wall(x, y0, sides=[-1,1]) for (k=sides) at_floor(x) side(k) {
  translate([-part_t/2,s(y0),0]) cube([part_t,yw-s(y0),45]);
  translate([0,s(y0)+.2,0]) cylinder(d=1.3, h=45, $fn=32);
}
// Two restrooms on side k = -1. Their wall toward the aisle reaches the middle of the car and bends away from it again; p: its points. doors: pairs of points with a door between them
module bent_wall(p, doors) at_floor() side(-1) {
  for (i=[0:len(p)-2]) hull() for (q=[p[i],p[i+1]]) translate([s(q[0]),s(q[1]),0]) cylinder(d=part_t, h=45, $fn=24);
  for (q=[p[0],p[len(p)-1]]) translate([s(q[0])-part_t/2,s(q[1]),0]) cube([part_t,yw-s(q[1]),45]);
  for (i=doors) let(a=p[i], b=p[i+1], w=min(s(28), s(norm(b-a))-.3)) translate([s(a[0]+b[0])/2,s(a[1]+b[1])/2,0]) rotate(atan2(b[1]-a[1],b[0]-a[0])) translate([0,-part_t/2+.1,0]) rotate([90,0,0]) linear_extrude(.4) {
    difference() { translate([-w/2,0]) square([w,s(76)]); translate([-w/2+.5,-1]) square([w-1,s(76)+.5]); }
    translate([w/2-1.2,s(36)]) circle(d=.7, $fn=16);
  }
}
module wall_y(x, y0, t=part_t) at_floor() side(-1) translate([s(x)-t/2,s(y0),0]) cube([t,yw-s(y0),45]);
module toilet(x) at_floor() side(-1) translate([s(x),s(38),0]) { cylinder(d1=s(9), d2=s(15), h=s(17)); translate([-s(7.5),0,0]) cube([s(15),yw-s(38),s(17)]); translate([-s(9),s(7),0]) cube([s(18),yw-s(45),s(34)]); }
module basin(x, y) at_floor() side(-1) translate([s(x[0]),s(y[0]),0]) cube([s(x[1]-x[0]),s(y[1]-y[0]),s(33)]);
module restrooms() {
  bent_wall([[72,3.5],[78,.5],[120,.5],[150,3.5],[163,5.5],[191,11],[217,20.5]], [1,4]);
  wall_y(155.5, 4.3, s(9));                                                                          // between them, with the pipes
  toilet(130);  basin([141,152], [15,30]);  basin([203,216], [22,42]);
  if (type!="end") toilet(178);                                                                      // the plan shows none in the End car
}
module closet(k, x, y=27, h=100) at_floor() side(k) difference() {                                  // solid, with the outlines of doors
  translate([s(x[0]),s(y),0]) cube([s(x[1]-x[0]),yw-s(y),s(h)]);
  n = max(1, round((x[1]-x[0])/36));  w = (x[1]-x[0])/n;
  for (i=[0:n-1]) translate([s(x[0]+i*w+3),s(y)-1,s(5)]) difference() { cube([s(w-6),1.35,s(68)]); translate([.45,-1,.45]) cube([s(w-6)-.9,4,s(68)-.9]); }
}
module rack(k, x, y=20) at_floor() side(k) difference() {                                           // shelves for large bags
  translate([s(x[0]),s(y),0]) cube([s(x[1]-x[0]),yw-s(y),s(58)]);
  for (z=[4,31]) translate([0,0,s(z)]) rotate([90,0,90]) translate([0,0,s(x[0]+2.5)]) linear_extrude(s(x[1]-x[0]-5)) polygon([[0,0],[s(y+13),0],[s(y+13),s(10)],[s(y),s(23)],[0,s(23)]]);
}
module closets_by_door() {                                                                          // across from the restrooms; the corner toward the door is cut off
  closet(1, [75,157], 32);  at_floor() slab([[66,60],[66,54],[69,47],[75.5,32],[75.5,60]], 100);
}
module furniture() {
  for (k=[-1,1]) closet(k, [4,27], 23);                                                              // cabinets beside the end doors
  if (!one) for (k=[-1,1]) closet(k, [Lb-27,Lb-4], 23);
  closets_by_door();
  if (type=="cafe") cafe(); else {
    closet(1, [157,183], 29);  restrooms();
    bench(221, 1, -1, 1);  table(260, -1, 23, 12);                                                   // single seat, and the wheelchair space at its table
    if (type=="first") first(); else if (type=="end") end_car(); else business();
  }
}
// The far end of the cars without doors there. They reach 21 in toward the middle, one to three less than in the plan: then two lines of plastic are left beside the screw blocks
module far_end(x) { cross_wall(x, 13.5);  rack(1, [x+1.5,x+38], 21);  closet(1, [x+38,1008], 21);  closet(-1, [x+1.5,1008], 21);  for (k=[-1,1]) closet(k, [1009,Lb-4], 20); }
// 65 seats in each Business class car, with the one at the wheelchair space. Most face away from the restrooms. Here a few rows face each other, without tables
module business() {
  for (k=[-1,1]) { bench(853, -1, k);  bench(858, 1, k);  bench(936, -1, k);  closet(k, [938,966], 12); }
  for (x=[220,262]) bench(x, 1, 1);  bench(340, -1, 1);  for (i=[0:10]) bench(351+42.4*i, 1, 1);
  for (x=[304.5,351]) bench(x, 1, -1);    bench(428, -1, -1); for (i=[2:10]) bench(351+42.4*i, 1, -1);
}
// Here with tables, three groups on each side
module end_car() {
  for (k=[-1,1]) { group(774, k);  group(858, k);  for (i=[k>0?0:2:9]) bench(350+42.4*i, 1, k); }
  bench(217, 1, 1);  group(259, 1);  bench(304, 1, -1);  group(350, -1);
  far_end(939.5);
}
// Seats that face each other across a table. x: the back of the first; the other one's is 79 in further
module group(x, k, n=2, sw=19.4) { bench(x, 1, k, n, sw);  bench(x+79, -1, k, n, sw);  table(x+39.5, k, n*sw-2); }
// 1 + 2 seating, which changes sides at the middle of the car. 44 seats
module first() {
  bench(296, 1, -1, 2, 21);  group(340.5, -1, 2, 21);  bench(462, -1, -1, 2, 21);  bench(473, 1, -1, 2, 21);  group(515, -1, 2, 21);
  bench(599, 1, -1, 1, 22);  for (x=[677,721,764.5,808.5,853,898]) bench(x, -1, -1, 1, 22);
  bench(211, 1, 1, 1, 22);  group(254.5, 1, 1, 22);  for (x=[347,390,432.5,475,516,559]) bench(x, 1, 1, 1, 22);  bench(637, -1, 1, 1, 22);
  bench(645, 1, 1, 2, 21);  group(688, 1, 2, 21);  group(776.5, 1, 2, 21);  bench(899, -1, 1, 2, 21);
  at_floor() for (i=[0:4]) { translate([s(902+i*6),-yw,0]) cube([.45,s(28),i_fl+.3]);  if (i<4) translate([s(902),-yw+s(i*9),0]) cube([s(24)+.45,.45,i_fl+.3]); }     // a grating by the partition
  far_end(934);
}
// ---- Cafe car ----
// Points of the plan: model X, and Y toward the bar
module slab(p, h, t=2) { linear_extrude(s(h)) polygon(p*s(1)); }
module stool(x, y) at_floor(x) translate([0,s(y),0]) { cylinder(d1=s(14), d2=s(5), h=s(5), $fn=32); cylinder(d=1.3, h=s(27), $fn=32); translate([0,0,s(22)]) cylinder(d1=1.3, d2=s(13), h=s(5.5)); translate([0,0,s(27.5)-e]) cylinder(d=s(13), h=s(2.5)); }
module counter(p, h=42) at_floor() {                                                                // a standing counter: top on a panel, sloped under the top so that it prints without supports
  n = len(p)-1;
  for (i=[0:n-1]) {
    hull() for (j=[i,i+1]) translate([s(p[j][0]),s(p[j][1]),0]) cylinder(d=1.1, h=s(h), $fn=24);
    hull() for (j=[i,i+1]) translate([s(p[j][0]),s(p[j][1]),s(h)-2.0]) { cylinder(d1=1.0, d2=s(15), h=1.5, $fn=32); translate([0,0,1.5-e]) cylinder(d=s(15), h=.6, $fn=32); }
  }
}
module cafe() {
  bent_wall([[72,3.5],[78,.5],[120,.5],[148,4.5],[184,5],[219,5],[265.5,5]], [1,4]);                 // restroom, and the conductor's office
  wall_y(152.5, 4.7, s(9));  toilet(130);  basin([138,149], [15,30]);
  basin([159,181], [7,49]);  basin([232,263], [8,20]);  basin([222,263], [22,57]);                   // cabinets and the desk
  at_floor(211) side(-1) translate([0,s(33),0]) { cylinder(d=s(12), h=s(18), $fn=24); translate([-s(10),-s(8),0]) cube([s(5.5),s(16),s(36)]); }       // its chair
  for (x=[157,181]) closet(1, [x,x+25], 29);  at_floor() slab([[205,29],[233,29],[226,60],[205,60]], 100);
  counter([[272.5,-12.2],[312,-3.2]]);  counter([[348.7,1.9],[387,4.9],[424.7,4.3]]);  counter([[461.4,1.9],[510.4,-5]]);        // seven stools at three curved counters
  for (q=[[279,-27.6],[305,-22.2],[361.6,-14],[388,-12.6],[414.2,-12.6],[470.4,-16.2],[497.5,-20.4]]) stool(q[0], q[1]);
  at_floor() slab([[510.4,0],[537.5,-2],[534.4,-24.6],[525.4,-57.6],[510.4,-57.6]], 42);
  for (x=[346.6,430.7]) at_floor(x) translate([0,-yw,0]) intersection() { union() { cylinder(d=1.6, h=s(40), $fn=24); translate([0,0,s(33)]) cylinder(d1=1.6, d2=s(20), h=s(9)); } translate([-10,0,0]) cube(20); }       // small shelves at the windows, here on legs
  // The galley: a counter for serving at its open end, then a long curved wall up to the ceiling, with the work counters behind it
  front = curve([[602.5,-12.5],[625.7,-16.5],[665,-19.5],[708,-21],[762.4,-19.2],[816.5,-10.1],[876.7,4.9],[920,15.1]]);
  at_floor() {
    slab([[592.6,60],[594.5,25],[602.5,-12.5],[625.7,-16.5],[665,-19.5],[690,-20.5],[690,-3],[640,-1],[620,4],[612,25],[610,60]], 42);
    for (i=[0:len(front)-2]) if (front[i][0]>688) hull() for (q=[front[i],front[i+1]]) translate([s(q[0]),s(q[1]),0]) cylinder(d=part_t, h=45, $fn=24);
    slab([[690,-20.5],[690,-2],[815,-2],[815,-10.3],[762.4,-19.2],[708,-21]], 36);
    slab([[628,30],[876,30],[876,60],[628,60]], 36);
    difference() { slab([[628,41],[876,41],[876,60],[628,60]], 84); for (x=[640:30:850]) translate([s(x),s(40),s(55)]) cube([s(24),s(6),s(22)]); }
    for (q=[[886,42],[886,20],[907,31]]) translate([s(q[0]),s(q[1]),0]) cylinder(d=s(17), h=s(40), $fn=32);           // three round containers
    slab([[920,15.1],[965.3,15.1],[965.3,60],[920,60]], 110);                                          // lockers
    for (x=[630,655]) translate([s(x),-s(14),s(41)]) cube([s(14),s(8),s(8)]);                           // registers
    slab([[943.7,-60],[965.3,-60],[965.3,-15.5],[943.7,-15.5]], 100);
  }
  at_floor(902) for (i=[-1,1]) translate([i*s(8),-yw+s(8),0]) translate([-s(1),-s(10),0]) cube([s(2),s(22),s(80)]);       // two telephones, between three panels
  at_floor(902) translate([-s(1),-yw,0]) cube([s(2),s(20),s(80)]);
}
module tray2d(g=0) intersection() { plan(.4); translate([-5,-yw-g]) square([400,2*(yw+g)]); }
module interior() difference() {
  union() {
    intersection() { furniture(); under_ceiling(); linear_extrude(100) tray2d(e); }
    translate([0,0,zf]) linear_extrude(i_fl) tray2d();
  }
  both_ends() for (k=[-1,1]) side(k) translate([x_scr-boss[0]/2-.4,boss[1]-.4,zf-1]) cube([boss[0]+.8,10,boss[2]+40]);   // screw blocks
}
// Cut square across, in the leg room between two rows; in the cafe between the counters and the bar. Only the floor crosses there
x_half   = type=="cafe" ? 566 : type=="first" ? 507.5 : 473;
half_gap = 0;                                                // for a control in the checks
module half(front) intersection() {
  children();
  translate([front ? -10 : s(x_half)+half_gap,-50,0]) cube([front ? s(x_half)+10 : 300,100,100]);
}

// ================= Truck =================
// After the photo of a coach truck in the data sheet: swing arms that carry the journal boxes, coil springs inside them, a frame that dips between the
// wheels, air springs in the middle, and long dampers along the outside. Heights and the length of the arms by eye   [P][S]
module coach_frame_2d() { za=wheel_d/2; mx() offset(.4) offset(-.8) offset(.4)
  polygon([[-.5,6.6],[4.4,6.6],[7.4,z_piv],[xa+2.6,z_piv],[xa+3.3,z_piv-.9],[xa+3.3,3.2],[xa+2.4,2.6],[xa-2.6,2.6],[xa-3.8,3.7],[9,3.9],[6.5,3.1],[-.5,3.1]]); }
module coach_face() { za=wheel_d/2;
  mx() translate([xa,y_fr[1]-e,za]) rotate([-90,0,0]) { cylinder(d1=5.6, d2=4.4, h=.7); cylinder(d1=4.0, d2=3.4, h=y_cap-y_fr[1]); }           // journal box
  mx() translate([xa-4.6,y_fr[1]-.25,0]) coil(4.4, z_piv, 2.1);                                               // primary spring
  mx() translate([xa+2.6,y_fr[1]-.2,0]) { cylinder(d=1.3, h=z_piv, $fn=24); translate([0,0,0]) cylinder(d=1.3, h=1, $fn=24); }
  mx() translate([9.0,y_fr[1]-e,4.4]) cube([1.0,.55,z_piv-4.4]);
  for (i=[-1,1]) translate([0,y_fr[1]+.1,5.1+i*0]) rotate([0,90,0]) cylinder(d=1.5, h=15, center=true, $fn=32);                          // damper along the frame
  translate([0,y_air,0]) rotate_extrude($fn=48) polygon([[0,4.6],[2,4.6],[2,6.2],[2.9,7.1],[2.9,8.5],[2.5,z_piv],[0,z_piv]]);      // air spring: in one piece, or Bambu Studio fails on a sliver between its steps
}
module truck(jd=journal_d, grip=clip_grip, land=.25) truck_core(z_piv, wheel_d, xa, jd, grip, land) {
  coach_frame_2d();
  difference() { coach_face(); translate([-50,-50,-10]) cube([100,100,12.4]); }
}

// ================= Output =================
// tools/build.py works the big parts out once, saves them exactly (nef3) in the folder pre, and reuses them for everything else.
// fresh: a part to work out again all the same, for the controls that change its size
pre = "";  fresh = "";
gear = "";  swing = [0,6,12];  lower = [1,3,6,10];
ch = one ? "one" : "two";
module the_shell()    if (pre=="" || fresh=="shell") shell(); else import(str(pre, "/shell_", type, ".nef3"));
module the_chassis()  if (pre=="" || fresh=="chassis") chassis(); else import(str(pre, "/chassis_", "coach", ".nef3"));
module the_interior() if (pre=="" || fresh=="interior") interior(); else import(str(pre, "/interior_", type, ".nef3"));
module trucks_on(a=0) for (i=[0,1]) translate([s(trucks[i]),0,0]) rotate(a) children();
module axles() for (i=[-1,1]) translate([i*xa,0,wheel_d/2]) children();
module on_axle() if (gear=="hollow") hollow_wheelset(wheel_d); else if (gear=="metal") metal_wheelset(wheel_d); else if (gear=="flush") metal_wheelset(wheel_d, len=20.5); else wheelset(wheel_d);
module running() { if (gear=="metal" || gear=="flush") truck(metal_d); else truck(); axles() on_axle(); }
module the_running() if (pre=="" || fresh=="running") running(); else import(str(pre, "/running_coach", gear=="" ? "" : "_", gear, ".nef3"));
module assembly() {
  color("silver") the_shell();
  color("#444") the_chassis();
  color("#456") the_interior();
  trucks_on() { color("#333") truck(); color("#987") axles() wheelset(wheel_d); }
}
// Whole car fused into one solid, for sharing and viewing. Parts overlap by a few hundredths of a
// millimeter so that they join, and the bearings are filled. Not meant to be taken apart.
module assembled() {
  the_shell();
  translate([0,0,.02]) the_chassis();
  translate([0,0,-.01]) the_interior();
  trucks_on() translate([0,0,.03]) {
    truck();
    axles() { wheelset(wheel_d); for (k=[-1,1]) translate([0,k*(tr_y-1.1),0]) rotate([90,0,0]) cylinder(d=journal_d+.6, h=1.2, center=true); }
  }
}
other = "business";  pose = [s(Lb)+gap,0,0];  turns = [-20,0,20];  move = [0,0,0];  tilt = [0,0,0];  sp_up = 0;  pull = 0;  lift = 0;
module end_of(far) intersection() { union() children(); translate([far ? s(Lb)-60 : other=="power" ? s(827)-60 : -10,-50,0]) cube([70,100,100]); }
module diag() rotate(plate_angle) translate([-s(Lb)/2,0,0]) children();
wheel_fits = [-.06, -.02, .02, .06];   coup_leaf = [.7, .6, .5];  jt_fits = [.025];                           // what to try: thickness of the couplers' springs; clearance of the chassis joint
function is(name) = part == name;
if (has(part, "assembly_"))       assembly();
else if (has(part, "assembled_")) assembled();
else if (has(part, "save_shell")) render() shell();
else if (has(part, "save_chassis")) render() chassis();
else if (has(part, "save_interior")) render() interior();
else if (has(part, "save_running")) render() running();
else if (has(part, "shell_"))     diag() translate([0,0,-s(z_sill)]) the_shell();
else if (is("chassis"))           diag() rotate([180,0,0]) translate([0,0,-zf]) the_chassis();                             // turned over: flat floor on the bed
else if (is("chassis_front"))     diag() rotate([180,0,0]) translate([0,0,-zf]) chassis_cut(false);
else if (is("chassis_rear"))      diag() rotate([180,0,0]) translate([0,0,-zf]) chassis_cut(true);
else if (is("splice"))            translate([-s(x_cut),0,0]) rotate([180,0,0]) translate([0,0,-z_sp-sp[2]]) splice();         // the screw heads' side up
// only the joint of the two-piece chassis, with its plate, to try the fit: 32 mm of the real parts, lying as they are printed
else if (is("joint_test"))      { for (r=[0,1]) translate([(r?1:-1)*11,0,zf]) rotate([180,0,0]) translate([-s(x_cut),0,0]) intersection() { chassis_cut(r==1); translate([s(x_cut)-16,-50,-5]) cube([32,100,60]); }
                                  translate([0,36,0]) translate([-s(x_cut),0,0]) rotate([180,0,0]) translate([0,0,-z_sp-sp[2]]) splice(); }
// the couplers by themselves: a detachable pair, a bar, and the ends of two chassis with their pads, to screw them to
else if (is("coupler_test"))    { couplers(gap);  translate([0,29,0]) coupler_bar(gap);
                                  for (i=[0,1]) translate([16,-4+i*26,zf]) rotate([180,0,0]) intersection() { chassis(); translate([-5,-10,-5]) cube([19,20,60]); } }
// to find the best fit in one print: couplers with three springs, one dot for the firmest, three for the softest; and short pieces of the chassis joint
else if (is("coupler_fits"))    for (i=[0:2], j=[0,1]) translate([i*26,j*15,0]) coupler_hook(gap, coup_fit, i+1, coup_leaf[i]);
else if (is("wheel_fits"))      wheels(wheel_d, fits=wheel_fits, dots=[1,2,3,4]);                     // wheels to glue, each with another fit: one dot is the tightest, four the loosest
else if (is("joint_fits"))      for (i=[0:len(jt_fits)-1], k=[0,1]) translate([i*34+(k?6:-6),0,zf]) rotate([180,0,0]) translate([-s(x_cut),0,0]) difference() {
                                  intersection() { chassis_cut(k==1, jt_fits[i]); translate([s(x_cut)-10,-50,-5]) cube([20,100,60]); }
                                  for (n=[0:i+1]) translate([s(x_cut)+(k?7.5:-7.5),(n-1)*2.5,z_sp+sp[2]-.5]) cylinder(d=1.2, h=1.1, $fn=16); }
else if (has(part, "interior_") && has(part, "_front")) translate([0,0,-zf]) half(true) the_interior();
else if (has(part, "interior_") && has(part, "_rear"))  translate([-s(x_half),0,-zf]) half(false) the_interior();
else if (is("truck"))         rotate([180,0,0]) translate([0,0,-z_piv]) truck();             // turned over as well
else if (is("wheels"))        wheels(wheel_d);
else if (is("wheels_tight"))  wheels_tight(wheel_d);
else if (is("wheels_hollow")) wheels_hollow(wheel_d);
else if (is("truck_metal"))   rotate([180,0,0]) translate([0,0,-z_piv]) truck(metal_d, .23, 0);     // for bought wheelsets, straight on their axles
else if (is("wheels_metal"))  wheels_metal();                                               // sleeves for bought wheelsets in the regular truck
else if (is("coupler_bar"))   coupler_bar(gap);
else if (is("coupler_hook"))  couplers(gap);
// interference checks: each should come out empty. touch() tests its first child against each of the others: the same as against all of them fused, but faster
else if (has(part, "check_chassis"))  intersection() { the_shell(); translate([0,0,-.02]) the_chassis(); }
else if (has(part, "check_insert"))   intersection() { the_shell(); for (z=[1,3]) translate([0,0,-z]) the_chassis(); }
else if (has(part, "check_interior")) touch() { translate([0,0,.02]) the_interior(); the_shell(); the_chassis(); }
else if (has(part, "check_halves"))   difference() { the_interior(); half(true) the_interior(); half(false) the_interior(); }       // the halves make up the whole tray
else if (has(part, "check_lower"))    for (z=lower) intersection() { the_shell(); translate([0,0,-z]) the_interior(); }   // tray on its way up into the shell
else if (has(part, "check_swing"))    for (a=swing) touch() { trucks_on(a) the_running(); translate([0,0,.02]) the_chassis(); the_shell(); }
else if (is("check_axles"))    intersection() {
  if (gear=="metal" || gear=="flush") truck(metal_d); else truck();
  axles() on_axle();
}
else if (is("check_sleeve"))   intersection() {            // sleeves on their axles, between the wheels
  for (i=[0,1]) translate([i*20,0,0]) rotate([90,0,0]) translate([0,0,-sleeve_l/2]) sleeve(i==0 ? metal_d : 2.0);
  for (i=[0,1]) translate([i*20,0,0]) metal_wheelset(wheel_d, i==0 ? metal_d : 2.0);
}
else if (has(part, "check_screws"))   touch() {            // screws in place, with the way in for a screwdriver as wide as the head
  union() {
    both_ends() for (k=[-1,1]) translate([x_scr,k*y_scr,z_cb]) screw();
    for (t=trucks) translate([s(t),0,z_seat(z_piv)]) screw();
    for (x=x_coup) translate([x,0,z_coup-coup_t]) screw();
  }
  the_shell();  the_chassis();  the_interior();  trucks_on() truck();
}
// the chassis in two pieces, with its plate and screws in place. sp_up moves the plate up into them, pull the rear half away along the car, lift upward
else if (is("check_splice"))   { touch() { chassis_cut(false); translate([pull,0,lift]) chassis_cut(true); translate([0,0,sp_up]) splice(); splice_at() translate([0,0,z_sp+sp[2]-1]) screw(); }
                                 touch() { translate([0,0,sp_up]) splice(); chassis_cut(true); splice_at() translate([0,0,z_sp+sp[2]-1]) screw(); } }
else if (is("check_joint"))    intersection() { chassis_cut(false); translate([pull,0,lift]) chassis_cut(true); }                                                  // the halves alone, on their way together
else if (is("check_cut"))      difference() { chassis(); chassis_cut(false); chassis_cut(true); splice_hole(.01); splice_at() cylinder(d=screw_pilot+.02, h=20);       // together they are the whole one
                                 translate([0,0,-5]) linear_extrude(60) difference() { cut_2d(jt_b+.01); cut_2d(-jt_b-.01); } }
else if (is("check_glue"))     check_glue(wheel_d);
// Two cars coupled on a curve. This car's far end meets the other one, which tools/build.py places: pose = [x, y, angle] of its axes, from this car's.
// other: "business" (its X = 0 end) or "power" (its rear end). The coupler is one bar here, as wide as the detachable one where that is wider
else if (is("check_coupled"))  let(p1=[s(Lb)-x_pin,0], q=[other=="power" ? s(827)-x_pin : x_pin,0],
    p2=[pose[0]+q[0]*cos(pose[2]), pose[1]+q[0]*sin(pose[2])], d=p2-p1) touch() {
  union() { translate([p1[0],p1[1],0]) rotate(atan2(d[1],d[0])) coup_room(norm(d));  end_of(true) { the_shell(); the_chassis(); } }
  translate([pose[0],pose[1],0]) rotate(pose[2]) end_of(false) { import(str(pre, "/shell_", other, ".nef3")); import(str(pre, "/chassis_", other=="power" ? "power" : "coach", ".nef3")); }
}
// the coupler against the car it is on, and against its trucks
else if (is("check_coupler"))  touch() { translate([s(Lb)-x_pin,0,0]) for (a=turns) rotate(a) coup_room(2*x_pin+gap); the_chassis(); for (a=swing) trucks_on(a) the_running(); }
// one detachable coupler in the other. move: shifted by this much, mm; tilt: turned about the middle of the joint, degrees: [one rail higher, one end higher, to the side]
else if (is("check_hook"))     intersection() { coupler_hook(gap); translate([0,0,coup_h/2]) translate(move) rotate(tilt) translate([0,0,-coup_h/2]) rotate(180) coupler_hook(gap); }
