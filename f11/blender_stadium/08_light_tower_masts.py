from math import cos, radians, tan
from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

group = api.stage(8)
box, bar = api.box, api.bar
levels = ((None, 3.0, 1.85), (46.2, 2.7, 1.61), (48.3, 2.4, 1.37),
          (50.5, 2.1, 1.14), (52.7, 1.8, 0.95))
corners = ((-1, -1), (1, -1), (1, 1), (-1, 1))
tilt = radians(6)


def footing_z(y):
    return 42.2 + 1.1 / cos(tilt) - (y - 140) * tan(tilt) + 0.45

for i, x in enumerate(api.TOWER_XS, 1):
    name = f"Mast_{i:02d}"
    rings = []
    for z, width, depth in levels:
        ring = []
        for sx, sy in corners:
            py = api.TOWER_MAST_Y + sy * depth
            ring.append((x + sx * width, py, footing_z(py) if z is None else z))
        rings.append(ring)
    for k, (px, py, pz) in enumerate(rings[0]):
        box(group, f"{name}_Plinth_{k}", (px, py, pz - 0.23), (1.45, 1.35, 0.65), "Concrete")
        box(group, f"{name}_Shoe_{k}", (px, py, pz + 0.11), (1.04, 0.94, 0.18), "Steel")
    for level, ring in enumerate(rings):
        for k, point in enumerate(ring):
            adjacent = (k + 1) % 4
            bar(group, f"{name}_Tie_{level}_{k}", point, ring[adjacent], 0.25, 0.25, "Steel")
            if level == len(rings) - 1:
                continue
            upper = rings[level + 1]
            bar(group, f"{name}_Leg_{level}_{k}", point, upper[k], 0.42, 0.42, "Steel")
            bar(group, f"{name}_BraceA_{level}_{k}", point, upper[adjacent], 0.17, 0.17, "Steel")
            bar(group, f"{name}_BraceB_{level}_{k}", ring[adjacent], upper[k], 0.17, 0.17, "Steel")

api.notices(group, "roof footings and four tapered lattice mast faces per tower")
