from pathlib import Path
import runpy
import bpy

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

from math import radians
from mathutils import Matrix

group = api.stage(2)
dim = api.dim


def shifted(p):
    return (p[0], p[1] + dim.END_STAND_SHIFT, p[2])


def box(group, name, location, size, finish, basis=None):
    return api.box(group, name, shifted(location), size, finish, basis)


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
    y, z = 80.5 + row * dim.SEAT_TREAD, 8.2 + row * dim.LOWER_RISE
    floor = z + dim.LOWER_RISE / 2
    box(group, f"LowerRiser_{row:02d}", (0, y, floor / 2), (264, dim.SEAT_TREAD, floor), "Concrete")
    for bay in range(8):
        x = (bay - 3.5) * 33 - 7.5 * dim.SEAT_PITCH
        api.seat_row(group, f"LowerSeat_{row:02d}_{bay}", shifted((x, y, z + dim.LOWER_RISE / 2)), 16)
    for aisle in range(-3, 4):
        box(group, f"AisleStep_{row:02d}_{aisle}", (aisle * 33, y - dim.SEAT_TREAD * 0.75, floor - 0.75),
            (3.3, dim.SEAT_TREAD / 2, 0.25), "Concrete")

for aisle in range(-3, 4):
    x = aisle * 33
    api.bar(group, f"AisleRail_{aisle}", shifted((x, 79, 11.8)),
            shifted((x, 80.5 + 15 * dim.SEAT_TREAD, 11.8 + 15 * dim.LOWER_RISE)), 0.14, 0.14, "Gold")
for side in (-1, 1):
    basis = Matrix.Rotation(radians(-side * 90), 3, "Z")
    for row in range(13):
        x = side * (105 + row * dim.SEAT_TREAD)
        floor = 7 + row * dim.LOWER_RISE
        for section in (-1, 0, 1):
            y = section * 124
            api.box(group, f"WingRiser_{side}_{section}_{row:02d}", (x, y, floor / 2),
                    (124, dim.SEAT_TREAD, floor), "Concrete", basis)
            for bay in (-1, 0, 1):
                offset = basis @ api.Vector((bay * 41 - 9.5 * dim.SEAT_PITCH, 0, 0))
                api.seat_row(group, f"WingSeat_{side}_{section}_{row:02d}_{bay}",
                             api.Vector((x, y, floor)) + offset, 20, basis)
box(group, "FrontHandrail", (0, 78.2, 9.2), (264, 0.16, 0.16), "Steel")
api.notices(group, "lower bowl and wings")
