from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

from math import radians
from mathutils import Matrix

group = api.stage(3)
box = api.box
box(group, "ConcourseBackWall", (0, 116.5, 22.8), (264, 2, 5.5), "Concrete")
box(group, "ConcourseDeck", (0, 114.1, 20.3), (266, 7, 0.55), "Concrete")
box(group, "FasciaBeam", (0, 113.5, 23), (268, 2.2, 2.6), "Steel")
box(group, "FasciaGoldStripe", (0, 112.35, 22.15), (268, 0.24, 0.34), "Gold")

for x in range(-112, 113, 28):
    box(group, f"ConcourseColumn_{x}", (x, 114.8, 25), (1.8, 1.8, 12), "Steel")
for row in range(10):
    y, z = 115.5 + row * 2.4, 24.8 + row * 1.15
    box(group, f"UpperRiser_{row:02d}", (0, y, z), (268, 2.5, 1.18), "Concrete")
    for bay in range(8):
        box(group, f"UpperSeat_{row:02d}_{bay}", ((bay - 3.5) * 33, y - 0.4, z + 0.72),
            (30.1, 0.9, 0.28), "Seat")

box(group, "SkyboxWall", (0, 143.5, 38.5), (272, 4, 7.5), "Canopy")
for x in range(-100, 101, 25):
    box(group, f"SkyboxWindow_{x}", (x, 141.35, 38.6), (19.5, 0.3, 3.4), "Glass")
    for dx in (-6.5, 0, 6.5):
        box(group, f"WindowMullion_{x}_{dx}", (x + dx, 141.15, 38.6), (0.1, 0.12, 3.5), "Steel")

tilt = Matrix.Rotation(radians(-6), 3, "X")
box(group, "StadiumRoofCanopy", (0, 140, 42.2), (288, 26, 2.2), "Canopy", tilt)
for x in range(-132, 133, 22):
    api.bar(group, f"RoofBottomChord_{x}", (x, 128, 38.8), (x, 151, 37.0), 0.66, 0.66, "Steel")
    for index in range(5):
        y = 128 + 4.3 * index
        start = (x, y, 38.8 - 0.34 * index)
        end = (x, y + 4.3, 42.05 - 0.46 * index)
        api.bar(group, f"RoofWeb_{x}_{index}", start, end, 0.28, 0.28, "Steel")
for y, z in ((128, 38.8), (139, 37.94), (151, 37.0)):
    box(group, f"LongitudinalRoofChord_{y}", (0, y, z), (288, 0.6, 0.6), "Steel")
api.notices(group, "upper deck, concourse and roof trusses")
