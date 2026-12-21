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
