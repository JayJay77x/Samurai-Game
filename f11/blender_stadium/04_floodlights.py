from pathlib import Path
import runpy
import bpy

from mathutils import Vector

script = globals().get("__file__")
if not script and bpy.context.space_data and bpy.context.space_data.type == "TEXT_EDITOR":
    script = bpy.context.space_data.text.filepath
path = Path(bpy.path.abspath(script)).resolve().with_name("stadium_common.py") if script else None
if path and path.is_file():
    api = type("API", (), runpy.run_path(str(path)))
else:
    helper = bpy.data.texts.get("stadium_common.py")
    if helper is None:
        raise RuntimeError("Open 04_floodlights.py and stadium_common.py from the same source folder.")
    namespace = {"__name__": "stadium_common"}
    exec(compile(helper.as_string(), helper.name, "exec"), namespace)
    api = type("API", (), namespace)

box, spot, notices = api.box, api.spot, api.notices
tower_xs, (head_y, head_z) = tuple(api.TOWER_XS), tuple(api.TOWER_HEAD_YZ)
group = api.stage(4)


def bank(name, center, aim, columns, rows, spacing, watts):
    center, aim = Vector(center), Vector(aim)
    basis = (aim - center).to_track_quat("-Y", "Z").to_matrix()
    sx, sz = spacing
    box(group, name + "_Housing", center, (columns * sx + 0.6, 0.72, rows * sz + 0.5), "Steel", basis)
    for row in range(rows):
        for column in range(columns):
            offset = ((column - (columns - 1) / 2) * sx, -0.52, (row - (rows - 1) / 2) * sz)
            socket = center + basis @ Vector(offset)
            ident = f"{name}_{row}_{column}"
            box(group, ident + "_Bezel", socket, (sx - 0.13, 0.38, sz - 0.13), "Canopy", basis)
            lens = center + basis @ Vector((offset[0], -0.77, offset[2]))
            box(group, ident + "_Lens", lens, (sx - 0.42, 0.15, sz - 0.43), "Lamp", basis)
    emitter = center + (aim - center).normalized() * 0.9
    spot(group, name + "_Beam", emitter, aim, watts, 54)


for i, x in enumerate(tower_xs, 1):
    name = f"Tower_{i:02d}"
    # Keep the lamp face ahead of the canopy's field-facing edge (Y ~= 127).
    bank(name, (x, head_y, head_z), (x * 0.55, 32, 1), 5, 3, (2.45, 1.48), 85000)

for i, t in enumerate((-0.38, -0.23, -0.075, 0.075, 0.23, 0.38), 1):
    x = t * 288
    name = f"Rim_{i:02d}"
    for side in (-1, 1):
        box(group, name + f"_Hanger_{side}", (x + side * 3.3, 128.2, 40.7),
            (0.42, 0.55, 2.8), "Steel")
    bank(name, (x, 128.2, 39.72), (x - t * 13, 88.2, 16.72), 3, 2, (2.95, 2.02), 24000)
notices(group, "floodlight towers and rim lamps")
