# Amtrak Acela Express, HO scale (1:87.1)

![An eight-car Acela Express of the early 2000s, seen from the front](docs/train.jpg)

The first Acela Express as delivered, 2000 to about 2002: two power cars and six coaches, as on the real train. The whole set is 2.32 m (7' 7") long.

| Place in the train | Car | Source | Print |
|---|---|---|---|
| 1 and 8 | Power car | `power.scad` | 2 |
| 2 | First class, 44 seats | `acela.scad` | 1 |
| 3, 4, 6 | Business class, 65 seats | `acela.scad` | 3 |
| 5 | Cafe car | `acela.scad` | 1 |
| 7 | End Business class, 65 seats | `acela.scad` | 1 |

- **Couplers:** bars for sets that stay together, and couplers that come apart by lifting a car, each in three lengths for wide or tight curves.
- **Pantographs:** one lowered, one raised. They plug onto the roof, and either fits either place.
- **The nose is sealed.** Its hatch is only engraved.
- **Decals** for all eight cars of one real train, Trainset 13.

Made for a Bambu X1C in PLA, with the standard **0.4 mm nozzle for every part**. **Test-printed so far: the couplers, the joint of the two-piece chassis, and the glued wheels. All three fit;** nothing else has been printed yet. Everything passes the software checks under "Rebuilding," and the screws, axle clips, and wheels are those of the M3 and Amfleet below.
Before a whole car, print one truck and try the wheels in it. If your printer or plastic is another one, print `plates/Fit_test.3mf` too: the chassis joint, and wheels in four fits.

**For other projects:** what the test prints taught about clearances, snap catches, and solid parts is in [RESEARCH.md](RESEARCH.md#for-other-projects).

![The nose of power car 2033](docs/nose.jpg)

![The front from above](docs/front.jpg)

![Both sides of the power car and of all four types of coach](docs/cars.jpg)

## Family photo
![NYC Subway R46, LIRR M3, Amfleet I, and Acela Express on four tracks](docs/family.jpg)

Four trains of the Northeast, all in HO and all made the same way, as they looked around 2001. From the left:
- [**NYC Subway R46**](https://github.com/jsoltren/nyc_subway_r46)
- [**Long Island Rail Road and Metro-North M3**](https://github.com/jsoltren/lirr_mnr_m3)
- [**Amtrak Amfleet**](https://github.com/jsoltren/amfleet), in Acela Regional paint
- **Acela Express**, this one

None of the others is needed to build this one.

## Parts

| File in `stl/` | Qty | What it is | Size (mm) |
|---|---|---|---|
| **Each coach** | | | |
| `shell_first`, `shell_business`, `shell_cafe`, or `shell_end` | 1 | body with its ceiling and luggage bins built in, open windows | 303 long; 239 x 239 on the bed |
| `interior_..._front`, `interior_..._rear` | 1 each | the two halves of the interior for the same type | 133 to 163 x 29 |
| `chassis` | 1 | floor, skirts, underfloor boxes. **The same for all four types** | 235 x 235 on the bed |
| or `chassis_front`, `chassis_rear`, `splice` | 1 each | the same chassis in two pieces that interlock, and the plate over the joint | 121 x 121 and 138 x 138 on the bed, 25 x 23 |
| `truck` | 2 | coach truck in one piece | 42 x 31 |
| `wheels` | 2 | 4 wheels, 36 in, three dots, and 2 axles, to glue | |
| `wheels_tight` | 2 | 4 more wheels for the same axles, two dots: tighter, to try without glue | |
| **Each power car** | | | |
| `shell_power` | 1 | body from the cab to the rear, with roof equipment | 181 x 181 on the bed |
| `nose` | 1 | nose cone with the plow, glued on in front of the cab | 30 x 33 x 23 |
| `chassis_power` | 1 | floor, skirts, belly | 180 x 180 on the bed |
| `interior_power` | 1 | cab with desk and seats, machinery room | 174 x 174 on the bed |
| `truck_power` | 2 | power truck in one piece | 40 x 29 |
| `wheels_power` | 2 | 4 wheels, 40 in, with brake discs, three dots, and 2 axles, to glue | |
| `wheels_power_tight` | 2 | 4 more wheels for the same axles, two dots: tighter, to try without glue | |
| `pantograph_down` | 1 or 2 | lowered pantograph, one piece | 23 x 22 |
| `pantograph_up` | 0 or 1 | raised pantograph, three pieces that plug together | 45 x 27 |
| **Couplers, for each joint** | | | |
| `coupler_bar_5`, `_8`, or `_11` | 1 | bar for cars that stay together | 28, 31, 34 long |
| `coupler_hook_5`, `_8`, or `_11` | 1 | or a pair of halves that come apart | each 18 to 21 x 13 |
| **Instead of the above** | | | |
| `wheels_hollow`, `wheels_power_hollow` | 2 | wheels and hollow axles to screw together instead of gluing: 8 more screws for each car | |
| `truck_metal`, `truck_power_metal` | | trucks with smaller bearings, for bought metal wheelsets | |
| `wheels_metal` | | not wheels, but sleeves to put bought wheelsets in the regular trucks | |
| `assembled_...` | | a whole car fused into one solid, to look at and share | |

Also needed: **M2 x 6 self-tapping screws** with 5 mm pan heads, 6 for each car (4 for the shell, 2 for the trucks) and 2 for each coupler: **62 for the train.** With wheels that screw together it is 126. The two-piece chassis needs glue, or 2 more for each coach. Glue for the wheels, interiors, and noses, and clear sheet for the windows.

![Exploded view of the power car: nose, shell, pantographs, interior, chassis, trucks](docs/power.jpg)

![Exploded view of a Business class car](docs/coach.jpg)

The pictures are computer renderings of the STLs, painted, with the decals on and clear sheet in the windows.

## Printing
Two Bambu Studio projects with everything placed and set up. Use one or the other. They differ only in the coaches:

| | `plates/Acela_plates.3mf` | `plates/Acela_one_plate_per_car.3mf` |
|---|---|---|
| Coach chassis | **one piece: stronger, less work. Recommended** | two pieces that interlock |
| Prints for a coach | body and interior, 6.6 to 7.5 h; chassis, trucks, and wheels, 3.3 h | one, 9.6 to 10.5 h |
| Colors | silver bodies and gray chassis without painting | one color for each car |

**The first can also make a car a day:** the body overnight, the chassis plate during the day. The second is for when only the nights are free.

A coach is 301 mm long, too long for the shell and a chassis in one piece to lie side by side on the bed. The power car is shorter: it has one plate in both files.

**`Acela_plates.3mf`**

| Plate | Times to print for the train | Time, each | Plastic, each |
|---|---|---|---|
| 1, power car: everything for one | **2** | 8.5 h | 132 g |
| 2, Business class body and interior | **3** | 7.3 h | 108 g |
| 3, End Business class body and interior | **1** | 7.5 h | 112 g |
| 4, First class body and interior | **1** | 7.2 h | 109 g |
| 5, Cafe car body and interior | **1** | 6.6 h | 107 g |
| 6, coach chassis, trucks, wheels, couplers | **6** | 3.3 h | 54 g |

14 prints, about 80 hours and 1.2 kg of plastic.

**`Acela_one_plate_per_car.3mf`**

| Plate | Times to print for the train | Time, each | Plastic, each |
|---|---|---|---|
| 1, power car | **2** | 8.5 h | 132 g |
| 2, Business class | **3** | 10.3 h | 161 g |
| 3, End Business class | **1** | 10.5 h | 164 g |
| 4, First class | **1** | 10.2 h | 161 g |
| 5, Cafe car | **1** | 9.6 h | 159 g |

8 prints, about 78 hours and 1.2 kg. Times and weights are Bambu Studio's estimates.

![First layer of the whole Business class car on one plate, from the sliced file](docs/plate.png)

1. Open it with Bambu Studio 2.9.2 or later, as a project, not "import geometry only." Do not use auto-arrange or auto-orient.
2. Check the plate type. It is set to **Smooth PEI Plate / High Temp Plate** with the bed at 65 °C, for a Garolite (G10) plate; let it warm up for 10 minutes. For another plate, choose it from the list, and for smooth PEI itself put the bed back to 55 °C.
3. Slice, look at the preview, and print.

- **These plates slice without warnings but have not been printed yet.** One failed part can spoil a whole plate, so print a truck by itself first.
- **Colors:** where a whole car is on one plate, everything has one color. In `Acela_plates.3mf`, print the bodies in silver and the chassis plate in dark gray.
- Set in it, for the 0.4 mm nozzle: "0.12mm Fine" and Arachne walls for everything, 3 walls for the shells, 100% infill for the couplers, and for wheels that are glued; outer brims for the chassis, interiors, axles, nose, and pantographs, outer and inner for the shells.
- **Supports: a single line down the middle of the shell's ceiling,** 6 mm wide, and a little under its four screw blocks. The type is "tree (manual)," which supports only what is marked. Do not change it to "tree (auto)."
  Scrape the screw blocks flat afterwards, because the chassis seats there.
- To print a part by itself, delete everything else from its plate. For the other kinds of wheels, see "Wheels," delete the wheels and axles from the plate and add the STLs instead. Print every part the way its STL lies.
- If the axles fall out of the trucks, raise `clip_grip` in `shared.scad` by 0.04 at a time; if they are hard to push in, lower it.
- `python3 plates/make_plates.py` rebuilds both projects and the two test plates from the STLs. It needs NumPy, and stops if parts come too close to each other or to the edge.

## Couplers
![Bars in three lengths, a coupled pair of detachable couplers, and a pair apart](docs/couplers.jpg)

| | For | How |
|---|---|---|
| `coupler_bar` | sets that stay together, like the draw bars of the real train | one bar between two cars, a screw at each end |
| `coupler_hook` | places where you want to take the train apart | half a bar on each car. Lift one car to separate them, lower it to couple |

Both halves of a `coupler_hook` are the same, so any car goes with any other, either way around. A good start is bars within pairs of coaches and hooks between the pairs and at the power cars.

**Choose the length by your tightest curve.** The number is the gap between the cars in mm.

| Length | Gap | Curve radius, at least | S-curve with no straight track in between |
|---|---|---|---|
| 5 | true to scale | 44 in | 60 in |
| **8**, on the plates | 1.6 times | 30 in | 40 in |
| 11 | 2.2 times | 22 in | 30 in |

These are from the software check, with the cars just not touching; allow a little more. The same pads also take Kadee-type knuckle couplers in their boxes. There is no coupler at the nose. For other lengths:
`openscad -o bar.stl -D 'part="coupler_bar"' -D gap=9 acela.scad`.

**Both kinds are 6 mm tall** and lie with a wide flat face against the pad under the car. The screw heads sink into them from below.
- **The detachable ones** hold with two T-shaped tabs, side by side, in slots of the same shape, and **click together:** at the end of each slot is a thin spring with a ridge, which drops into a groove in the tip of the tab. One car can ride 0.5 mm higher than the other, lean 7 degrees, or pitch 7 degrees.
- **To take them apart,** hold one car down and lift the other. It is made to be easy for a child: about 3 N, the weight of 300 g, by calculation. To couple, press down until it clicks.
- **Print them solid.** In the projects they are set to 100% infill. If you print an STL by itself, set that too, with the rectilinear pattern.
- **Put the sunk side down,** with the numbers and the wide holes for the screw heads facing the track. Two halves only fit when both are this way around.
- **The fit was chosen in test prints,** with springs of three thicknesses: 0.6 mm was perfect and is in the files. 0.7 mm was a little snug, 0.5 mm a tiny bit loose: good for smaller children, but it may loosen with time. To change it, set `leaf_t` in `shared.scad`. `stl/coupler_fits.stl` has all three, with one dot for the firmest.
- `plates/Joint_test.3mf` has one pair at the present fit, a bar, and two pieces of chassis with pads to screw them to.
- If the tabs themselves are tight in the slots, even without the click, raise `coup_fit` by 0.03. Export the `coupler_hook` files again after any change.

## Putting it together
**Coaches.** The front is the restroom end, with the extra narrow windows on one side.
1. **Wheels.** Every car's plate has **two sets, marked with dots on the back: eight wheels with two dots, which are tighter, and eight with three.** There are axles for one set. Trim the brim off the axles and try the wheels with two dots first. Where they go all the way in and sit firmly, no glue is needed. Otherwise take the ones with three dots: put a drop of glue in the recess in the back of a wheel and push the axle in until it stops, then do the other end. The bottoms of the recesses set the gauge, 14.4 mm between the backs of the wheels. Check that they run true before the glue sets. Throw away the wheels that are left.
2. **Trucks.** Press each wheelset into the truck from below: the axle snaps into the clips inside and turns there. The outside frames are only for show.
3. **Two-piece chassis only:** see below. Join the halves first.
4. Glue the two halves of the interior onto the chassis. Keep glue out of the screw holes.
5. Lower the shell over both, the restroom windows over the restrooms, and screw it on from below through the four holes near the ends.
6. Screw the trucks on, just loose enough to turn. Do not use longer screws: they come up through the floor.
7. Screw a coupler to the pad at each end, just loose enough to turn.

![The two-piece chassis, upside down: fingers that interlock, and the plate that goes over them](docs/joint.jpg)

**The two-piece chassis.** The fingers carry the load; the plate only keeps them from sliding apart again. No screws are needed.

**Try the joint first.** The fit in the files, 0.05 mm between the faces, was perfect in our print. `plates/Fit_test.3mf` has a short piece of it. `plates/Joint_test.3mf` has the ends of the two halves and the plate, cut from the real parts (`stl/joint_test.stl`), and next to them the couplers (`stl/coupler_test.stl`). 54 minutes, 13 g.

1. Cut the brim out from between the fingers, and scrape their bottom edges, which were on the bed.
2. Try it dry. Lay one half upside down on a flat surface and press the other down into it from above. If it is too tight, scrape the fingers, or raise `jt_c` in `acela.scad` by 0.005 and export the halves again.
3. Put glue on the fingers, press the halves together on the flat surface, and glue `splice` into its recess, countersinks up. Leave it lying flat until the glue is hard.
4. To be able to take it apart, leave out the glue and use two M2 x 6 screws through the plate. That is weaker than glue: RESEARCH.md has the figures.

**Power car.** The same, and:
- Glue the nose cone to the front of the shell. Three square pegs set its place. The joint is where the real car has one: in front of the sand hatch, and under the lip below the windshield.
- Glue `interior_power` onto `chassis_power`, cab to the front.
- Push the pantographs onto the pegs on the roof. For the raised one, plug the arm into the base and the head onto the arm, with a drop of glue.

![The lowered and the raised pantograph](docs/pantographs.jpg)

**The train.** With the First class end at the left, the restrooms are at the left on First, Cafe, and the Business class car next to the End car, and at the right on the other two Business class cars and the End car.

## Interior
![Interiors, from the back: First, Business, End Business, Cafe](docs/interior.jpg)

![The cafe car with a wall taken away](docs/cutaway.jpg)

- **Seats, tables, restrooms, and closets follow a floor plan of the whole train,** seat for seat and facing the same way: 65 in Business class and End Business, 44 in First. They are where the plan has them to about an inch, 0.3 mm on the model.
- **Business class** has rows without tables. **End Business** has six tables between facing seats, **First** has four for four and one for two, and seats in 1 + 2 that change sides at the middle of the car. Each of them has a single seat with a table at the wheelchair space.
- The cafe car has a counter for serving, the galley behind a long curved wall, three standing counters with seven stools, small shelves at the windows, two telephones, and the conductor's office with a desk.
- **The power car** has its machinery in the middle with a passage on each side, and two seats in the cab, as in the plan. The plan does not say how high the machines are or what they do, so their heights are guesses.

## Chassis
`docs/chassis_labels.pdf` names the parts of both chassis, both trucks, and the power car's roof, and shows how certain each name is. `python3 docs/chassis_labels.py` redraws it from the STLs.

## Wheels
![Coach truck, power car truck, and a wheelset to glue, taken apart](docs/truck.jpg)

The coaches have **36-inch wheels** (10.5 mm), the power cars **40-inch** (11.66 mm). There are three ways to do it:
1. **All printed,** as on the plates: `truck` + `wheels`, glued. For the power car `truck_power` + `wheels_power`. Or, to take them apart again, `wheels_hollow` and `wheels_power_hollow` with 8 more screws for each car; those have not been printed for this project.
2. **Bought wheels, for running:** `truck_metal` + metal HO 36-inch wheelsets, or `truck_power_metal` + 40-inch ones, RP-25 code 110, with a 3/32 in (2.38 mm) shaft between the wheels. Measure it first: few makers publish it.
   For another shaft: `openscad -o truck_metal.stl -D 'part="truck_metal"' -D 'metal_d=2.2' acela.scad`.
3. **Bought wheels in the regular trucks:** `wheels_metal` sleeves on the shafts, two for 3/32 in and two for 2.0 mm.

**Two dots or three.** Both kinds fit the same axles. The recess of the wheels with two dots is 0.02 mm narrower than the axle, so some may hold without glue, which saves time. With three dots it is 0.02 mm wider: easy to push on, and to be glued. Wheels are cheap, 0.2 to 0.3 g each, so each plate has a full set of both. Whether the wheels without glue stay in gauge over time has not been tested; check it now and then, 14.4 mm between the backs, and glue any that move.

**Gluing them up.** Print `wheels` and their axles solid, with 100% infill, as in the projects. Trim the brim off the axle well: what is left of it makes that end a hair wider. Put a drop of glue in the recess in the back of a wheel, push the axle in until it stops, and do the other wheel. The bottoms of the recesses set the gauge, 14.4 mm between the backs of the wheels. See that they run true before the glue sets. Wheels and axles of other versions, or of the M3 and Amfleet, do not go together with these: the recess is deeper here and the axle longer.

**The fit was chosen in test prints:** the recess is 0.02 mm wider than the axle, which also takes axles that came out a hair wide. 0.12 and 0.18 mm were too loose to use. For another printer, `plates/Fit_test.3mf`, 37 minutes and 6 g, has four fits, with dots on the backs of the wheels. Try them without glue and put the best one into `axle_fit` in `shared.scad`:

| Dots | Recess wider than the axle, `axle_fit` |
|---|---|
| 1, tightest | -0.06 mm, so narrower |
| 2 | -0.02 mm |
| **3,** in the files | 0.02 mm |
| 4, loosest | 0.06 mm |

No bought wheelset has been tried. Trucks turn 12 degrees each way without touching anything.

## Decals and paint
One PDF per car, everything with spares, at full size. **The power cars have the whole front too:** blue band with the headlights, dark roof of the cab with windshield frame and number, both sides of the cab, the red line around the nose, and the small red Amtrak. Print at 100%; the rulers must measure 100 mm.

| Car | Trainset 13 |
|---|---|
| Power cars | [2033](decals/Acela_power_2033.pdf), [2027](decals/Acela_power_2027.pdf) |
| First class | [3213](decals/Acela_first_3213.pdf) |
| Business class | [3537](decals/Acela_business_3537.pdf), [3529](decals/Acela_business_3529.pdf), [3552](decals/Acela_business_3552.pdf) |
| Cafe car | [3318](decals/Acela_cafe_3318.pdf) |
| End Business class | [3408](decals/Acela_end_3408.pdf) |

| Page | Print on | What is on it |
|---|---|---|
| 1 | clear waterslide film | red stripes, numbers, Amtrak, and on the power car the word acela and the red line for the nose |
| 2 | white waterslide film | the leaves of the coaches, or the logos and the front of the power car |
| 3 | paper | where each one goes, on both sides |
| 4 | paper | power car only: where the pieces of the front go |
| last | paper | paint colors and order of work |

For another car: `python3 decals/decals.py cafe 3316` (power, first, business, end, or cafe; number). It needs pycairo. Home printers cannot print white, hence the two films.
The data sheet shows only one side of the First, Cafe, and End cars. The other side is assumed to be its mirror image.

## Rebuilding

    python3 tools/build.py                  # all STLs and all checks, 5 to 20 minutes on 24 cores
    python3 tools/build.py shell_first      # one part
    python3 tools/build.py --checks         # only the fit checks

It needs OpenSCAD, NumPy, and SciPy. It checks:
- **Meshes:** every file is read back and must be closed, with no open or non-manifold edges and the right number of solids. PrusaSlicer gives a second opinion if it is installed. Parts must fit the bed, and the assembled cars must have the published size.
- **Fit, for all five types of car:** shell, chassis, and interior do not touch when assembled, nor on the way in. Trucks swing 12 degrees each way with printed and bought wheels. Axles turn freely. Screw heads reach their seats. The nose and both pantographs go on. The halves of the two-piece chassis slide together, grip within 0.12 mm when pulled, fit their plate and screws, and make up the whole one.
- **Couplers:** two coupled cars, on curves and S-curves of the radii above, for every length; the couplers swing 15 degrees without touching the chassis, or the trucks when those turn 12 degrees. The two halves of the detachable one slide together, have the play given above, grip within 0.2 mm when pulled, and catch within 0.8 mm when lifted.
- **Controls:** cases that must collide, to show that the checks can fail.

`tools/check_gcode.py` lists the long bridges in a sliced plate and weighs its supports.
`python3 docs/pictures.py` redraws the pictures in this file from the STLs and the decals. It needs Blender, OpenSCAD, and pycairo, and for the family photo also the three other projects, next to this one.

## Accuracy
See [RESEARCH.md](RESEARCH.md) for all sources and how sure each thing is.
- Length, width, height, floor, truck centers, wheelbase, and wheels are the figures published by Bombardier and Alstom in 2001. The shapes, windows, doors, and floor plans are measured from the drawings in the same data sheet, and checked against photos.
- **The nose** is measured in eleven photos, because the drawings do not show how flat its faces are. RESEARCH.md tells how.
- Bodies are at the true length, and with the 5 mm couplers the train is too.
- Ribs, grilles, and the pantographs are coarser than the real ones, so that a 0.4 mm nozzle can print them.
- The ceiling is simplified to print with little support.
- Underfloor boxes follow only the dark shapes under the skirts in the drawings.
- Left out: wipers, mirrors, hoses and cables between the cars, brakes other than the discs of the power car's wheels, and the coupler behind the nose.

## License
- **Models and documents** (`stl/`, `docs/`, the PDFs, README, and RESEARCH): CC BY 4.0, see `LICENSE`.
- **Code** (`.scad`, `.py`): MIT, see `LICENSE-CODE`.

Amtrak and Acela are trademarks of Amtrak. This project has no connection with Amtrak, Bombardier, or Alstom.
