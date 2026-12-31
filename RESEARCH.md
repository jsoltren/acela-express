# Acela Express research notes

Findings behind `acela.scad`, `power.scad`, and `shared.scad`, 2026-12-31. Heights are above top of rail; lengths on the coaches are from the restroom end, on the power car from the tip of the nose.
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
| Nose and cab | side view and plan, traced and smoothed into 70 cross-sections; checked by eye against P1, P2, P3 | D, P |
| Seam of the nose cone, 66" from the tip | a joint of the real car | D, P |
| Windshield, side windows, lights, hatches | side view and P1, P3 | D, P |
| Roof of the power car | side view and P6; the width of the open part by eye | D, P |
| Ribbed panel | position D; 0.95 mm apart on the model, far coarser than the real one | S |
| Windows and doors of each coach, each side | side views in the data sheet; far sides from the floor plans, as the drawings show one side of each | D |
| Interiors of the coaches | floor plans; furniture after P20 to P27 | D, P |
| Cab and machinery room | **no drawing found.** Cab after what photos show through the windshield, cabinets made up | G |
| Coach truck | photo in the data sheet | P |
| Power car truck | photos from the side, partly in shadow | P, G |
| Underfloor boxes | dark shapes below the skirts in the drawings. Their use is not known, see `docs/chassis_labels.pdf` | G |
| Ends of the coaches | P8, a coach being built, and P9 | P |
| Pantographs | side view of the lowered one, P6; heavier than scale. Which one is raised in the pictures is a free choice | D, S |

The nose of the real car opens over a coupler. Here only its joint is engraved.

## Livery
As delivered: bare stainless steel, dark gray skirts, a red stripe along the bottom edge of the body, and large leaves in teal, dark blue, green, and yellow across the ends of the coaches. No other scheme is included.

- **Leaves:** traced from the side views in the data sheet, which show one side each of First, Cafe, and End, and both sides of Business class. P5, cafe car 3316 in February 2002, agrees with the Cafe drawing, except that the green leaf lies
  partly over the teal one there; the decal follows the photo.
- **Assumed:** the undrawn sides of First, Cafe, and End are mirror images of the drawn ones.
- **Power car:** logo, "acela," number, "F," "Amtrak," and the blue around the cab measured in P1 and P3.
- **Lettering:** Lato and Nimbus Sans are the nearest free fonts, not the originals.
- Colors were matched by eye. No paint numbers were found.

## Couplers
New in this project. All of them use the pads that the M3 and Amfleet models have for Kadee-type boxes, 11.52 mm above the rail, with an M2 x 6 screw 7 mm from the end of the body.

- **`coupler_bar`** is one piece with two eyes. Like the draw bars of the real train, it stays on.
- **`coupler_hook`** is the same bar in two equal halves, each with a tab and a slot. They come apart by lifting one car. As both halves are alike, any car goes with any other, either way around.
- The body of a coach is long, and on curves the corners meet before anything else does. The bars come in three lengths, which set the gap between the cars. `tools/build.py` places two coupled cars on a curve, with the trucks on the center line of
  the track, and tests all pairs of a coach with a coach or a power car:

| Gap | Prototype | Curve | S-curve with nothing between its halves |
|---|---|---|---|
| 5 mm | 17", true to scale | 44" radius | 60" |
| 8 mm | 27" | 30" | 40" |
| 11 mm | 38" | 22" | 30" |

- Those are the tightest radii that were tested free of contact, with no play in the trucks and no superelevation. Allow a little more.
- Trucks swing 12 degrees each way, enough for a 20" radius.
- Between tab and slot there is 0.13 mm all around (`coup_fit`). This is from experience with the axle clips and sleeves of the other projects, **not from a print of this part.**

## Plates
`plates/Acela_plates.3mf`, written by `plates/make_plates.py`. All six plates were sliced with Bambu Studio 2.9.2 from the command line with `--debug 2`, which shows its slicing warnings: there are none. The G-code was measured with `tools/check_gcode.py`.
Not checked: opening the project in the program's window, and a print of it.

- The coach body is 301 mm long, longer than the M3's and the Amfleet's. Shell and chassis do not fit side by side, so the body with its interior has one plate and the chassis with trucks and wheels
  another. They have different colors anyway: silver, and gray.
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
- **Not checked:** a real print of anything, the grip of the axle clips, the fit of the couplers, how the pantographs hold on their pegs, bought wheelsets, and running on track.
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

Looked at only: `29.05.25 Boston South 2011 (54570706624).jpg` (Phil Richards, CC BY-SA 2.0); `High Speed Train in Washington DC (5125987824).jpg` and `Snake? (4322467134).jpg` (Loco Steve, CC BY 2.0); `Amtrak Acela at Odenton.jpg` and `Acela at Odenton.jpg`
(Ryan Stavely, CC BY-SA 2.0); `Acela pair Boston South snow.jpg` (SignalPAD, CC BY-SA 2.0); `Acela on Susquehanna Bridge.jpg` (JGHowes, attribution); `Homes in Madison-Eastend 06.jpg` (Bohemian Baltimore, CC BY-SA 4.0);
`First Generation Acela Power Car 2004 at Rocky Neck State Park August 2021.jpg` (Nathan Dimartino, CC BY-SA 4.0); `Southampton Street with full yard.jpg` (Todd Van Hoosear, CC BY-SA 2.0);
`Southbound Acela Express at Boston Back Bay April 2024 (2).jpg` and `(3)`, `Amtrak Acela Express at Providence Station August 2022 (1).jpg` and `(2)` (The Boston Railfan, CC BY-SA 4.0); and by 4300streetcar, CC BY 4.0:
`Amtrak Southampton Street yard July 2025.jpg`, `Amtrak Southampton Street Yard, Red Line, and Old Colony tracks December 2025.jpg`, `Acela on Hell Gate Bridge approach August 2025.jpg`, `Acela Express train 2163 at Route 128 May 2026.jpg`,
`Dead bird on Acela Express light May 2026.jpg`, `Amtrak Acela Express train 2165 at New Haven June 2026 1.jpg`, `Acela Express train 2171 on the Canton Viaduct August 2026.jpg`, `Acela Express train at Canton Junction August 2026 1.jpg`,
`Amtrak Acela Express train 2252 at Back Bay November 2026 2.jpg`.
