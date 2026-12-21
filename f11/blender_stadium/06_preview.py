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
from mathutils import Vector

group = api.stage(6)
scene = api.scene()
camera_data = bpy.data.cameras.new("GridironOverview")
camera = api.place(group, "GridironOverview", camera_data, (260, -330, 238))
camera.rotation_euler = (Vector((0, 36, 25)) - camera.location).to_track_quat("-Z", "Y").to_euler()
camera_data.lens = 29
camera_data.clip_end = 2000
scene.camera = camera

sky = bpy.data.lights.new("GridironSkyFill", "SUN")
sky.energy = 1.2
sky.angle = radians(18)
sky.color = (0.62, 0.76, 1.0)
sun = api.place(group, "GridironSkyFill", sky, (0, 0, 60))
sun.rotation_euler = (radians(29), radians(-26), radians(18))
scene.render.resolution_x = 1440
scene.render.resolution_y = 900
scene.render.resolution_percentage = 100
api.notices(group, "overview camera and sky fill")
