from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

from math import radians
from mathutils import Matrix

group = api.stage(2)
box = api.box
box(group, "PerimeterWall", (0, 76, 3.8), (264, 3.2, 7.6), "Concrete")
box(group, "WallCoping", (0, 76, 7.85), (266, 3.8, 0.7), "Steel")
for height in (2.55, 6.25):
    box(group, f"RibbonTrim_{height:.2f}", (0, 74.34, height), (264, 0.22, 0.2), "Gold")
for index in range(12):
    x = -121 + 22 * index
    box(group, f"RibbonPanel_{index:02d}", (x, 74.32, 4.4), (21.75, 0.18, 3.35), "Canopy")
for x in (-59, 59):
    box(group, f"TunnelMouth_{x}", (x, 74.24, 3.1), (12, 0.26, 4.8), "Canopy")
    box(group, f"TunnelLintel_{x}", (x, 74.1, 5.8), (13.5, 0.8, 0.6), "Steel")

for row in range(16):
    y, z = 80.5 + row * 2.0, 8.2 + row * 0.8
    box(group, f"LowerRiser_{row:02d}", (0, y, z), (264, 2.1, 0.82), "Concrete")
    for bay in range(8):
        x = (bay - 3.5) * 33
        box(group, f"LowerSeat_{row:02d}_{bay}", (x, y - 0.35, z + 0.52), (29.5, 0.85, 0.26), "Seat")
    for aisle in range(-3, 4):
        box(group, f"AisleStep_{row:02d}_{aisle}", (aisle * 33, y - 0.82, z + 0.45),
            (3.3, 1.05, 0.22), "Steel")

for aisle in range(-3, 4):
    x = aisle * 33
    api.bar(group, f"AisleRail_{aisle}", (x, 79, 9.7), (x, 111, 22.5), 0.14, 0.14, "Gold")
for side in (-1, 1):
    basis = Matrix.Rotation(radians(-side * 68), 3, "Z")
    for row in range(13):
        x, y, z = basis @ api.Vector((0, (row - 6) * 2.1, 7 + row * 1.35))
        center = (side * 158 + x, 56 + y, z)
        box(group, f"WingRiser_{side}_{row:02d}", center, (87, 2.25, 1.35), "Concrete", basis)
        x, y, z = basis @ api.Vector((0, (row - 6) * 2.1 - 0.28, 7.84 + row * 1.35))
        box(group, f"WingSeat_{side}_{row:02d}", (side * 158 + x, 56 + y, z),
            (85.5, 0.9, 0.3), "Seat", basis)
box(group, "FrontHandrail", (0, 78.2, 9.2), (264, 0.16, 0.16), "Steel")
api.notices(group, "lower bowl and wings")
