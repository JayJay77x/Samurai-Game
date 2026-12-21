"""Optional local stills. Run after building and saving the stadium."""

from pathlib import Path

import bpy
from mathutils import Vector

SHOTS = (
    ("stadium_overview", (260, -330, 238), (0, 36, 25), 29),
    ("stadium_lighting", (114, 145, 74), (0, 275, 89), 31),
    ("stadium_turf", (57, -61, 2.6), (47, -30, 0), 42),
    ("stadium_goalpost", (36, 114, 20), (0, 181, 22), 39),
    ("stadium_pad", (5, 176, 6), (0, 186, 3.3), 49),
)


def render_previews():
    scene = bpy.data.scenes.get("GridironStadium")
    if scene is None or not scene.get("GridironStadiumGenerator"):
        raise RuntimeError("Build the GridironStadium scene before rendering stills.")
    if not bpy.data.filepath:
        raise RuntimeError("Save the .blend before rendering stills.")
    directory = Path(bpy.data.filepath).resolve().parent
    render = scene.render
    original = scene.camera, render.filepath, render.image_settings.file_format
    data = bpy.data.cameras.new("GridironStillCamera")
    camera = bpy.data.objects.new(data.name, data)
    scene.collection.objects.link(camera)
    try:
        scene.camera = camera
        render.image_settings.file_format = "PNG"
        for name, position, target, lens in SHOTS:
            camera.location = position
            camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
            data.lens, data.clip_end = lens, 2000
            render.filepath = str(directory / f"{name}.png")
            if bpy.ops.render.render(write_still=True, scene=scene.name) != {"FINISHED"}:
                raise RuntimeError(f"Rendering {name} did not finish.")
    finally:
        scene.camera, render.filepath, render.image_settings.file_format = original
        bpy.data.objects.remove(camera, do_unlink=True)
        bpy.data.cameras.remove(data)


render_previews()
