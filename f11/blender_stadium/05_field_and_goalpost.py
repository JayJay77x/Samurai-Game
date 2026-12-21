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

master = runpy.run_path(str(path.with_name("goalpost_master.py")))
build_goalpost = master["build"]
group = api.stage(5)
box = api.box
dim = api.dim
box(group, "TurfSubBase", (0, 0, -1.52), (200, 400, 2), "Ground")
for i in range(int(dim.FIELD_LENGTH / dim.STRIPE_DEPTH)):
    y = -dim.FIELD_LENGTH / 2 + (i + 0.5) * dim.STRIPE_DEPTH
    finish = "TurfLight" if i % 2 else "TurfDark"
    box(group, f"TurfBand_{i + 1:02d}", (0, y, -0.5),
        (dim.FIELD_WIDTH, dim.STRIPE_DEPTH, 1), finish)
for sign in (-1, 1):
    box(group, f"SidelineApron_{sign}", (sign * 90, 0, -0.5), (20, 400, 1), "Apron")
    box(group, f"EndApron_{sign}", (0, sign * 190, -0.5), (160, 20, 1), "Apron")

build_goalpost(api, group, origin=(0, dim.FIELD_LENGTH / 2, 0), prefix="FarGoal")
build_goalpost(api, group, origin=(0, -dim.FIELD_LENGTH / 2, 0), facing=-1, prefix="NearGoal")
api.notices(group, "turf stripes and two instances of the padded goalpost master")
