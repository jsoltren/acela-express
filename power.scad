// Amtrak Acela Express, the power car of the first generation (Alstom/Bombardier, 1998-2001), numbers 2000 to 2039.
// Parametric HO model for 3D printing, made for a 0.4 mm nozzle. Output is in millimeters. The coaches are in acela.scad; what both share, in shared.scad.
//
// Prototype dimensions are in INCHES and pass through s(). Mechanical things (walls, clearances, screws) are in real MILLIMETERS.
//
// Axes: X along the car, Y across, Z up from top of rail. X = 0 is the tip of the nose.
// Four parts make the body: the nose, printed standing on its back so that its layers run around it, up to the joint in front of the sand hatch and the
// lip under the windshield, where the real one has joints too; the shell, printed standing on the edge above the red stripe; the chassis with the skirts, printed upside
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
x_seam  = 79.5;                      // joint between the nose and the cab     [P]
// Nose and cab. The real ones are flat panels that meet in creases, and are made here as they look to have been designed: two bodies cut each other. The
// upper one has the flat hood, the flat windshield and the slanted panels beside them; the lower one the upright sides and the blunt front. All creases,
// from the lip across the nose to the edge below the cab windows, are where the two meet. Measured in eleven photographs whose cameras were
// worked out together from 40 points on the car, and scaled by the data sheet: see RESEARCH.md, "The nose".
up_pts = [  // x, top on the center line, by how much it is lower at the shoulders, half width to the corner of the shoulder, radius there, and the crease: half width, height
  [-4.51,43.4,0.8,22,16,23,38], [3.69,51.3,0.9,24,16,27,47.6], [10.86,58,1,28,15,31.6,53.4],
  [18.03,64.7,1.1,31.6,14,35.4,57.3], [26.94,73.1,1.2,34.8,12,38.4,61.2], [41.59,86.9,1.2,37.8,11,42.4,71.6],
  [59.01,103.3,1.1,40.4,10,47.1,83.9], [62.08,105.8,0.8,40.9,10,47.9,86], [65.16,107.3,0.6,41.3,10,48.6,88.1],
  [71.31,111.1,0.4,41.8,11,50.2,92.3], [79.5,116.6,0.4,42.6,12,52.2,97.9], [97.94,129.4,0.5,44.5,13,55.2,106.6],
  [112.29,139.6,0.6,46,13,57,112.8], [123.55,147.4,0.8,46.8,14,58.3,117.4], [138.92,156.6,1.3,47.7,17,59.7,123.3],
  [154.29,163.2,1.9,48.7,19,60.6,128.6], [169.66,167.6,2.5,49.6,21,61.1,133.4], [184,169.3,3,50.2,22,61.3,137.5],
  [200,168.7,3.2,50.4,22,61.4,140.4], [222,166.4,3.2,50.4,22,61.4,141.5]
];
plan_pts = [  // the sides where they are widest: x, half width
  [0,0], [0.1,5], [0.61,10.5], [1.64,16], [3.18,21.2], [5.22,25.6], [7.79,29.4], [10.86,32.6], [14.96,35.8], [20.08,38.6],
  [26.94,41.4], [41.59,46.4], [56.96,51.2], [79.5,56.3], [107.16,60], [142,62.2], [164.53,62.55], [184,62.6], [222,62.5]
];
wide_pts = [  // height at which they are widest
  [0,46], [26.94,49], [79.5,56], [142,60], [184,62], [222,62]
];
foot_pts = [  // how far in they are at 13 in
  [0,11], [26.94,12], [79.5,11.5], [184,12], [222,12]
];
bend_pts = [  // how suddenly they turn in below
  [0,1.35], [79.5,1.35], [107.16,1.6], [142,2.1], [184,2.6], [222,2.6]
];
front_pts = [  // height, and how far back the front is there
  [13,26], [15,24], [17,20.69], [20,15.16], [24,10.14], [28,6.76], [32,4.2], [36,2.25], [40,0.92],
  [44,0.15], [47,0], [50,0.36], [54,1.74], [60,4.51], [70,10.04], [90,22.54], [130,44], [175,50]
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
// Smooth curves through these points. They never swing past a point, so flat stretches stay flat (Fritsch and Carlson's monotone cubic)
function grad(t, i, c) = let(n=len(t)-1, h=function(k) t[k+1][0]-t[k][0], v=function(k) (t[k+1][c]-t[k][c])/h(k), end=function(a, b) let(d=((2*h(a)+h(b))*v(a)-h(a)*v(b))/(h(a)+h(b)))
    d*v(a)<=0 ? 0 : v(a)*v(b)<=0 && abs(d)>3*abs(v(a)) ? 3*v(a) : d)
  n==1 ? v(0) : i==0 ? end(0,1) : i==n ? end(n-1,n-2) : v(i-1)*v(i)<=0 ? 0 : let(p=2*h(i)+h(i-1), q=h(i)+2*h(i-1)) (p+q)/(p/v(i-1)+q/v(i));
function grads(t) = [for (i=[0:len(t)-1]) [1, for (c=[1:len(t[0])-1]) grad(t,i,c)]];
function smooth(t, g, x) = let(i=max(0,min(len(t)-2, len([for (r=t) if (r[0]<=x) 1])-1)), h=t[i+1][0]-t[i][0], u=max(0,min(1,(x-t[i][0])/h)))
  t[i]*((1+2*u)*(1-u)*(1-u)) + g[i]*(h*u*(1-u)*(1-u)) + t[i+1]*(u*u*(3-2*u)) - g[i+1]*(h*u*u*(1-u));
function steps(t, long) = concat([for (i=[0:len(t)-2]) let(a=t[i][0], b=t[i+1][0], n=ceil((b-a)/long(a)-.01)) for (k=[0:n-1]) a+(b-a)*k/n], [t[len(t)-1][0]]);
up_g = grads(up_pts);  wide_g = grads(wide_pts);  foot_g = grads(foot_pts);  bend_g = grads(bend_pts);  front_g = grads(front_pts);
function up_at(x) = smooth(up_pts, up_g, x);
up = [for (x=steps(up_pts, function(x) x<76 ? 3.6 : x<150 ? 4.6 : 8)) up_at(x)];
front = [for (z=steps(front_pts, function(z) z<56 ? 1.7 : z<112 ? 4 : 9)) smooth(front_pts, front_g, z)];
hatch = 26.94;                                                // from the joint of the hatch on, x, the sides go straight back; before it they turn into the front
plan_g = grads(plan_pts);
turn_p = [for (p=plan_pts) if (p[0]<=hatch) p];               // round the front: steps by angle, as the curve starts out square to the middle
turn_d = [for (n=len(turn_p)-1, i=0; i<=n; i=i+1) i==0 ? [0,1] : i==n ? unit(plan_g[n]) : let(a=turn_p[i]-turn_p[i-1], b=turn_p[i+1]-turn_p[i]) unit(a*norm(b)/norm(a)+b*norm(a)/norm(b))];
plan_c = concat([for (i=[0:len(turn_p)-2]) let(a=turn_p[i], b=turn_p[i+1], c=ctrl(a,turn_d[i],b,turn_d[i+1]), n=ceil(acos(min(1,turn_d[i]*turn_d[i+1]))/facet_deg+.01))
  for (j=[0:n-1]) let(t=j/n) a*(1-t)*(1-t)+c*2*t*(1-t)+b*t*t], [for (x=steps(plan_pts, function(x) x<100 ? 5 : 8)) if (x>=hatch) smooth(plan_pts, plan_g, x)]);
// Lower body: x, half width; share of the setback in front; and the lean of the sides: how far in at the crease, height of the crease, of the widest point, how far in at 13 in, and how suddenly
low = [for (p=plan_c) let(x=max(p[0],hatch), u=up_at(x), w=lookup(x,plan_c), c=p[0]<hatch ? p[1]/w : 1) [p[0], p[1], max(0,1-p[0]/hatch), (w-u[5])*c, u[6], smooth(wide_pts,wide_g,x)[1], smooth(foot_pts,foot_g,x)[1]*c, smooth(bend_pts,bend_g,x)[1]]];
function pw(v, p) = pow(max(0,v), p);
function at(t, x, c) = lookup(x, [for (r=t) [r[0], r[c]]]);
function reach(a, b, c, r) = min(r*tan((180-acos(unit(a-b)*unit(c-b)))/2), .95*norm(a-b), .9*norm(c-b));      // from b to where its rounding starts
function round_to(a, b, c, r, n) = let(u=unit(a-b), v=unit(c-b), k=u*v, h=reach(a,b,c,r), w=sqrt((1-k)/2))      // arc in the corner b
  [for (i=[0:n]) let(q=i/n, m=(1-q)*(1-q)+2*q*(1-q)*w+q*q) (b+u*h)*((1-q)*(1-q)/m)+b*(2*q*(1-q)*w/m)+(b+v*h)*(q*q/m)];
function mirrored(h) = concat(h, [for (i=[len(h)-1:-1:0]) if (h[i][1]>e) [h[i][0],-h[i][1],h[i][2]]]);
// Upper body: a ring around each cross-section, from the middle of the top; inches
function up_ring(q) = let(zs=q[1]-q[2], c=[q[3],zs], v=[q[5],q[6]]-c, l=norm(v), d=v/l, f=c+d*70, a=[.6*q[3],q[1]-q[2]*.36], h=reach(a,c,f,q[4]), far=max(1.15*l,h+14))       // the slanted side is divided, because it is twisted
  mirrored([for (p=concat([for (i=[0:3]) let(y=.6*q[3]*i/4) [y, q[1]-q[2]*pow(y/q[3],2)]], round_to(a, c, f, q[4], 10), [for (i=[1:6]) c+d*(h+(far-h)*i/6)], [c+d*far+[30,-8], c+d*far+[30,-160], [8,-160]])) [q[0],p[0],p[1]]]);
// Lower body: its outline in plan at height z. lean: how far in the side is there
function lean(r, z) = z>r[5] ? let(t=min(1.6, (z-r[5])/(r[4]-r[5]))) r[3]*(t<1 ? pow(t,1.35) : 1+1.35*(t-1)) : r[6]*pow((r[5]-z)/(r[5]-13), r[7]);
function setback(z) = lookup(z, front);
low_all = concat(low, [[Lp, for (c=[1:7]) low[len(low)-1][c]]]);
function low_half(z) = [for (r=low_all) [r[0]+setback(z)*r[2], r==low_all[0] ? 0 : max(.6*r[1],r[1]-lean(r,z)), z]];
function low_ring(z) = let(h=low_half(z)) concat(h, [for (i=[len(h)-1:-1:1]) [h[i][0],-h[i][1],z]]);
up_all = concat(up, [[Lp, for (c=[1:6]) up[len(up)-1][c]]]);
up_rings  = [for (q=up_all) up_ring(q)];
low_rings = [for (q=front) low_ring(q[0])];
// The rings moved in by g mm, square to the surface, but each within its own plane: a is the axis that stays
function shrunk(rings, g, a) = g==0 ? rings*s(1) : let(k=len(rings), m=len(rings[0]), gi=s_in(g)) [for (i=[0:k-1]) [for (j=[0:m-1])
  let(du=rings[min(k-1,i+1)][j]-rings[max(0,i-1)][j], dv=rings[i][(j+1)%m]-rings[i][(j+m-1)%m], q=cross(du,dv), n=a==2 && rings[i][j][0]>Lp-1 ? [0,q[1],0] : q, f=a==0 ? n[1]*n[1]+n[2]*n[2] : n[0]*n[0]+n[1]*n[1], l=norm(n))
    (rings[i][j]+[a==0 ? 0 : n[0], n[1], a==0 ? n[2] : 0]*(gi*l/max(f,1e-9)))*s(1)]];
module loft(r) let(k=len(r), m=len(r[0])) polyhedron([for (q=r) each q], concat([[for (j=[0:m-1]) j]],
  [for (i=[0:k-2], j=[0:m-1]) each [[i*m+j, (i+1)*m+j, (i+1)*m+(j+1)%m], [i*m+j, (i+1)*m+(j+1)%m, i*m+(j+1)%m]]], [[for (j=[m-1:-1:0]) (k-1)*m+j]]), convexity=6);
module upper(g=0, from=0) loft(shrunk([for (k=[from:len(up_rings)-1]) let(r=up_rings[k]) [for (i=[len(r)-1:-1:0]) r[i]]], g, 0));
module lower(g=0) let(whole=abs(g)<.33, n=len(low_all), m=len([for (r=low_all) if (r[0]<hatch-.01) 1]))              // moved farther than that, only from the hatch on: the nose is solid
  loft(shrunk([for (r=low_rings) let(q=whole ? r : concat([[hatch,0,r[0][2]]], [for (i=[m:len(r)-1]) if (i<len(r)-m+1) r[i]])) [for (i=[len(q)-1:-1:0]) q[i]]], g, 2));
module skinned(g=0, from=0) intersection() { upper(g, from); lower(g); }                        // from: leave out this many stations in front; the inside does not need them
// The body moved out by g, above height zb (mm)
module body(g=0, zb=s(z_sill)) intersection() { skinned(-g); translate([-5,-50,zb]) cube([400,100,100]); }
sill_y = [for (q=low_half(z_sill)) if (q[0]>=x_seam-6) [q[0],q[1]]];                       // half width at the bottom edge of the shell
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
  intersection() { skinned(wall+g, len([for (q=up) if (q[0]<70) 1])); inch([x_fr,x_re], [-80,80], [z_floor,190]); }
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
module side_win_2d(g=0) offset(delta=g) offset(s(1)) offset(delta=-s(1)) polygon([[147.2,138.3],[129.4,138],[121.3,131.8],[120.7,118.3],[147.1,128.2]]*s(1));             // [P]
glass_x = [67.5,109.5];                                       // the windshield, from its lower to its upper edge
module panes_2d(g=0) for (k=[-1,1]) scale([1,k]) offset(delta=g) offset(s(1.5)) offset(delta=-s(1.5)) polygon([[glass_x[0],3],[glass_x[1],3],[glass_x[1],36],[glass_x[0],33.5]]*s(1));   // from above  [P]
module bent_2d(p, w) line_2d(concat([for (i=[0:len(p)-2], t=[0:.25:.8]) let(a=p[max(0,i-1)], b=p[i], c=p[i+1], d=p[min(len(p)-1,i+2)]) (b*2+(c-a)*t+(a*2-b*5+c*4-d)*(t*t)+(b*3-a-c*3+d)*(t*t*t))/2], [p[len(p)-1]]), w);       // a line bent smoothly through the points
module line_2d(p, w=.36) for (i=[0:len(p)-2]) hull() for (q=[p[i],p[i+1]]) translate(q*s(1)) circle(d=w, $fn=12);
module diamond(d, h) rotate([0,-90,0]) rotate(45) translate([0,0,h/2-e]) cube([d,d,h], center=true);

// ================= Nose =================
// It ends at the joint in front of the sand hatch and under the lip below the windshield. The lip, and a wedge under it, belong to the shell; the wedge's
// underside slopes at 45 degrees or more, so that neither part needs supports
pegs = [[-9.5, 58], [9.5, 58], [0, 72]];                      // y in mm, z in inches: they set the nose on the shell
lamps = [[-23.2,94.3], [-7.9,94.4], [7.9,94.4], [23.2,94.3]];                                        // y, z   [P]
lip = [[60,104],[69,105.6],[x_seam,107.3]];                   // lower edge of the lip, from the side   [P]
module wedge(g=0) translate([0,0,g]) hull() for (k=[-1,1]) scale([1,k,1]) {
  for (p=[[60,0,104],[60,36,104],[56,0,108],[56,34,108],[68.5,41.4,105.5],[68.5,45.8,110],[x_seam+1,46.7,107.5],[x_seam+1,53,113.8],[x_seam+1,0,83.5],[x_seam+1,27,83.5]])
    for (z=[p[2],130]) translate([p[0],p[1],z]*s(1)) cube(e);
}
module front_cut(d=.3) difference() { children(); skinned(d); }                                      // engraves the children into the surface
module nose_all() difference() {
  union() {
    difference() { intersection() { skinned(); inch([-1,x_seam], [-80,80], [0,130]); } wedge(); }
    plow();
  }
  front_cut(.32) {
    translate([s(26.6),-50,0]) cube([.42,100,s(80)]);                                                // joint all round the hatch over the coupler
    both_sides() { bent_2d([[27.2,70],[29.2,66],[30,58],[29.2,51],[27.2,46]], .3);                   // the panels beside it
      line_2d([[66,33.8],[68.5,24],[70.5,13]], .36);                                                 // joint in the skirts
      ring(.32) offset(.5) ditch_2d(); }                                                             // frames of the ditch lights
    translate([0,0,s(68)]) linear_extrude(s(57)) {                                                   // only the hood: lower down this would come out at the belly
      for (k=[-1,1]) scale([1,k]) line_2d([[26.8,34.4],[61,36.2]], .36);                             // joints beside it
      line_2d([[44.4,-35],[44.4,35]], .3);                                                           // lower edge of the panel with the headlights
    }
    for (l=lamps) translate([s(35),s(l[0]),s(l[1])]) rotate([0,90,0]) difference() { cylinder(d=s(8.6)+1.3, h=s(25)); translate([0,0,-1]) cylinder(d=s(8.6)+.5, h=20); }      // rims of the headlights
  }
  for (l=lamps) translate([0,s(l[0]),s(l[1])]) rotate([0,90,0]) {                                    // headlights: bores with a lens at the bottom
    difference() { translate([0,0,s(40)]) cylinder(d=s(8.6), h=s(15.5)); translate([0,0,s(57)]) sphere(d=s(10)); }
  }
  difference() {                                                                                     // ditch lights: sunk, with a lens
    both_sides() ditch_2d();
    skinned(.8);
    for (k=[-1,1]) side(k) translate([s(59.5),s(50),s(43.2)]) rotate([90,0,0]) cylinder(d=s(6), h=5, center=true);
  }
}
module ditch_2d() offset(s(2.4)) offset(delta=-s(2.4)) polygon([[42.2,36.6],[41.8,40.5],[44,43],[57.5,49],[62,47.6],[64.6,41.4],[62.4,37.6],[45,35.2]]*s(1));              // [P]
module nose() difference() {
  nose_all();
  for (p=pegs) translate([s(x_seam)+e,p[0],s(p[1])]) diamond(3.3, 3.6);
}
// The plow, measured in four photos: a deep blade, bowed a little and with chamfered corners, held by a bolted bracket at each end; behind them the lower edge
// steps up to shallow wings, which lean in toward the rail and end in a slope [P]. Hollow behind the blade. It prints standing on the joint: nothing overhangs
module spots(p, g=0) hull() for (q=p, k=[-1,1]) translate([q[0]*s(1), k*max(0,q[1]*s(1)-g), q[2]*s(1)]) cube(e, center=true);
plow_up = 14.5;                                               // its top, inside the body
module plow() {
  difference() {
    union() {
      spots([[40,0,4.4],[42,27.6,4.4],[47.5,31.5,4.4],[50.6,36.2,4.6],[53.9,36.6,8.2], [37,0,plow_up],[39.8,29,plow_up],[46.5,33.2,plow_up],[50.6,36.9,plow_up],[53.9,37.3,plow_up]]);
      spots([[50.6,36.4,8.2],[75,37.4,7.8],[x_seam,39.4,12.4], [50.6,36.9,plow_up],[x_seam,39.6,plow_up]]);
    }
    spots([[50.5,30,3],[56,34,3],[x_seam+1,36,3], [56,28,10.5],[x_seam+1,35.5,10.5]], 1.1);
  }
  for (k=[-1,1]) {                                            // brackets, and their bolts
    hull() for (z=[4.4,12.6], q=[[47.6,31.3+(z-4.4)*.18],[50.2,35.8+(z-4.4)*.07]]) translate([s(q[0]),k*s(q[1]),s(z)]) sphere(d=.75, $fn=8);
    for (z=[6.4,10.6], t=[.25,.8]) translate([s(47.4+3.1*t),k*(s(31.4+4.5*t+(z-4.4)*.12)+.25),s(z)]) sphere(d=.7, $fn=10);
  }
}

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
      both_sides() vent_2d();
    }
  }
  intersection() { body(.42); both_sides() polygon([[50,104],[60,104],[69,105.6],[x_seam,107.3],[88,109.6],[80,109.8],[71,108.7],[64.5,107.4],[50,107.4]]*s(1)); }          // the lip, tapering out toward the rear   [P]
  intersection() { body(.6); both_sides() for (x=rails) translate([s(x)-.35,s(64)]) square([.7,s(51)]); }    // handrails
  intersection() { body(relief); both_sides() for (x=[592,650]) rbox(x-7, x+27, 41, 49, 1); }
}
module vent_2d() for (i=[0:5]) translate([s(195),s(148.6)+i*.55]) square([s(15),.3]);                 // louvers beside the cab's roof   [P]
module seams() difference() {                                 // engraved: joints between the panels, and hatches
  union() {
    linear_extrude(s(180)) {
      for (k=[-1,1]) scale([1,k]) { line_2d([[66,35.6],[113,38.8]], .3); line_2d([[113.5,39],[137,40.6],[165,42],[183.5,42.3]], .3); }        // frame of the windshield, and strips along the roof
      line_2d([[113,-38.8],[113,38.8]], .3);
      line_2d([[165,-17],[138,-17],[138,17],[165,17]], .28);
    }
    inch([183.5,184.9], [-80,80], [0,142]);
    inch([686,687.4], [-80,80], [0,142]);  inch([805,806.4], [-80,80], [0,157]);
    both_sides() { ring(-.4) offset(s(2)) offset(delta=-s(2)) polygon([[70,54],[107.6,56.6],[106.5,86.9],[70,78.6]]*s(1));                   // sand hatches: in front they end at the joint
      for (q=[[85,68.5],[113,91]]) translate([s(q[0]),s(q[1])]) difference() { circle(d=s(7)); circle(d=s(7)-.8); }
      ring(-.4) polygon([[100,112.6],[100.7,120],[117.6,125.6],[118.4,117.4]]*s(1));  ring(-.4) rbox(770, 783, 104, 119, 1.5); }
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
      intersection() { union() { body(); trim(); } union() { inch([x_seam,Lp], [-80,80], [z_sill,200]); wedge(.12); } }
      cavity();
      seams();
      roof_cut();
      along([box_x[0],box_x[1]]) difference() { translate([-50,s(143)]) square([100,50]); box_2d(); }
      intersection() { linear_extrude(100) panes_2d(); inch([x_fr,180], [-80,80], [90,200]); }       // windshield
      difference() { intersection() { linear_extrude(100) panes_2d(); inch([60,x_fr+1], [-80,80], [90,200]); } skinned(1.5); }          // in front of the cab's wall it is a sunk panel, like the top of the desk behind the glass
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
module cab_seat(y) at_floor(120) translate([0,s(y),0]) {
  cylinder(d=s(9), h=s(12), $fn=32);
  translate([-s(10),-s(10),0]) hull() { translate([s(6),s(6),s(8)]) cube([s(8),s(8),.1]); translate([0,0,s(15)]) cube([s(20),s(20),s(4)]); }
  translate([s(6),-s(9.5),s(15)]) hull() { cube([s(5),s(19),s(4)]); translate([s(4),0,s(28)]) cube([s(4),s(19),.5]); }
}
module box(x, y, h, z=0) at_floor() translate([s(x[0]),s(y[0]),s(z)]) cube([s(x[1]-x[0]),s(y[1]-y[0]),s(h)]);
// Where things stand is from the plan "Acela Express Interior Layout" [D]; what they are, and how high, it does not say [G]. They stand along the middle, with a passage on each side.
// +Y is the side with the smaller box of the two beside the seats
module furniture() {
  at_floor() {
    hull() { translate([s(86),-20,0]) cube([s(14),40,s(33)]);  translate([s(86),-20,0]) cube([s(20),40,s(24)]); }          // desk across the cab, under the windshield
    for (y=[-24,24]) translate([s(92),s(y-13),s(20)]) cube([s(6),s(26),s(17)]);                                        // instruments
  }
  for (y=[-25,23]) cab_seat(y);
  box([153,166], [7.5,21], 20);  box([168,177], [-16,16], 76);  box([176,185], [-9,11], 50);         // behind the seats
  at_floor() for (k=[-1,1]) side(k) hull() for (p=[[166,45],[180,27]]) translate([s(p[0]),s(p[1]),0]) cylinder(d=part_t, h=s(76), $fn=24);        // doors to the cab, open
  for (x=[199,221.3,243.6]) box([x,x+22.4], [15,29], 72);  for (y=[-31,-8]) box([250,266], [y,y+23.1], 72);         // two rows of cabinets around a middle one
  box([201,238], [-10,12], 56);  box([240,251], [-21,12], 64);  box([185.5,212], [-30,-9.9], 44);
  difference() {                                                                                    // the long block, in four sections
    box([285,524], [-30.5,30.5], 74);
    for (x=[328,384,466]) { at_floor() translate([s(x)-.25,-20,-1]) cube([.5,20-s(29),40]);  at_floor() translate([s(x)-.25,s(29),-1]) cube([.5,20,40]);  box([x-.9,x+.9], [-40,40], 200, 73); }
    box([280,328.1], [4.5,40], 200, 50);
  }
  at_floor() for (q=[[297,12],[314,18]]) translate([s(q[0]),s(q[1]),0]) cylinder(d=s(14), h=s(66), $fn=32);
  box([534.6,587], [-30.5,30.5], 74);
  box([619,648], [-10.1,11], 48);  box([611,644], [-17,-10], 30);
  box([656,714], [8,32], 60);  box([657,714], [-30.5,-14], 52);  at_floor(705) translate([0,-s(2.4),0]) cylinder(d=s(12), h=s(40), $fn=32);
  box([719,741], [-18,14.5], 56);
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
gear = "";  swing = [0,6,12];  turns = [0];  lower = [1,3,6,10];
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
else if (is("wheels_power_tight"))  wheels_tight(wheel_d, true);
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
else if (is("check_power_coupler"))  touch() { translate([x_coup,0,0]) for (a=turns) rotate(a) coup_room(2*x_pin+5); the_chassis(); for (a=swing) trucks_on(a) the_running(); }
// pantographs on their pegs, down and up, at both places; and the parts of the raised one in each other
else if (is("check_power_pan"))      for (i=[0,1]) touch() { translate([0,0,.02+push]) pan_at(i) { pantograph_down(); pan_raised(); } the_shell(); }
else if (is("check_power_arm"))      intersection() { translate([0,arm_t/2,1.2+.01]) rotate([90,0,0]) linear_extrude(arm_t) arm_2d(); union() { pan_base(); translate([s(p_top[0]),0,1.2+s(p_top[1])+.92]) pan_head(); } }
else if (is("check_power_glue"))     check_glue(wheel_d);
