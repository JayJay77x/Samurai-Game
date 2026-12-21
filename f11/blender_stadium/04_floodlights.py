from pathlib import Path
import runpy
import bpy

from mathutils import Vector

script = globals().get("__file__")
space = bpy.context.space_data
if not script and space and space.type == "TEXT_EDITOR" and space.text:
    script = space.text.filepath
path = Path(bpy.path.abspath(script)).resolve().with_name("stadium_common.py") if script else None
if path and path.is_file():
    api = type("API", (), runpy.run_path(str(path)))
else:
    helper = bpy.data.texts.get("stadium_common.py")
    if helper is None:
        raise RuntimeError("Open 04_floodlights.py and stadium_common.py from the same source folder.")
    namespace = {"__name__": "stadium_common", "__file__": bpy.path.abspath(helper.filepath)}
    exec(compile(helper.as_string(), helper.name, "exec"), namespace)
    api = type("API", (), namespace)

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
