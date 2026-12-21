from pathlib import Path
import runpy

import bpy
from mathutils import Vector

NAME = "GridironGoalpost"
MARKER = "GridironGoalpostInspection"


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def inspection_window(scene):
    wm = bpy.context.window_manager
    existing = next((window for window in wm.windows if window.scene == scene), None)
    if existing:
        return existing
    original = bpy.context.window
    if bpy.app.background or not original:
        return None
    previous = {window.as_pointer() for window in wm.windows}
    with bpy.context.temp_override(window=original):
        if not bpy.ops.wm.window_new_main.poll():
            print("[Gridiron] Goalpost stage built; un-maximize the Text Editor and rerun to open the inspection window.")
            return None
        if bpy.ops.wm.window_new_main() != {"FINISHED"}:
            raise RuntimeError("Blender could not open an inspection window.")
    window = next((item for item in wm.windows if item.as_pointer() not in previous), None)
    if window is None:
        raise RuntimeError("Blender did not expose the new inspection window.")
    window.scene = scene
    if window.screen and not any(area.type == "VIEW_3D" for area in window.screen.areas):
        area = max(window.screen.areas, key=lambda item: item.width * item.height)
        area.type = "VIEW_3D"
    return window


def frame(api, group, scene):
    api.box(group, "NeutralSweepFloor", (0, 0, -0.23), (260, 260, 0.4), "Concrete")
    shots = (
        ("Front", (0, -61, 15.0), (0, 0, 15.0), 35),
        ("ThreeQuarter", (42, -53, 23), (0, 1, 15), 39),
        ("PadCloseup", (4.8, -4.8, 7.9), (0, 3.2, 5.5), 52),
        ("GooseneckSide", (24, 1.6, 12.5), (0, 1.6, 8.9), 74),
    )
    for name, location, target, lens in shots:
        data = bpy.data.cameras.new(f"GP_{name}")
        data.lens = lens
        camera = api.place(group, data.name, data, location)
        aim(camera, target)
        if name == "ThreeQuarter":
            scene.camera = camera
    for name, location, target, power, size, color in (
        ("Key", (12, -10, 22), (0, 1, 13), 2600, 12, (1.0, 0.89, 0.75)),
        ("Fill", (-14, -7, 15), (0, 0, 12), 1700, 16, (0.78, 0.88, 1.0)),
        ("Rim", (7, 13, 27), (0, 2, 17), 3600, 13, (1.0, 0.94, 0.88)),
        ("PadFill", (-4, -3, 8), (0, 3, 5), 280, 6, (1.0, 0.94, 0.83)),
    ):
        light = bpy.data.lights.new(f"GP_{name}", "AREA")
        light.energy, light.size, light.color = power, size, color
        aim(api.place(group, light.name, light, location), target)
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 1600
    scene.render.resolution_percentage = 100


def run(number):
    path = Path(__file__).resolve()
    api = type("API", (), runpy.run_path(str(path.with_name("stadium_common.py"))))
    build = runpy.run_path(str(path.with_name("goalpost_master.py")))["build"]
    scene = bpy.data.scenes.get(NAME)
    if scene is None and number == 1:
        scene = bpy.data.scenes.new(NAME)
        scene[MARKER] = True
    if scene is None or not scene.get(MARKER):
        raise RuntimeError("Run GP_01 first. An unrelated scene cannot be reused.")
    if number > 1:
        previous = scene.collection.children.get(f"{NAME}_{number - 1:02d}")
        if previous is None or previous.get(api.STAGE_KEY) != number - 1 or not previous.get(api.OWNER):
            raise RuntimeError(f"Run goalpost stage {number - 1:02d} first.")
    group = api.stage(number, target=scene)
    if number == 4:
        frame(api, group, scene)
    else:
        parts = ("base", "neck", "uprights")
        build(api, group, sections=(parts[number - 1],))
    window = inspection_window(scene)
    if window and window.screen:
        for area in window.screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.shading.color_type = "MATERIAL"
                space.overlay.show_extras = False
                region = space.region_3d
                if number == 4:
                    region.view_perspective = "CAMERA"
                else:
                    target = (0, 2, 3.8 if number == 1 else 13 if number == 3 else 7.5)
                    region.view_location = target
                    region.view_distance = (15, 28, 52)[number - 1]
                    region.view_rotation = Vector((-12, 18, -7)).to_track_quat("-Z", "Y")
                    region.view_perspective = "PERSP"
    api.notices(group, "goalpost inspection")
