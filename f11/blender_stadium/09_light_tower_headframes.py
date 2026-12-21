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

group = api.stage(9)
bar = api.bar
dim = api.dim
sx, sz = dim.TOWER_SPACING
upper_z, upper_width, upper_depth = dim.TOWER_LEVELS[-1]
lower_z, lower_width, lower_depth = dim.TOWER_LEVELS[-3]

for i, x in enumerate(dim.TOWER_XS, 1):
    name = f"HeadFrame_{i:02d}"
    front_y, front_z = dim.TOWER_HEAD_YZ
    center = Vector((x, front_y, front_z))
    aim = Vector((x * 0.55, 0, 1))
    basis = (aim - center).to_track_quat("-Y", "Z").to_matrix()

    def rear(dx, dz):
        return center + basis @ Vector((dx, 0.47, dz))

    for side in (-1, 1):
        top, bottom = rear(side * 1.5 * sx, sz), rear(side * 1.5 * sx, -sz)
        upper_joint = (x + side * upper_width, dim.TOWER_MAST_Y - upper_depth, upper_z)
        lower_joint = (x + side * lower_width, dim.TOWER_MAST_Y - lower_depth, lower_z)
        bar(group, f"{name}_UpperArm_{side}", upper_joint, top, 0.45, 0.45, "Steel")
        bar(group, f"{name}_LowerArm_{side}", lower_joint, bottom, 0.45, 0.45, "Steel")
        bar(group, f"{name}_Diagonal_{side}", lower_joint, top, 0.27, 0.27, "Steel")
        bar(group, f"{name}_Upright_{side}", bottom, top, 0.35, 0.35, "Steel")
    rail = bar(group, f"{name}_MountRails", rear(-2.5 * sx, -sz), rear(2.5 * sx, -sz),
               0.29, 0.38, "Steel")
    api.repeat(rail, 3, basis @ Vector((0, 0, sz)))

api.notices(group, "triangulated cantilevers and three lamp mounting rails per tower")
