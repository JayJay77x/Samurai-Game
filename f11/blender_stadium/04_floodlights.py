from pathlib import Path
import runpy
import bpy

from mathutils import Vector

script = globals().get("__file__")
source_path = Path(bpy.path.abspath(script)) if script else None
if source_path is None or not source_path.is_file():
    space = bpy.context.space_data
    text = space.text if space and space.type == "TEXT_EDITOR" else None
    if text is None and script:
        text = bpy.data.texts.get(Path(script).name)
    source_path = Path(bpy.path.abspath(text.filepath)) if text and text.filepath else None
if source_path is None or not source_path.is_file():
    raise RuntimeError("Open this Python script from disk in Blender's Text Editor.")
path = source_path.resolve().with_name("stadium_common.py")
api = type("API", (), runpy.run_path(str(path)))

box, spot, notices, repeat = api.box, api.spot, api.notices, api.repeat
dim = api.dim
tower_xs, (head_y, head_z) = dim.TOWER_XS, dim.TOWER_HEAD_YZ
group = api.stage(4)


def bank(name, center, aim, columns, rows, spacing, watts):
    center, aim = Vector(center), Vector(aim)
    basis = (aim - center).to_track_quat("-Y", "Z").to_matrix()
    sx, sz = spacing
    box(group, name + "_Housing", center, (columns * sx + 0.6, 0.72, rows * sz + 0.5), "Steel", basis)
    for part, depth, size, finish in (
        ("Bezel", -0.52, (sx - 0.13, 0.38, sz - 0.13), "Canopy"),
        ("Lens", -0.77, (sx - 0.42, 0.15, sz - 0.43), "Lamp"),
    ):
        start = center + basis @ Vector((-(columns - 1) * sx / 2, depth, -(rows - 1) * sz / 2))
        obj = box(group, f"{name}_{part}", start, size, finish, basis)
        repeat(obj, columns, basis @ Vector((sx, 0, 0)))
        repeat(obj, rows, basis @ Vector((0, 0, sz)))
    emitter = center + (aim - center).normalized() * 0.9
    spot(group, name + "_Beam", emitter, aim, watts, 54)


for i, x in enumerate(tower_xs, 1):
    name = f"Tower_{i:02d}"
    bank(name, (x, head_y, head_z), (x * 0.55, 0, 1), 5, 3, dim.TOWER_SPACING, 2450000)

for i, t in enumerate((-0.38, -0.23, -0.075, 0.075, 0.23, 0.38), 1):
    x = t * 288
    name = f"Rim_{i:02d}"
    for side in (-1, 1):
        box(group, name + f"_Hanger_{side}", (x + side * 3.3, 272, 75.2),
            (0.42, 0.55, 2.8), "Steel")
    bank(name, (x, 272, 73.6), (x - t * 13, 178, 0), 3, 2, (2.95, 2.02), 370000)
notices(group, "floodlight towers and rim lamps")
