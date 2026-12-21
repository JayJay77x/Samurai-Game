# Gridiron stadium - Blender source

Run locally in Blender 5.2; no Roblox Studio, plugins, or downloaded assets
are needed to build the scene. Use a local .blend (preferably a new copy).
The scripts create the separate **GridironStadium** scene, without rebuilding
objects or collections in existing scenes.

## Visible construction on Windows

1. Keep the extracted Python files together. Open each numbered stage from
   disk in the Scripting workspace's Text Editor. If upgrading an old .blend,
   close the old helper text block and reopen the stage texts from this source.
   Do not run the helper modules on their own.
2. Open and **Run Script** for each numbered stage separately. Stage 01
   switches the current window to the stadium scene. Watch the 3D Viewport
   between stages (press **Home** in the viewport to frame the geometry
   after stage 02 if needed). For a viewport capture, use Solid shading
   with Material colors, then switch to Material Preview or Rendered.

   | Stage | Visible result |
   |---|---|
   | 01 | Separate scene and overview viewport |
   | 02 | Sideline wall, ribbon housing, lower seating tiers, stairs, rails and wings |
   | 03 | Concourse, upper seating, skybox, canopy and trusses |
   | 08 | Roof footings and six tapered steel lattice masts |
   | 09 | Triangulated head cantilevers and three fixture mounting rails per mast |
   | 04 | Individual floodlight lenses and spotlights on those frames, plus rim lights |
   | 05 | Mow stripes and two mirrored instances of the padded goalpost master |
   | 10 | Blade-tip chalk on the lines, sideline borders, hashes and numbers |
   | 06 | Overview camera and cool fill; use the viewport's View > Cameras > Active Camera |

3. Save the .blend. For this review, take live Blender screenshots. For an
   optional set of local stills, run `preview_render.py` after stage 06:
   it writes five fixed views (overview, lights, turf, goalpost and pad)
   as PNGs next to the saved .blend. It does not build or export geometry.
   Follow the table, not numeric order: 08–10 are
   construction stages; 07 is export only. To inspect the pole work, orbit
   the roof after 08 and again after 09, before adding the lenses in 04.
   On an older local stadium, rerun the updated 04 to remove its old
   placeholder pylons, and rerun 05 before 10 to replace the old solid
   paint without stacking both versions. Orbit close to a foreground yard
   line or a number and use Material Preview to see the green blade roots
   and chalked tips. Each stage can be rerun after its prerequisites; it
   rebuilds only objects it owns in its numbered collection. Save manual
   geometry in a separate collection, not on generated objects. No midfield
   or end-zone logo artwork is included.

From PowerShell, to launch Blender with all construction stages instead:

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.2\blender.exe'
$scripts = (Resolve-Path '.\f11\blender_stadium').Path
$stages = '01_scene_setup.py', '02_lower_bowl.py', '03_upper_deck_roof.py',
  '08_light_tower_masts.py', '09_light_tower_headframes.py', '04_floodlights.py',
  '05_field_and_goalpost.py', '10_turf_blade_paint.py', '06_preview.py'
$argsForBlender = foreach ($stage in $stages) { '--python'; Join-Path $scripts $stage }
& $blender --python-exit-code 1 @argsForBlender
```

## Goalpost inspection window (no export)

In a local Blender 5.2 instance, open these files from the extracted source
folder in the original window's Text Editor. Run each and inspect the
second window between steps. No stadium steps are required.

1. `GP_01_base_and_pad.py` opens the separate **GridironGoalpost** window
   and adds the mast foot, rolled pad shoulder, piping, and stitch details.
2. `GP_02_neck_and_crossbar.py` adds the curved neck, crossbar, and sockets.
3. `GP_03_uprights_and_ribbons.py` adds capped uprights and curved wind ribbons.
4. `GP_04_screenshot_framing.py` adds neutral flooring, soft area lights and
   four cameras. The second window starts on **GP_ThreeQuarter**. To switch,
   select `GP_Front`, `GP_PadCloseup`, or `GP_GooseneckSide` in the Outliner
   and use **View > Cameras > Set Active Object as Camera** in the viewport.
   Use Rendered viewport shading to see the light rig, Material Preview
   to inspect materials, and the OS screenshot tool to capture the viewport.

The original window stays on its scene. Rerunning a step reuses the
inspection window and replaces only that step's generated objects.
The stadium and inspection stages both use `goalpost_master.py`.
None of the inspection scripts render, save, or export.

## Export separately

Run `07_export_fbx.py` only after constructing the stadium. It writes
`GridironStadium.fbx` into `GridironExports` beside the saved .blend. To
override, add a string custom property `ExportDirectory` to the
**GridironStadium** scene (e.g. `D:\Projects\Gridiron Assets`) or set
`GRIDIRON_EXPORT_DIR` before launching Blender. For an unsaved file, use
an absolute path. Re-export replaces the same FBX. The source scene and
the previously active scene are left in place.

Meshes are packed by stage and material with world transforms baked,
triangulated and limited to 19,000 triangles per mesh. The FBX excludes
cameras, lamp objects and artwork; it includes mesh lamp lenses and
material slots, not Blender procedural textures. Set up materials and
live lighting as needed in Studio. One source Blender unit represents one stud:
the model is stage-local with `Blender (x, y, z) = Roblox offset (x, -z, y)`.
The exporter cancels Blender's 100x FBX centimeter conversion so the raw
exported geometry is already in studs. Import as one group with Studio's
default **Studs** scene units and scale 1, verify 160 studs across the turf
and 360 studs between end lines. This regulation Blender version is centered
on its midfield origin; it is not a drop-in overlay for the shorter Home
showcase at `Workspace.GridironShowcaseStage`. Do not replace the live
TurfField or any Art Bot logo objects during review. See [DIMENSIONS.md](DIMENSIONS.md)
for the scale convention and reference audit.

## Check

`python3 -m py_compile f11/blender_stadium/*.py`

This checks Python syntax only. Review geometry, procedural shading, light
coverage and goalpost framing in the live Blender viewport; do not run the
legacy integration/export checker for this review.
