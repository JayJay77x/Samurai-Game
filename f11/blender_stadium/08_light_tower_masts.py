from math import cos, radians, tan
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

group = api.stage(8)
box, bar = api.box, api.bar
dim = api.dim
levels = dim.TOWER_LEVELS
corners = ((-1, -1), (1, -1), (1, 1), (-1, 1))
tilt = radians(6)


def footing_z(y):
    return dim.ROOF_Z + 1.1 / cos(tilt) - (y - dim.ROOF_Y) * tan(tilt) + 0.45

for i, x in enumerate(dim.TOWER_XS, 1):
    name = f"Mast_{i:02d}"
    rings = []
    for z, width, depth in levels:
        ring = []
        for sx, sy in corners:
            py = dim.TOWER_MAST_Y + sy * depth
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
