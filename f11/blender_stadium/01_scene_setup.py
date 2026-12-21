from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

from mathutils import Vector

scene = api.scene(create=True)
group = api.stage(1)
window = bpy.context.window
if window and not bpy.app.background:
    window.scene = scene
    for area in window.screen.areas:
        if area.type != "VIEW_3D":
            continue
        space = area.spaces.active
        space.clip_end = 2000
        space.shading.color_type = "MATERIAL"
        region = space.region_3d
        region.view_perspective = "PERSP"
        region.view_location = (0, 80, 12)
        region.view_distance = 345
        region.view_rotation = Vector((-140, 270, -186)).to_track_quat("-Z", "Y")
api.notices(group, "scene ready")
