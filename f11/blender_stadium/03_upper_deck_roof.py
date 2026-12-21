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

group = api.stage(3)
dim = api.dim
box = api.box
box(group, "ConcourseBackWall", (0, 264, 38), (264, 2, 12), "Concrete")
box(group, "ConcourseDeck", (0, 255, 32), (266, 18, 1.25), "Concrete")
box(group, "FasciaBeam", (0, 251, 44), (268, 2.2, 2.6), "Steel")
box(group, "FasciaGoldStripe", (0, 249.85, 43.15), (268, 0.24, 0.34), "Gold")

for x in range(-112, 113, 28):
    box(group, f"ConcourseColumn_{x}", (x, 259, 22), (1.8, 1.8, 44), "Steel")
for row in range(10):
    y, z = 253 + row * dim.SEAT_TREAD, dim.UPPER_START_Z + row * dim.UPPER_RISE
    bottom = 43
    top = z + dim.UPPER_RISE / 2
    box(group, f"UpperRiser_{row:02d}", (0, y, (bottom + top) / 2), (268, dim.SEAT_TREAD, top - bottom), "Concrete")
    for bay in range(8):
        x = (bay - 3.5) * 33 - 7.5 * dim.SEAT_PITCH
        api.seat_row(group, f"UpperSeat_{row:02d}_{bay}", (x, y, z + dim.UPPER_RISE / 2), 16)

box(group, "SkyboxWall", (0, 287, 68), (272, 4, 9), "Canopy")
for x in range(-100, 101, 25):
    box(group, f"SkyboxWindow_{x}", (x, 284.85, 68), (19.5, 0.3, 5), "Glass")
    for dx in (-6.5, 0, 6.5):
        box(group, f"WindowMullion_{x}_{dx}", (x + dx, 284.65, 68), (0.1, 0.12, 5.1), "Steel")

tilt = Matrix.Rotation(radians(-6), 3, "X")
box(group, "StadiumRoofCanopy", (0, dim.ROOF_Y, dim.ROOF_Z), (288, 30, 2.2), "Canopy", tilt)
box(group, "UpperDeckSupport", (0, 268, 41.75), (268, 35, 2.5), "Steel")
for x in range(-112, 113, 28):
    box(group, f"RearSupport_{x}", (x, 281, 20.5), (2, 2, 41), "Steel")
for x in range(-132, 133, 22):
    box(group, f"CanopyPost_{x}", (x, 287, 69), (1.35, 1.35, 17), "Steel")
    api.bar(group, f"RoofBottomChord_{x}", (x, 271, 73.8), (x, 299, 71), 0.66, 0.66, "Steel")
    for index in range(6):
        y = 271 + 4.6 * index
        start = (x, y, 73.8 - 0.46 * index)
        end = (x, y + 4.6, 77.45 - 0.48 * index)
        api.bar(group, f"RoofWeb_{x}_{index}", start, end, 0.28, 0.28, "Steel")
for y, z in ((271, 73.8), (285, 72.4), (299, 71)):
    box(group, f"LongitudinalRoofChord_{y}", (0, y, z), (288, 0.6, 0.6), "Steel")
api.notices(group, "upper deck, concourse and roof trusses")
