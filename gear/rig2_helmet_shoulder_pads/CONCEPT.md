# Gridiron Pro / Rig 2 fit package

See [the technical concept sheet](concept_sheet.png). The crimson/chrome helmet reference informs the scalloped shell, recessed crown seam, vents, open 2+3 chrome cage and white four-point chin cup. The glossy black/white pad reference informs the ribbed arches, white piping, layered epaulets and exposed hardware. These are original Gridiron parts with no third-party logos. Crimson/chrome is the default; `gridiron_green_gold` and `stealth_black_gold` swap shell and hardware finishes. Materials are procedural.

## Fit

The 5.3-stud R15 `football player rig 2` anchors below were measured in Studio on both StarterCharacter and ShowcaseRig. Roblox axes: **X** width, **Y** up, **Z** depth. Centers are relative to UpperTorso center, in studs.

| Part | Size XYZ | Relative center XYZ |
| --- | --- | --- |
| Head | (1.180, 1.180, 1.180) | (0.000, 1.434, 0.039) |
| UpperTorso | (1.572, 1.904, 0.961) | (0.000, 0.000, 0.000) |
| LeftUpperArm | (0.493, 1.176, 0.678) | (−1.033, 0.194, 0.055) |
| RightUpperArm (mirrored) | (0.493, 1.176, 0.678) | (+1.033, 0.194, 0.055) |

The script first looks for a rig named `football player rig 2`, then for unambiguous named body meshes (`Head`, `UpperTorso` or `Torso`, and optional `LeftUpperArm`/`RightUpperArm`). For a named armature with a combined mesh, it can use vertices weighted to the corresponding named groups. It transforms bounds to world space and fits in the local body frame. Use a neutral pose with the rig facing local −Y in Blender. If the head and torso cannot be measured, the script uses the measured defaults. The defaults map Roblox `(X,Y,Z)` to Blender `(X,Z,Y)`, with one stud set to 0.28 Blender units (~1.484 m at the confirmed 5.3-stud scale). To use a 1.80 m fallback, set `unit_scale` to `1.80 / 5.3`; use `scale_mode="studs"` for 1 Blender unit per stud. Edit `torso_origin` and the measured part tuples in `RIG2_FIT` to place or tune the fallback, and use `auto_fit=False` to force it.

The helmet root is at head center; line it up to the resulting `Head.HatAttachment` placement when authoring the Roblox accessory rather than treating the root as the attachment itself. The shoulder assembly root is at `UpperTorso` center. Upper arm bounds guide epaulet placement; verify clearance through arm swing and assign joints/attachments in the game rig. The source makes geometry, not Roblox accessories or animation weights.

## Run in Jayden’s open Blender 5.2 window

### V5 helmet review (current master)

V5 revises the V4 helmet with a raised flex panel, recessed side vents, tapered through-ports, a closer double-brow cage, clear mounts, fitted straps and a vented chin cup. It builds only the helmet, in a separate `Gridiron_Rig2_Helmet_V5` collection. Hide earlier helmet collections before reviewing. V5 uses a measured neutral scene mesh named `Head` when available (preferring the named Rig 2 hierarchy); otherwise it uses the 1.180-stud head and torso-relative center above. Clearances in the script target a nominal rounded head, not a verified fit on the StarterCharacter or ShowcaseRig.

Copy [the V5 staged source](build_rig2_helmet_v5_staged.py) to Jayden’s PC, then send these commands through local MCP to the Python Console in the open Blender window, in Object Mode. Keep the namespace between calls:

```python
v5 = {"__name__": "gridiron_v5"}; exec(compile(open(r"C:\Gridiron\build_rig2_helmet_v5_staged.py", encoding="utf-8").read(), "build_rig2_helmet_v5_staged.py", "exec"), v5)
v5["build_stage"](1)  # Sculpted shell and apertures
v5["build_stage"](2)  # Continuous cage and inset struts
v5["build_stage"](3)  # Clear clamps, brow plate, buckles and release tabs
v5["build_stage"](4)  # Textured liner and rubber edge
v5["build_stage"](5)  # Chin cup and four straps
```

Run `v5["build_all_staged"]()` to rebuild only V5 in one call. To recolor, use `v5["build_all_staged"](colorway="gridiron_green_gold")` or `colorway="stealth_black_gold"`. Stage runs report evaluated triangle counts. Compare front, side, rear and three-quarter views against the reference and check the head and eye opening on the actual rig before approval.

The build does not export. Only after approval, call `v5["export_helmet"](r"C:\Gridiron\Exports")` separately for `Gridiron_Rig2_Helmet_V5.fbx`. Bake or reauthor the procedural appearance for Roblox; the FBX does not carry it.

### Original helmet and shoulder pads study

Copy the source to the path below (or replace it with its actual path) and send this Python one-liner through local MCP, in Object Mode:

```python
exec(compile(open(r"C:\Gridiron\build_rig2_helmet_and_pads.py", encoding="utf-8").read(), "build_rig2_helmet_and_pads.py", "exec"), {"__name__": "__main__"})
```

To choose another finish and optionally write `Gridiron_Rig2_Gear.fbx` for Roblox Studio, load the source without running the default build, then call:

```python
ns = {"__name__": "gridiron_gear"}; exec(compile(open(r"C:\Gridiron\build_rig2_helmet_and_pads.py", encoding="utf-8").read(), "build_rig2_helmet_and_pads.py", "exec"), ns); ns["build_all"](colorway="gridiron_green_gold", auto_fit=True, export_dir=r"C:\Gridiron\Exports")
```

Re-runs replace the `Gridiron_Rig2_Gear` collection; save a copy before hand-editing generated meshes. FBX carries the gear geometry, not Blender’s full procedural materials. Recreate or bake finishes for Roblox and check scale, attachment offsets and clipping on the owner's rig before use. Nothing is imported or published automatically.
