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

Copy the source to the path below (or replace it with its actual path) and send this Python one-liner through local MCP, in Object Mode:

```python
exec(compile(open(r"C:\Gridiron\build_rig2_helmet_and_pads.py", encoding="utf-8").read(), "build_rig2_helmet_and_pads.py", "exec"), {"__name__": "__main__"})
```

To choose another finish and optionally write `Gridiron_Rig2_Gear.fbx` for Roblox Studio, load the source without running the default build, then call:

```python
ns = {"__name__": "gridiron_gear"}; exec(compile(open(r"C:\Gridiron\build_rig2_helmet_and_pads.py", encoding="utf-8").read(), "build_rig2_helmet_and_pads.py", "exec"), ns); ns["build_all"](colorway="gridiron_green_gold", auto_fit=True, export_dir=r"C:\Gridiron\Exports")
```

Re-runs replace the `Gridiron_Rig2_Gear` collection; save a copy before hand-editing generated meshes. FBX carries the gear geometry, not Blender’s full procedural materials. Recreate or bake finishes for Roblox and check scale, attachment offsets and clipping on the owner's rig before use. Nothing is imported or published automatically.
