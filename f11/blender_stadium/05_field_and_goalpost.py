from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

script = globals().get("__file__")
space = bpy.context.space_data
text = space.text if space and space.type == "TEXT_EDITOR" else None
if text and text.filepath and text.name.startswith("05_field_and_goalpost"):
    script = text.filepath
if not script:
    raise RuntimeError("Open stage 05 from the extracted source folder.")
master = runpy.run_path(str(Path(bpy.path.abspath(script)).resolve().with_name("goalpost_master.py")))
build_goalpost = master["build"]
group = api.stage(5)
box = api.box
box(group, "TurfSubBase", (0, 72, -1.52), (300, 220, 2), "Ground")
for i in range(28):
    finish = "TurfDark" if i // 2 % 2 else ("TurfLight" if i % 2 else "TurfMid")
    box(group, f"TurfBand_{i + 1:02d}", (0, -26 + (i + 0.5) * 6.5, -0.5),
        (280, 6.5, 1), finish)
box(group, "SidelineApron", (0, 72, -0.5), (280, 14, 1.02), "Apron")

build_goalpost(api, group, origin=(18, 64, 0.01), prefix="FarGoal")
build_goalpost(api, group, origin=(-18, -16, 0), facing=-1, prefix="NearGoal")
api.notices(group, "turf stripes and two instances of the padded goalpost master")
