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
