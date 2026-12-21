# Gridiron dimension and reference audit

**Scale:** 1 Blender unit = 1 game stud = 1 modeled foot (3 studs/yard;
3.28084 studs/metre). This is the convention for this asset, not a claim
about Roblox physics. X is cross-field, Y is downfield, Z is up; midfield is
(0, 0, 0) and the turf surface is Z = 0. Dimensions below use modeled feet
unless otherwise noted. The existing Studio Home showcase is unchanged.

The first column gives the old source and the current source. The second
distinguishes NFL rules from reference-based design dimensions. The images
are visual checks, not scale drawings. Rule dimensions come from the
[NFL Rulebook](https://operations.nfl.com/the-rules/nfl-rulebook/), Rule 1
and the field diagram.

| Current source (previous → revised) | Real-world specification or design target | Reference image checked |
|---|---|---|
| Turf, 182 long × 280 wide → **360 × 160**. Midfield shifted from the old showcase layout to Y = 0. | NFL 120 × 53⅓ yd, including end zones. | Field/stadium |
| End zones were not two bounded regulation areas → goal lines at Y ±150 and end lines at Y ±180, leaving **30 ft** each for unbranded end zones. | NFL 100 yd between goal lines and 10 yd in each end zone. | Field/stadium; GD field diagram |
| Sub-base 300 × 220 × 2 → 200 × 400 × 2; turf remains 1 thick. Old single 14-ft apron → 20-ft surround at turf level on all sides. | Build-up is an asset cross-section, not a construction spec. Continuous runoff around the field, clear of stands and foundations. | Turf; field/stadium |
| 28 × 6.5-ft mow bands → 24 × 15-ft bands; flat grain → noise wear and Voronoi relief. | Visual five-yard mowing cadence, not a regulation; preserve uninterrupted playing surface. | Turf; field/stadium |
| Select unevenly spaced 0.30–0.55-ft yard lines and partial side borders → five-yard lines, full sidelines and end lines at **4 in**, goal lines at **8 in**. | NFL standard field lines 4 in; goal lines 8 in. | Turf; field/stadium |
| Six apparent hash columns → two inbounds rows at X ±9.25 and sideline extensions; marks 2 ft × 4 in on intervening yards. | NFL rulebook: inbounds marks are **70 ft 9 in from each sideline**, hence **18 ft 6 in apart**, not 70 ft 9 in apart. | Field/stadium |
| Sparse 30/40 glyphs at about 4.76 ft high → 10–50 on both sides, **6 ft** high × 3 ft per character; top edge **36 ft** from sideline per brief. | NFL specifies 2 yd in height and measures the 12-yd inset to the **bottom** of the numeral. This model keeps the requested top-edge convention. | Field/stadium; turf |
| Chalk strip mesh and blade fringe retained: base coat Z = 0.004; blades 0.022–0.074 tall. | Thin textured coating on blades; fringe deliberately irregular rather than changing the nominal line width. | Turf |
| Two off-axis goalposts at Y +64/−16 → centered at X = 0, Y ±180. Crossbar center 10.2 → 9.75; top **10 ft**. | NFL goal opening at the end line; measure to top of crossbar. | Goalpost; field/stadium |
| Uprights 18.6 ft center-to-center → **18 ft 6 in clear**, 18 ft 10 in center-to-center; overall tip height 29.7 → **45 ft**. | NFL 18 ft 6 in clear and **35 ft above the crossbar**. | Goalpost; field/stadium |
| Setback 3.2 → **6 ft** behind end line. Main pipe 8.64 → **6 in** OD; bar 6.72 → **6 in** OD; uprights 5.28 → **4 in** OD. | Gooseneck setback ~6 ft and primary visual pipe ~4–6 in are design targets; NFL uprights are 3–4 in diameter. | Goalpost |
| Pad 6.8 → **6 ft**, about 24 in OD; retained rolled collar, fabric seams and piping. Retained 18-in tapered ribbon cloth and resized caps/weld sleeves for pipe. | Approx. 6-ft wrapped pad; rounded shoulder, visible seam and wind ribbon are observational details. | Goalpost |
| Lower bowl 16 rows; side stands 13 rows. Lower pitch 2.0–2.1 tread and 0.8/1.35 rise → **33 in tread, 18 in rise**. Side tiers along both long sidelines; end wall shifted from Y 76 to 202. | About 33-in tread; about 16–22-in rise. Row counts and stand arrangement are design choices. | Field/stadium |
| Upper bowl 10 rows, 2.4 tread and 1.15 rise → **33 in tread, 22 in rise**; first riser center Z 24.8 → 45. | Steeper upper tier within the design range; deck height is not a league rule. | Field/stadium |
| Continuous 29.5–30.1-ft strips → individual backs, pans and pedestals; 21-in centers; pan height 16.8 in; 18.24-in-wide pan/back. Lower aisle blocks → 16.5-in treads and half-rise (9 in) steps. | Stadium chair module is about 19–22 in wide; separate aisles and guarding. Not a building-code approval. | Field/stadium |
| 7.6-ft perimeter wall, 3.8-ft coping, two 12-ft tunnel facades and ribbon trim/panels retained, outside end runoff; front/aisle handrails over the revised slope. | Visual perimeter wall, ribbon housing, circulation and fall-protection cues; facades are not walkable tunnels. | Field/stadium |
| Concourse floor Z 20.3 → 32 center, 7 → 18 deep; wall 5.5 → 12 high. Upper fascia Z 23 → 44; columns now reach grade and the upper support deck. | Concourse depth and deck separation are schematic; target approx. 11 ft clear beneath upper structure at the front. | Field/stadium |
| Skybox wall Z 38.5 → 68, 7.5 → 9 high; windows 19.5 × 3.4 → 19.5 × 5; repeated metal mullions. | One occupied suite level and a view band; schematic, not a fit-out. | Field/stadium |
| Roof 288 × 26 × 2.2 at Z 42.2 → 288 × 30 × 2.2 at Z 77; retained 6° pitch and 22-ft truss spacing, with deck-to-roof posts. | Shallow cantilever/truss profile with clear space over upper seats. Not a full roof ring or a structural design. | Field/stadium |
| Six roof masts: top Z 52.7 → **125 ft above field** (about 45 ft above roof); tapered lattice footprint grows from 6 × 3.7 to 8.6 × 6.8 at shoe level. | Stadium floodlight head typically about 100–150 ft above field; this reference inspired the open bracing, not a freestanding mast requirement. | Floodlights |
| Lattice rings 5 → 6; 1.45 × 1.35 plinths and 1.04 × 0.94 shoes retained; four legs, X-braces and ties on each tower. | Shoes and tapered bays are visual structural details, not engineered load ratings. | Floodlights |
| 5 × 3 tower lamps in ~12.85 × 4.94 bank at Z 47 → ~16.1 × 7.25 bank at Z 120. Matching triangulated cantilevers and three mounting rails. | Individual fixtures spaced across a realistic rectangular bank; aim clears the field-facing canopy edge. | Floodlights |
| Six 3 × 2 rim banks retained, hung near canopy edge at Z 39.72 → 73.6; rack about 9.45 × 4.54. | Supplemental roof lighting; physical coverage and brightness need live review, not a photometric certification. | Floodlights; field/stadium |
| Goalpost neutral sweep and lighting/cameras, plus stadium sky fill and cameras, are visualization aids only. | Not part of the modeled physical stadium export. | Goalpost; field/stadium |

**Reference key:**
- **Turf:** `Gemini_Generated_Image_i6day8i6da.jpeg`
- **Field/stadium:** `d2c2c674-a63c-457d-94ea-7d1d24710e75.webp`
- **Floodlights:** `Gemini_Generated_Image_uul87zuul87zuul8.jpeg`
- **Goalpost:** `6716af31-5694-4e6c-bf2a-ab860b1badc7.webp`
- **GD field diagram:** `field_topdown.png` from the unchanged GD package
