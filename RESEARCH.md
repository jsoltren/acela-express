# Acela Express research notes

Findings behind `acela.scad`, `power.scad`, and `shared.scad`, 2026-12-31, with the test prints up to 2027-01-02. Heights are above top of rail; lengths on the coaches are from the restroom end, on the power car from the tip of the nose.
Left and right are as you face that end. HO conversion: mm = inches x 25.4 / 87.1. Numbers in [brackets] are in the list of sources at the end.

Confidence: **B** published by the builders [1], **D** measured in the drawings of the same data sheet, **P** by eye or measured from photos, **G** guess, **S** simplified for printing.

## The train
First generation, built by Bombardier and Alstom, 20 trainsets, in service from December 2000 [1, 2, 3]. The model shows them as delivered, 2000 to about 2002.

| Place | Car | Numbers | Doors |
|---|---|---|---|
| 1 | Power car | 2000-2039 | |
| 2 | First class | 3200-3219 | at the restroom end only |
| 3, 4 | Business class | 3500-3559 | both ends |
| 5 | Cafe car | 3300-3319 | both ends |
| 6 | Business class | 3500-3559 | both ends |
| 7 | End Business class | 3400-3419 | at the restroom end only |
| 8 | Power car | 2000-2039 | |

- The order and the way each car faces are from the train drawing in the data sheet, with power car 2006 at the left: restrooms of First at the left, 3500 and 3501 at the right, Cafe at the left, 3502 at the left, 3400 at the right.
- **The decals are for a real train, Trainset 13:** 2033, 3213, 3537, 3529, 3318, 3552, 3408, 2027, accepted June 7, 2001 [4]. The list gives the cars; which of the three Business class cars stood where is taken from its order.
- Trainset 14 was 2015, 3208, 3525, 3536, 3317, 3527, 3418, 2010; Trainset 8 was 2019, 3218, 3559, 3548, 3315, 3558, 3416, 2014 [4].

## Main dimensions

| | Power car | Coach | From |
|---|---|---|---|
| Length | 21,219 mm, 69' 7 3/8" | 26,645 mm, 87' 5" | B |
| Width | 3,175 mm, 10' 5" | 3,162 mm, 10' 4 1/2" | B |
| Height | 4,318 mm, 14' 2" | 4,232 mm, 13' 10 5/8" | B |
| Floor | 1,466 mm, 57 3/4" | 1,295 mm, 51" | B |
| Truck centers | 10,744 mm, 35' 3" | 18,135 mm, 59' 6" | B |
| Wheelbase | 2,845 mm, 9' 4" | 3,000 mm, 9' 10" | B |
| Wheels | 1,016 mm, 40" | 914 mm, 36" | B |
| Doorway | | 825 mm, 32 1/2" | B |
| Body, end to end | 827" | 1032" | D |
| Gap between the cars | 17" | 17" | D: with it the bodies add up to the published lengths |
| Bottom edge of the body, where silver changes to gray | 41" | 41" | D, P |
| Roof between the air conditioners | | 155.6" | D |
| Windows, over the frame | | 68.7" and 26" wide, 81.6 to 115" high | D |

- Whole train: 202,308 mm, 663' 8 7/8" [1]. That is 2.32 m in HO.
- Seats: Business and End Business 65, First 44, Cafe none, 304 in all [1]. JRTR [5] gives 304 too. The floor plans were counted: 65 and 44.
- The coach's cross-section is from the tilting diagram in the data sheet, which proved to be to scale: 62.2" to each side at its widest.
- Couplers on the real train: Tightlock with a type H head behind the nose, semi-permanent draw bars between the cars [1]. So **bars are what the prototype has.**

## Where the shapes come from

| Item | From | |
|---|---|---|
| Nose, cab, and plow | measured in eleven photos, see "The nose" | P, D |
| Seam of the nose cone, 79.5" from the tip | the joint of the real car in front of the sand hatch, and the lip below the windshield | P |
| Windshield, side windows, lights, hatches, lip | the same photos | P |
| Roof of the power car | side view and P6; the width of the open part by eye | D, P |
| Ribbed panel | position D; 0.95 mm apart on the model, far coarser than the real one | S |
| Windows and doors of each coach, each side | side views in the data sheet; far sides from the floor plans, as the drawings show one side of each | D |
| Interiors of the coaches | floor plan [14], see "Interiors"; furniture after P20 to P27 | D, P |
| Cab and machinery room | places from the same plan; heights are guesses, and the desk is after what photos show through the windshield | D, G |
| Coach truck | photo in the data sheet | P |
| Power car truck | photos from the side, partly in shadow | P, G |
| Underfloor boxes | dark shapes below the skirts in the drawings. Their use is not known, see `docs/chassis_labels.pdf` | G |
| Ends of the coaches | P8, a coach being built, and P9 | P |
| Pantographs | side view of the lowered one, P6; heavier than scale. Which one is raised in the pictures is a free choice | D, S |

The nose of the real car opens over a coupler. Here only its joint is engraved.

## Interiors
Measured in the plan "Acela Express Interior Layout" [14], which shows all eight cars.

- **Scale:** it is only 900 pixels wide, 2.7" to a pixel. The seven piers between the wide windows, whose places are known from the data sheet, set the scale of each car; they fit within 0.2 to 0.6". The Business cars, drawn separately, agree with each other within about an inch.
- **Which way a seat faces** is from the thick side of its outline, the back.
- **The seats add up to the published numbers:** 65, 65, and 44, each with the single seat at the wheelchair space.
- **The data sheet [1] has another plan, and the two do not agree:**

| | Plan [14], used here | Data sheet, used before |
|---|---|---|
| Business class | no tables; a few rows face each other | the same tables as End Business |
| First class, restrooms | two | one, and an attendant's place |
| First class, tables | four for four, one for two, and the wheelchair space | more small ones for two |
| Partition with a door between restrooms and seats | none drawn | drawn |
| Power car | each machine drawn | one gray block |
| Cafe car's restroom end | toward End Business | toward First class |

- Both have the machinery in the middle, with a passage on each side. Before this, the model had cabinets along the walls.
- **Which plan shows the trains as they ran in the early 2000s is not known.** P22 shows a table in an Acela in 2009, without saying which car.
- **Changed to fit the model:** the tray is 100" wide inside, the car about 114", so seats and tables are a little narrower. The closets by the far end of First and End Business reach up to 3" further into the aisle, to leave enough plastic beside the screw blocks. Left out: two small round things at the rear wall of the power car, where its screws are, and the ledge under the cafe's windows, which would be outside the tray.
- **The galley:** the plan does not show heights. Photos show a counter for serving at its open end, and a wall behind it. So the first 8 feet are 42" high, and the curved wall after them goes up to the ceiling.

## The nose
The first version was drawn as 70 smooth cross-sections traced from the side view and the plan in the data sheet. It had the right outline and the wrong shape: rounded all over, like a bullet. Neither drawing shows
that the real nose is **made of nearly flat faces that meet at soft edges.** It was done again from photos.

**How it was measured.** Up to 40 points that can be told apart in several photos (corners of windshield, windows, and hatches, headlights, joints) were marked by hand in eleven photos: P2, P11, P16, and P28 to P35. One calculation
(bundle adjustment) then found where each camera stood and where each point is, taking the car to be symmetric, with the outline and the lengths of the data sheet to set the scale. What is left over is 1.7 to 3.7 pixels per photo, at a width of 1920.
Points measured in different photos agree within about an inch, 0.3 mm on the model. Then the surface itself was fitted, and laid over the photos to check it.

**What came out:**
- **An upper body:** the flat hood, which carries on straight through the windshield into the roof, with a rounded shoulder on each side, and below that a flat side that slants outward. The side windows are in this slanted side.
- **A lower body:** upright, slightly barrel-shaped flanks, widest 46 to 62" above the rail, and a blunt front that leans back under the chin.
- The crease that runs from the headlights back below the side window, and the front edge of the hood, are simply where the two meet. The lower edge of the blue band follows that crease.
- In `power.scad` both bodies are smooth curves through the measured points (`up_pts`, `plan_pts`, `front_pts`, and so on), and the car is their intersection. The curves never swing past a point, so what is flat stays flat.
- **Lip** below the windshield, 1.5" out, which runs around to the sides and fades behind the main joint.
- **Main joint:** 79.5" from the tip. The old seam at 66" was a joint in the skirts, not the one of the nose. The real joint leans back above 98"; the model's is straight, under the lip.
- **The plow is not a block.** Four photos (P28, P30 to P32), with the cameras known: a blade 55" wide across the front, bowed 2" and leaning back toward the bottom, 4.4" above the rail; its ends are chamfered, with a bracket and four bolts at
  each. Behind the brackets the lower edge steps up 4" to a shallow wing that leans in and rises into the skirt 80 to 85" from the tip. On the model it ends at the joint, 79.5".

| Checked against the photos | Model |
|---|---|
| Lower edge of the blue band, 10 places, distance from the middle of the car | within 0.4" |
| Number on the hood, two photos | 23" wide, 14.6" high. The first decals had 44 x 13.5" |

- **Simplified:** the lip is thicker than scale, the wipers are left out, the joints are grooves 0.3 to 0.4 mm wide, and the bottom of the belly is steeper near its lower edge.
- **Weak spots:** the underside of the belly is in shadow in every photo. No photo shows the plow from straight ahead.

## Livery
As delivered: bare stainless steel, dark gray skirts, a red stripe along the bottom edge of the body, and large leaves in teal, dark blue, green, and yellow across the ends of the coaches. No other scheme is included.

- **Leaves:** traced from the side views in the data sheet, which show one side each of First, Cafe, and End, and both sides of Business class. P5, cafe car 3316 in February 2002, agrees with the Cafe drawing, except that the green leaf lies
  partly over the teal one there; the decal follows the photo.
- **Assumed:** the undrawn sides of First, Cafe, and End are mirror images of the drawn ones.
- **Power car, sides:** logo, "acela," number, "F," and "Amtrak" measured in P1 and P3.
- **Power car, front:** the blue band, the dark gray around the windows, the red line, the small red "Amtrak," and the number are measured in the photos listed under "The nose." P11 shows the front as delivered, with the red "Amtrak";
  later it was replaced by a blue logo. `decals/nose.py` reads the shape from `power.scad` and lays each colored area out flat. The strips next to the joints are exact; across the rounded shoulder the film has to give a little.
- **Lettering:** Lato and Nimbus Sans are the nearest free fonts, not the originals.
- Colors were matched by eye. No paint numbers were found.

## Couplers
New in this project. They use pads like those that the M3 and Amfleet models have for Kadee-type boxes, 11.52 mm above the rail, here with an M2 x 6 screw 7 mm from the end of the body.

- **`coupler_bar`** is one piece with two eyes. Like the draw bars of the real train, it stays on.
- **`coupler_hook`** is the same in two equal halves, each with a tab and a slot. They come apart by lifting one car. As both halves are alike, any car goes with any other, either way around.
- The body of a coach is long, and on curves the corners meet before anything else does. The bars come in three lengths, which set the gap between the cars. `tools/build.py` places two coupled cars on a curve, with the trucks on the center line of
  the track, and tests all pairs of a coach with a coach or a power car:

| Gap | Prototype | Curve | S-curve with nothing between its halves |
|---|---|---|---|
| 5 mm | 17", true to scale | 44" radius | 60" |
| 8 mm | 27" | 30" | 40" |
| 11 mm | 38" | 22" | 30" |

- Those are the tightest radii that were tested free of contact, with no play in the trucks and no superelevation. Allow a little more.
- Trucks swing 12 degrees each way, enough for a 20" radius.

**Four prints,** all on the X1C; the fourth, of `Fit_test.3mf` too, had only the chassis joint and the wheels. Clearances are between two faces:

| | First print, `Joint_test.3mf` | Second print, `Fit_test.3mf` | Third print, `Fit_test.3mf` | In the files: final |
|---|---|---|---|---|
| Chassis joint | 0.12 mm: too loose | 0.04 mm: needed a mallet, then very solid. 0 and 0.08 mm were on the plate too; nothing was reported about them | 0.06 mm: good, just slides together by hand | **0.05 mm: perfect** in the fourth print |
| Couplers, tab in slot | 0.2 mm, no catch: fell apart | 0.05, 0.08, and 0.12 mm, all with the same catch: even the loosest "still pretty tight." A child of eight has to be able to couple the cars | 0.16 mm with softer catches, see the table of the leaves | **0.16 mm, leaf 0.6 mm thick: perfect** in the third print |

- **The catch** is a leaf 5 mm long at the end of each slot, cut free on three sides, with a ridge that drops into a groove in the tab. A closer fit alone would not hold the couplers, because both halves are open above and below. It gives way both up and down, as it must when both halves are alike, and presses the tab's shoulders against the slot. It is not in the path of the pull.
- **Why the second print was too tight:** probably the catch more than the clearance. All three pairs had the same leaf, 0.8 mm thick, and the loosest had as much clearance as the chassis joint that was too loose. With the cars pushed together the leaf also had to go back 0.49 mm and had only 0.55 mm of room.
- **Now** the leaf is 0.6 mm thick, has 0.75 mm of room, and the slopes of ridge and groove are gentler, 29 degrees instead of 36. Worked out for both leaves together:

| Leaf | Stiffness | To pull apart | The same, with the cars pushed together | In print |
|---|---|---|---|---|
| 0.8 mm, second print | 12.9 N/mm | 8 N | 16 N | pretty tight, with less clearance too |
| 0.7 mm | 9.0 N/mm | 5 N | 10 N | a little snug, could be made to work |
| **0.6 mm** | 5.9 N/mm | **3 N** | 7 N | **perfect** |
| 0.5 mm | 3.6 N/mm | 2 N | 4 N | a tiny bit loose, great for smaller children, but may loosen with time |

- The forces are for 2500 N/mm2, friction of 0.3, and a deflection of 0.25 mm, or 0.49 and 0.57 mm with the cars pushed together. **Not measured,** but good for comparing. Half the weight of a car is about 0.8 N, so even the softest should hold when one end of a car is lifted by its neighbor.
- A longer leaf would be softer too, but its cut goes deeper into the coupler: at 6 mm instead of 5, the coupler would hold 97 N instead of 162.

**The versions so far.** The first was 2.8 mm tall, with round heads on the tabs, and looked flimsy. It was: the wall outside of each slot was only 0.8 mm thick.

| | First | Second | Now |
|---|---|---|---|
| Height | 2.8 mm | 6 mm | 6 mm |
| Wall outside of the slot | 0.8 mm | 1.9 mm | 1.9 mm |
| Pull that brings the plastic to 40 N/mm2 | 107 N | 245 N | 162 N |
| One car can ride higher by | less than 2.8 mm | 5 mm | 0.5 mm, then the catch holds |
| Play along and across, each way | 0.13 mm | 0.2 mm | 0.16 mm |
| One car can lean | 6 degrees | 9 degrees | 7 degrees |
| One car can pitch | 7.5 degrees | 10 degrees | 7 degrees |
| One half can turn sideways in the other | 2.5 degrees | 2 degrees | 1.5 degrees |

- **The pull** is from a finite element calculation in the plane of the coupler: squares of 0.1 mm, each with the real height of the plastic there, 2500 N/mm2, held at the screw, and pulled half at the tab and half at the slot. 40 N/mm2 is taken for PLA along its layers; small peaks at inside corners, 0.2 mm2 in all, are left out. Good for comparing, **not measured.** Earlier figures here, 46, 280, and 320 N, were for the wall of the slot alone and too simple: they missed that the cut for the catch costs a third of the strength. What is left is still the weight of 16 kg. The angles are the largest of a series of tries in OpenSCAD that stayed free of contact, one motion at a time.
- **They are printed solid,** 100% infill, which the forces above assume. In the G-code of every coupler there is as much plastic as in the model, times the 0.98 flow of the filament profile.
- **Height** comes from below the pad, so nothing on the cars changed: the couplers now reach down to 5.5 mm above the rail. The heads of the screws are sunk, which leaves the same 2.8 mm above them, and the same hold in the pad.
- **Flat where it matters:** the eye has a flat face 8.8 mm wide against the pad instead of 6.4. The shoulders of the T are square to the pull, so they do not spread the slot, and two of them side by side do not turn out of it. On curves the couplers turn on their screws, not in this joint.
- **Height alone made it stiffer, not freer:** with nearly straight sides it could pitch only 6.5 degrees, less than before. So toward the top and bottom, over 1.8 mm, the slots get wider on each side, 0.5 mm in the second version and 0.45 mm now, and the tabs 0.2 mm thinner, which also leads one half into the other.
- **The corners at the joint are beveled.** With square corners the joint hit the skirt of the other car on the 30" S-curve, with the 11 mm couplers. `check_coupled` found it.
- **The slots have no floor.** With two equal halves it is not possible: a floor under the other half's tab would stop that half from sinking, and, as both are alike, its floor would stop this one from being lifted out. They could not be put together at all.

## For other projects
What can be reused, and how sure it is. **Printed** means tried by hand on an X1C with the 0.4 mm nozzle and the project's settings (0.12 mm layers, Arachne, a PLA profile), judged by hand, not measured. Another printer or filament may differ: print a small ladder of fits first.

**The final answers,** all from test prints. Copy these together, because they depend on each other:

| Part | Fit | Parameters | Modules |
|---|---|---|---|
| Detachable couplers | 0.16 mm on each side of the tab; spring 0.6 mm thick | `shared.scad`: `coup_fit` .16, `leaf_t` .6, `leaf_gap` .75, `leaf_y` 2.6, `catch_g` [.2, .75], `catch_r` .25, `catch_s` 1.8, `catch_p` .05, `hook_rim` [.2, .45, 1.8] | `coupler_hook` and all that it calls |
| Two-piece chassis | 0.05 mm between the faces | `acela.scad`: `jt_c` .025 for each half, `jt_b` .12 in the lowest 0.4 mm | `cut_2d`, `cut_side`, `chassis_cut`, `splice` |
| Wheels | recess 3.1 mm deep. Three dots, to glue: 0.02 mm wider than the 3.6 mm axle. Two dots, to try without glue: 0.02 mm narrower. Every car's plate has a full set of both | `shared.scad`: `axle_fit` .02, `axle_press` -.02, `socket_d` 3.1, `hub_h` 3.5, `hub_d` 5.4, `lobe` .1 | `wheel`, `axle`, `wheels`, `wheels_tight` |

- Couplers, wheels, and axles are printed solid. The chassis is not.
- **The deeper recess needs room:** the hub stands 3.5 mm from the back of the wheel. Check that the outside frame of the other model's truck is at least 4.5 mm from there. Wheels and axles of the old and the new depth do not go together.

**Clearance between two upright faces that slide together,** in the finished model, not per part:

| Gap | Where | Result | |
|---|---|---|---|
| 0.04 mm | chassis joint: interlocking fingers, 8.4 mm deep | needs a mallet; then very solid | printed |
| **0.05 mm** | the same | **perfect** | printed |
| 0.06 mm | the same | good: just slides together by hand | printed |
| 0.12 mm | the same | too loose | printed |
| 0.12 mm | coupler: a small tab in a slot, with a stiff catch | pretty tight, probably from the catch | printed |
| **0.16 mm** | coupler, with a softer catch | **perfect** | printed |
| 0.2 mm | coupler, no catch | far too loose, falls apart | printed |

- **Parts seem to come out close to their drawn size,** judging by the fits, so a few hundredths of a millimeter matter. Between "mallet" and "too loose" there are only 0.08 mm, and the best fit is 0.01 mm from the mallet.
- **Near the bed it takes more:** the chassis halves stay 0.12 mm each from the cut in the lowest 0.4 mm, for the squashed first layers (`jt_b`). The couplers have a 0.3 mm bevel there.
- **Wheels glued on a 3.6 mm axle:** they need a closer fit than parts that only slide together. The recess grips along three lines and is 0.1 mm wider in radius between them. Differences in diameter, half of that on each side:

| Recess wider than the axle | Result | |
|---|---|---|
| 0.25 mm, round | a little play, on the M3 [12] | printed |
| 0.18 mm, three lines, 2.1 mm deep | far too loose | printed |
| 0.12 mm, the same | too loose to use | printed |
| **0.02 mm,** three lines, 3.1 mm deep | **chosen:** it also takes axles that vary a little | printed |
| -0.02 mm, the same | **second set for every car:** may hold without glue; not known for how long | printed |
| 0.06 and -0.06 mm, the same | on the same plate, not chosen | printed |

- **Axles vary,** above all at the end that had the brim: what is left of it can make that end a hair wider. So leave a little room, and trim the brim well.

- **The recess is as deep as the truck allows.** The frame starts 4.5 mm from the back of the wheel, and the axle can slide 0.75 mm sideways, so the hub may stand 3.5 mm high. That makes the recess 3.1 mm deep instead of 2.1, with 0.4 mm of plastic behind it, and a loose wheel tilts a third less.
- **Axle clips, sleeves, and the other fits** come from the M3, R46, and Amfleet projects, and were not printed here.

**Snap catches**
- **A close fit does not hold a joint that is open on both sides.** It needs something that gives way and springs back.
- **Force to pull apart,** for each spring: stiffness x deflection x tan(slope + angle of friction), with the slope measured from the direction of sliding. For a leaf, stiffness = E x width x thickness^3 / (4 x length^3). It goes with the cube of the thickness, so 0.1 mm is a big step. Here this simple formula gives 7 to 23% more than the finite elements, because the root of the leaf gives too.
- **Leave room behind the spring** for the worst case, with the clearance taken up on the wrong side, and some to spare. Ours had 0.06 mm to spare and was hard to work. `shared.scad` now stops with an error if the room is too small.
- **The cut that frees the spring weakens the part around it,** here by a third. Make the leaf thinner rather than longer.
- **3 N, by this calculation, is a good click** for cars that weigh 150 g and are to be coupled by a child of eight; 2 N was felt to be a little loose, 5 N a little snug.
- **Leaves of 0.5 and 0.6 mm are a single line of plastic** with these settings, 0.7 mm is two. How long they last is not known.

**Test prints**
- **Change one thing at a time.** Our second print had three clearances, but all with the same spring, and the spring was probably what was wrong. The third had three springs, and settled it.
- Put marks on the pieces, and write down what they stand for.
- An estimate of strength from one wall alone was twice too high. Look at the whole part, above all where something is cut out.

**Solid parts in Bambu Studio** (couplers, and wheels and axles to glue): for the object, `sparse_infill_density` 100% and `sparse_infill_pattern` `zig-zag` (rectilinear). The G-code still calls it "Sparse infill"; compare the filament used with the volume of the part, and count the arcs (G2, G3) too.

**Slicing from the command line:** start several copies of Bambu Studio a few seconds apart. Two that started together collided over a temporary folder, and one stopped with error -6, "can not be parsed." Use `--debug 2`, or warnings such as "floating regions" stay hidden.

**These couplers on the other models:** the pads are all 11.52 mm above the rail, but that is not enough:

| Model | Screw, from the end | Pad | Look out for |
|---|---|---|---|
| Acela | 7 mm, from the body | 10.4 mm wide, stands out below the floor | |
| Amfleet | 6.1 mm, from the shell | 10.4 mm wide, stands out below the floor | |
| LIRR M3 | 9 mm, from the buffer beam or the diaphragm | 10.4 mm wide, stands out below the floor | the opening under the buffer beam is 11.1 mm wide, the detachable coupler 13.2 mm |
| R46 | 9 mm, from the end of the car | 9.5 mm wide, sunk about 0.1 mm into the floor | the coupler would rub on the edges: widen the recess, or add a thin washer |

- The figures for the other models are read from their OpenSCAD files as of 2027-01-01.
- The length of a bar from screw to screw is 14 mm + `gap` here. For others it is the distance of both screws from their ends, plus the distance between those ends.
- They hang 6 mm below the pad, down to 5.5 mm above the rail. Check them against the trucks, the skirts, and the curves of the other model; that was done only for the Acela. They were not tried on any other model.

## Plates
Two projects, both written by `plates/make_plates.py`:

| File | Coach | For |
|---|---|---|
| `Acela_plates.3mf` | body and interior on one plate, chassis in one piece with trucks and wheels on another | the stronger chassis; silver bodies and gray chassis without painting |
| `Acela_one_plate_per_car.3mf` | everything for one car on one plate, chassis in two pieces | one print a night, one car a day |

The power car's plate is the same in both. All eleven plates were sliced with Bambu Studio 2.9.2 from the command line with `--debug 2`, which shows its slicing
warnings: there are none. For the power car the program also logs some 20 internal messages, "ZFiller: encounter idx from clip," without saying what they mean; its G-code shows nothing unusual. For `Joint_test.3mf` it logs one "Detected missing Voronoi vertex," which it works around by itself. The G-code was measured with `tools/check_gcode.py`. Not checked: opening the projects in the program's window, and a print of them.

- **Why `Acela_plates.3mf` has two plates for a coach:** two long parts can lie side by side at 45 degrees on a 256 mm bed only if they are short enough. The M3's and the Amfleet's bodies are; the Acela's coach is 301 mm long, and with its shell on
  the diagonal only 25 mm are left beside it for a second part of that length. The chassis is 33 mm wide.
- **So for one plate per car the chassis is cut in two** (`chassis_front`, `chassis_rear`) at a joint between two skirt panels, 476" from the restroom end.
- **The joint.** The boxes there are made one solid block, 11 mm high, and the halves interlock in it with hammerhead fingers that run from the top of the floor down to the plate, 8.4 mm: two on the front half, one and two cheeks on the rear half. They slide together from above. The
  shoulders are at 45 degrees. A first try with plain dovetails, 6 degrees, would have come 1 mm apart before they gripped, with the 0.06 mm that each half stayed off the cut then. Now each stays off by 0.025 mm, and they grip after about 0.07 mm. `splice`, 25 x 23 x 2.6 mm and flush, stops them from sliding apart.
- **How strong it is,** as the section modulus against sagging, worked out from the STLs. Higher is stronger:

| Where | mm3 |
|---|---|
| Either chassis, over the trucks, where there is only the floor | 20 |
| One-piece chassis, weakest spot between the underfloor boxes | 84 |
| **New joint, fingers only** | **129** |
| **New joint, fingers plus plate plus screws,** no glue | **146** |
| **New joint, fingers plus plate plus screws,** all of it glued too | **234** |
| One-piece chassis at the same place as the joint | 440 |

- **Screws alone add little,** because there is only one on each side of the cut: the plate can pull no harder than that screw presses on the wall of its hole, 2 x 1.6 mm, 5.4 mm from the middle of the fingers. The figure takes the plastic there to bear
  the same stress as in the fingers, and starts to count only when the play in the holes is used up.
- **Glue makes the plate part of the section.** The fingers with the plate would then reach 323, so the weakest place moves to the half beside them, where the recess for the plate and the screw hole leave 234. That is if the glue holds.
- So the joint should not be the first place to break, but it is weaker than what it replaces, and all clearance in it is play until it is glued. This is arithmetic, **not a test of a print.** The chassis in one piece remains the better one.
- The joint gets no help from the interior: in Business and End Business the two halves of the interior meet less than 1 mm from the cut. Nor from the shell, which holds the chassis only at the ends.
- The power car is short enough for everything on one plate, straight across.
- **The ceiling** has the shape worked out for the M3: a flat middle 21 to 25 mm wide, sides rising at 30 degrees, and one line of supports 6 mm wide along the middle, "tree (manual)."

The parts that are on no plate (`truck_metal`, `truck_power_metal`, `wheels`, `wheels_power`, `wheels_metal`, and the couplers in the other lengths) were sliced the same way, without warnings. The `assembled_...` files were not sliced.

Slicing found four faults that the mesh and fit checks had passed. All are fixed:
1. Bambu Studio refused to slice the coach truck, "negative extrusion": a sliver between two steps of the air spring. It is now one turned shape.
2. The skirts of the power car's chassis started 0.4 mm outside of the collar below them. The bevel along their top edge is larger now.
3. The belly behind the nose bridged 28 mm over a cavity nobody would see. It is solid now.
4. The cooling housing on the power car's roof reached 0.9 mm below the ceiling and started in midair, 24 mm across. It is cut off level with the ceiling.

What is left over 10 mm: two to four single lines on each body, 12 mm long, near the ends at 27.2 mm above the bed. Lines like these are on the other projects' plates too.

## Checks
`python3 tools/build.py` exports and checks everything; README.md lists what it checks.
- **Printed so far:** only `Joint_test.3mf` and three versions of `Fit_test.3mf`, see "Couplers" and "For other projects."
- **Not checked:** a real print of anything else, the grip of the axle clips, how well the wheels hold once glued, the force of the catch and how long its springs last, how the pantographs hold on their pegs, bought wheelsets, and running on track.
- Early versions of some shells and interiors had loose slivers or closed voids inside. The checks count the solids of every part, which found them.

## Open questions, most useful first
1. Photos from 2000 to 2003 of the undrawn sides of First, Cafe, and End.
2. A clear side view of the power car's truck.
3. The underside of any car.
4. The inside of the cab.
5. The FRA reports on the brake discs [8, 9], which should have drawings of the coach truck.
6. Paint numbers.

## Sources
Everything that was used, looked at, or tried. "Not opened" means that the link was dead, refused, or returned an error page; it is listed all the same, with the name of the file. Links were tried on 2026-12-31.

**Read and used**
1. "Acela Express High-Speed Trainsets," Bombardier Transportation and Alstom, data sheet 0029/ict/11-01/en, November 2001, `Acela_0029_Nov01_en.pdf`, http://www.traintesting.com/Acela_0029_Nov01_en.pdf. **The main source:** dimensions, side views, floor
   plans, tilting diagram, truck photo. Copyrighted, so not copied here
2. "Acela Express (trainset)," Wikipedia, https://en.wikipedia.org/wiki/Acela_Express_(trainset). Numbers, dates
3. "Acela," Wikipedia, https://en.wikipedia.org/wiki/Acela. History
4. "Acela Express Trainset Information," On Track On Line, updated November 1, 2026, http://www.on-track-on-line.com/amtkrinf-acelaexp.shtml. Cars of each trainset and the dates they were accepted

**Looked at for background**

5. R. Clifford Black, "The Acela Express," *Japan Railway & Transport Review* 40, 2005, `f18_bla.pdf`, http://www.jrtr.net/jrtr40/pdf/f18_bla.pdf, through web.archive.org. Two power cars, six passenger cars, 304 seats
6. "Acela," TGVpages, `acela.html`, http://www.trainweb.org/tgvpages/acela.html. Only an advertisement came back; it links to https://www.trainweb.us/tgvpages/acela.html, which was not tried
7. Craig Mashburn, "Amtrak Car Diagrams," https://www.craigmashburn.com/amtrakcardiagrams.html. Has no Acela

**Not opened**

8. "Investigation of Cracks in Acela Coach Car Brake Discs: Test and Analysis, Volume I," Federal Railroad Administration, `ord0607i.pdf` at railroads.dot.gov and `dot_61074_DS1.pdf` at rosap.ntl.bts.gov (error pages instead of the files)
9. The same, Volume II, `dot_61073_DS1.pdf` at rosap.ntl.bts.gov (error page instead of the file)
10. "Acela (trainset)," Wikipedia (error page)

**Related projects**

11. Amtrak Amfleet in HO, https://github.com/jsoltren/amfleet. Layout of this repository, tools, plates, pictures, and the decals' drawing functions; the Amfleet in the family photo
12. LIRR and Metro-North M3 in HO, https://github.com/jsoltren/lirr_mnr_m3. Printing method, ceiling, wheels, axle clips, screws, `check_gcode.py`
13. NYC Subway R46 in HO, https://github.com/jsoltren/nyc_subway_r46. Wheelsets that screw together
14. "Acela Express Interior Layout," floor plan of all eight cars in color, a picture of 900 x 412 pixels. Where it was published is not known, so it is not copied here

**Software:** OpenSCAD 2021.01, Blender 5.3.1, PrusaSlicer, Bambu Studio 2.9.2, Python with NumPy, SciPy, Pillow, and pycairo.

### Photos on Wikimedia Commons
https://commons.wikimedia.org/wiki/Category:First-generation_Acela_Express and the categories below it. Used to measure or to look; not copied here.

| | File | By | License |
|---|---|---|---|
| P1 | `ACELA 2014 (10567691876).jpg`, power car 2014, August 2001 | Gary Todd | CC0 |
| P2 | `Amtrak's new Acela Express trainset, parked at the Union Station yards before its rollout in 2000. Washington, D.C LCCN2011633614.tif`, power car 2005 | Carol M. Highsmith | public domain |
| P3 | `Amtrak employees show off their new uniforms in front of the brand new Acela Train that was put in service in the year 2000. Washington, D.C LCCN2011631300.tif`, power car 2002, square from the side | Carol M. Highsmith | public domain |
| P4 | `Acela train in Boston (195624921).jpg`, power car 2016, and `Boston south station (195624769).jpg`, April 2002 | LHOON | CC BY-SA 2.0 |
| P5 | `20020215 11 Amtrak Acela, Wilmington, DE (8092166133).jpg`, cafe car 3316, February 2002 | David Wilson | CC BY 2.0 |
| P6 | `Acela overhead view.jpg`, April 2008, roof | Derek Yu | CC BY-SA 2.0 |
| P7 | `Acelasideview.jpg`, March 2008 | Derek Yu | CC BY-SA 2.0 |
| P8 | `Construction of Amtrak's new Acela Express trainset, Barre, Vermont LCCN2011634783.tif`, also `...4782.tif` and `...4787.tif` | Carol M. Highsmith | public domain |
| P9 | `Acela Express car joint.jpg`, July 2008 | Daniel Case | CC BY-SA 3.0 |
| P10 | `Amtrak's new Acela Express trainset is assembled at the Bombardier plant in Barre, Vermont LCCN2011633274.tif` and `...3374.tif`; `Assembly of the first Amtrak Acela Express high-speed trainsets. Barre, Vermont LCCN2011633601.tif` | Carol M. Highsmith | public domain |
| P11 | `Amtrak's new Acela Express trainset during testing in Philadelphia, Pennsylvania LCCN2011633322.tif` | Carol M. Highsmith | public domain |
| P12 | `Amtrak's new Acela Express trainset, left, at its test site prior to its introduction. Pueblo, Colorado LCCN2011633323.tif`; `Amtrak's new Acela Express is in the shop at a maintenance facility outide Union Station, Washington, D.C LCCN2011633618.tif`; `Aerial view of the Acela Amtrak train doing a test run in New England LCCN2011632961.tif` | Carol M. Highsmith | public domain |
| P13 | `Acela at Metropark 2001.jpg` and `Acela at Penn Station 2001.jpg`, August 2001 | Michael Barera | CC BY-SA 4.0 |
| P14 | `20030702 13 Amtrak Cornwells Heights, PA (5994621611).jpg`, July 2003 | David Wilson | CC BY 2.0 |
| P15 | `Amtrak Acela (side).jpg`, October 2003 | Vicky van Dal | CC BY-SA 4.0 |
| P16 | `Acela Boston.jpg`, December 2005 | Damianmcmillan | CC BY-SA 2.5 |
| P17 | `Acela Express power car 2037.jpg`, July 2011 | Ben Schumin | CC BY-SA 3.0 |
| P18 | `Union Station DC td 01.jpg` to `... 05.jpg`, April 2018 | Tdorante10 | CC BY-SA 4.0 |
| P19 | `Elizabeth Station (14332833666).jpg`, `(14354403652)`, `(14354415282)`, `(14355084864)`, `(14469125434)` | Mike Kam | CC BY-SA 2.0 |
| P20 | `Acela Express business class coach.jpg`, May 2011; `Acela Express business class viewed from ceiling.jpg`, May 2009 | Ben Schumin | CC BY-SA 3.0 |
| P21 | `Acela Express business class coach -02- (50985510003).png`, May 2011 | Ben Schumin | CC BY-SA 2.0 |
| P22 | `Acela Express table seating.jpg`, May 2009 | Ben Schumin | CC BY-SA 3.0 |
| P23 | `Acela First Class.jpg`, August 2007 | Len Edgerly | CC BY-SA 2.0 |
| P24 | `Acela Express cafe car interior.jpg`, July 2008 | Daniel Case | CC BY-SA 3.0 |
| P25 | `Acela Express cafe car with attendant at counter.jpg` (CC BY-SA 3.0) and `Acela Express snack car (50565772158).png` (CC BY-SA 2.0), May 2009 | Ben Schumin | see file |
| P26 | `Amtrak Acela Cafe Car at Dusk (53233022024).jpg`, January 2023 | Ethan Long | CC BY-SA 2.0 |
| P27 | `Acela Kitchen Gallery .jpg` | Bonnachoven | CC0 |
| P28 | `2009 01 20 - 0538 - Washington DC - New York Ave-Florida Ave-Gallaudet U Station (3217550716).jpg`, January 2009 | thisisbossi | CC BY-SA 2.0 |
| P29 | `TS-14 Stayin' Strong!.jpg`, power car 2015, August 2026 | 9151 Creations | CC BY 4.0 |
| P30 | `Acela 2024 at New London.JPG`, July 2012 | Pi.1415926535 | CC BY-SA 3.0 |
| P31 | `Acela Express@Union Station 2019.jpg`, power car 2000, August 2019 | Stang | CC BY 4.0 |
| P32 | `Acela Express at Union Station.jpg`, March 2018 | Edward Orde | CC BY-SA 4.0 |
| P33 | `Amtrak Acela 2027 at South Station, September 2011.jpg` | Tony Hisgett | CC BY 2.0 |
| P34 | `Amtrak Acela Express train 2165 at New Haven June 2026 1.jpg` | 4300streetcar | CC BY 4.0 |
| P35 | `Dead bird on Acela Express light May 2026.jpg` | 4300streetcar | CC BY 4.0 |

Looked at only: `29.05.25 Boston South 2011 (54570706624).jpg` (Phil Richards, CC BY-SA 2.0); `High Speed Train in Washington DC (5125987824).jpg` and `Snake? (4322467134).jpg` (Loco Steve, CC BY 2.0); `Amtrak Acela at Odenton.jpg` and `Acela at Odenton.jpg`
(Ryan Stavely, CC BY-SA 2.0); `Acela pair Boston South snow.jpg` (SignalPAD, CC BY-SA 2.0); `Acela on Susquehanna Bridge.jpg` (JGHowes, attribution); `Homes in Madison-Eastend 06.jpg` (Bohemian Baltimore, CC BY-SA 4.0);
`First Generation Acela Power Car 2004 at Rocky Neck State Park August 2021.jpg` (Nathan Dimartino, CC BY-SA 4.0); `Southampton Street with full yard.jpg` (Todd Van Hoosear, CC BY-SA 2.0);
`Southbound Acela Express at Boston Back Bay April 2024 (2).jpg` and `(3)`, `Amtrak Acela Express at Providence Station August 2022 (1).jpg` and `(2)` (The Boston Railfan, CC BY-SA 4.0); and by 4300streetcar, CC BY 4.0:
`Amtrak Southampton Street yard July 2025.jpg`, `Amtrak Southampton Street Yard, Red Line, and Old Colony tracks December 2025.jpg`, `Acela on Hell Gate Bridge approach August 2025.jpg`, `Acela Express train 2163 at Route 128 May 2026.jpg`,
`Acela Express train 2171 on the Canton Viaduct August 2026.jpg`, `Acela Express train at Canton Junction August 2026 1.jpg`,
`Amtrak Acela Express train 2252 at Back Bay November 2026 2.jpg`.
