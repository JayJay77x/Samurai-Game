from pathlib import Path
import runpy
import bpy
from mathutils import Vector

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

group = api.stage(9)
bar = api.bar

for i, x in enumerate(api.TOWER_XS, 1):
    name = f"HeadFrame_{i:02d}"
    front_y, front_z = api.TOWER_HEAD_YZ
    center = Vector((x, front_y, front_z))
    aim = Vector((x * 0.55, 32, 1))
    basis = (aim - center).to_track_quat("-Y", "Z").to_matrix()

    def rear(dx, dz):
        return center + basis @ Vector((dx, 0.46, dz))

    for side in (-1, 1):
        top, bottom = rear(side * 3.6, 1.55), rear(side * 3.6, -1.55)
        upper_joint = (x + side * 1.8, api.TOWER_MAST_Y - 0.95, 52.7)
        lower_joint = (x + side * 2.4, api.TOWER_MAST_Y - 1.37, 48.3)
        bar(group, f"{name}_UpperArm_{side}", upper_joint, top, 0.45, 0.45, "Steel")
        bar(group, f"{name}_LowerArm_{side}", lower_joint, bottom, 0.45, 0.45, "Steel")
        bar(group, f"{name}_Diagonal_{side}", lower_joint, top, 0.27, 0.27, "Steel")
        bar(group, f"{name}_Upright_{side}", bottom, top, 0.35, 0.35, "Steel")
    for row in (-1, 0, 1):
        bar(group, f"{name}_MountRail_{row}", rear(-6.15, row * 1.48), rear(6.15, row * 1.48),
            0.29, 0.38, "Steel")

api.notices(group, "triangulated cantilevers and three lamp mounting rails per tower")
