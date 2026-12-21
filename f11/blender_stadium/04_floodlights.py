from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

from mathutils import Vector

group = api.stage(4)
box = api.box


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
    api.spot(group, name + "_Beam", emitter, aim, watts, 54)


for i, x in enumerate((-95, -57, -19, 19, 57, 95), 1):
    name = f"Tower_{i:02d}"
    for side in (-1, 1):
        box(group, name + f"_Pylon_{side}", (x + 4.2 * side, 131, 45.6),
            (0.85, 0.85, 8.5), "Steel")
        api.bar(group, name + f"_Outrigger_{side}", (x + 4.2 * side, 131, 48.2),
                (x + 4.2 * side, 123, 47), 0.65, 0.65, "Steel")
    api.bar(group, name + "_Crossbrace", (x - 4.2, 131, 43), (x + 4.2, 131, 48.8),
            0.42, 0.42, "Steel")
    # Keep the lamp face ahead of the canopy's field-facing edge (Y ~= 127).
    bank(name, (x, 123, 47), (x * 0.55, 32, 1), 5, 3, (2.45, 1.48), 85000)

for i, t in enumerate((-0.38, -0.23, -0.075, 0.075, 0.23, 0.38), 1):
    x = t * 288
    name = f"Rim_{i:02d}"
    for side in (-1, 1):
        box(group, name + f"_Hanger_{side}", (x + side * 3.3, 128.2, 40.7),
            (0.42, 0.55, 2.8), "Steel")
    bank(name, (x, 128.2, 39.72), (x - t * 13, 88.2, 16.72), 3, 2, (2.95, 2.02), 24000)
api.notices(group, "floodlight towers and rim lamps")
