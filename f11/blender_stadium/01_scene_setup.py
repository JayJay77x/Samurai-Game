from pathlib import Path
import runpy
import bpy

script = globals().get("__file__")
space = bpy.context.space_data
if not script and space and space.type == "TEXT_EDITOR" and space.text:
    script = space.text.filepath
if not script:
    raise RuntimeError("Open this stage from the extracted source folder.")
path = Path(bpy.path.abspath(script)).resolve().with_name("stadium_common.py")
api = type("API", (), runpy.run_path(str(path)))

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
        region.view_location = (0, 45, 28)
        region.view_distance = 565
        region.view_rotation = Vector((-140, 270, -186)).to_track_quat("-Z", "Y")
api.notices(group, "scene ready")
