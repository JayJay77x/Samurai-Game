# Gridiron stadium - Blender source

Run locally in Blender 5.2; no Roblox Studio, plugins, or downloaded assets
are needed to build the scene. Use a local .blend (preferably a new copy).
The scripts create the separate **GridironStadium** scene, without rebuilding
objects or collections in existing scenes.

## Visible construction on Windows

1. In the Scripting workspace's Text Editor, open `stadium_common.py` once
   and leave the text block loaded. Do not run it on its own.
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
   | 04 | Floodlight tower arrays, warm rim lights and spotlights |
   | 05 | Mow stripes, painted lines/hashes/numbers, and yellow goalpost with ochre sleeve |
   | 06 | Overview camera and cool fill; use the viewport's View > Cameras > Active Camera |

3. Save the .blend. To save a visible still, use **Render > Render Image**
   after stage 06. Each stage can be rerun independently after setup; it
   rebuilds only objects it owns in its numbered collection. Save manual
   geometry in a separate collection, not on generated objects. No midfield
   or end-zone logo artwork is included.

From PowerShell, to launch Blender with all construction stages instead:

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.2\blender.exe'
$scripts = (Resolve-Path '.\f11\blender_stadium').Path
& $blender --python-exit-code 1 --python (Join-Path $scripts '01_scene_setup.py') --python (Join-Path $scripts '02_lower_bowl.py') --python (Join-Path $scripts '03_upper_deck_roof.py') --python (Join-Path $scripts '04_floodlights.py') --python (Join-Path $scripts '05_field_and_goalpost.py') --python (Join-Path $scripts '06_preview.py')
```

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
default **Studs** scene units and scale 1, check that the turf is 280 studs wide, and
align its local origin to `Workspace.GridironShowcaseStage` at
`(0, 220, 4000)` (or the place's configured stage origin). Do not
replace the live TurfField or any Art Bot logo objects during review.

## Check

`blender --background --factory-startup --python-exit-code 1 --python f11/blender_stadium/check_stadium.py`

This checks UTF-8 Python source compilation and LF sizes, rebuilds each
stage twice, checks scene and object ownership, exports twice to a
temporary directory, and reimports the FBX to check scale and triangles.
