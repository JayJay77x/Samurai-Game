from pathlib import Path
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

group = api.stage(5)
box, cylinder = api.box, api.cylinder
box(group, "TurfSubBase", (0, 72, -1.52), (300, 220, 2), "Ground")
for i in range(28):
    finish = "TurfDark" if i // 2 % 2 else ("TurfLight" if i % 2 else "TurfMid")
    box(group, f"TurfBand_{i + 1:02d}", (0, -26 + (i + 0.5) * 6.5, -0.5),
        (280, 6.5, 1), finish)
box(group, "SidelineApron", (0, 72, -0.5), (280, 14, 1.02), "Apron")

cylinder(group, "SupportPost", (18, 67.2, 0), (18, 67.2, 10.2), 0.36, "Post")
cylinder(group, "GooseneckArm", (18, 67.35, 10.2), (18, 63.85, 10.2), 0.34, "Post")
cylinder(group, "Crossbar", (8.4, 64, 10.2), (27.6, 64, 10.2), 0.28, "Post")
for x in (8.7, 27.3):
    cylinder(group, f"Upright_{x}", (x, 64, 10.2), (x, 64, 29.7), 0.22, "Post")
    box(group, f"WindRibbon_{x}", (x + 0.3, 64, 29.2), (0.18, 0.08, 1.6), "Gold")
cylinder(group, "OchreSleeve", (18, 67.2, 0), (18, 67.2, 6.8), 0.995, "Pad", 32)
for z in (0.11, 6.69):
    cylinder(group, f"PadBinding_{z}", (18, 67.2, z - 0.09), (18, 67.2, z + 0.09),
             1.035, "Binding", 32)
box(group, "PadCoverSeam", (17.005, 67.2, 3.4), (0.032, 0.08, 6.4), "Seam")
api.notices(group, "turf stripes and padded showcase goalpost")
