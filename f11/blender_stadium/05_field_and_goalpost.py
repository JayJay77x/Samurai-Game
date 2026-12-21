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

yardlines = (-12, 8, 18, 28, 38, 48, 58, 66)
box(group, "YardLine_Foreground", (0, -1.85, 0.016), (272, 0.55, 0.032), "Paint")
for i, y in enumerate(yardlines, 1):
    box(group, f"YardLine_{i:02d}", (0, y, 0.016), (272, 0.42 if i % 2 == 0 else 0.30, 0.032),
        "Paint")
for side in (-1, 1):
    box(group, f"Sideline_{side}", (side * 136, 26, 0.015), (0.45, 76, 0.032), "Paint")
for i in range(29):
    y = -8 + 2.5 * i
    if abs(y + 1.85) < 1 or any(abs(y - line) < 0.9 for line in yardlines):
        continue
    for x in (-42, -26, -11, 11, 26, 42):
        box(group, f"Hash_{i:02d}_{x}", (x, y, 0.016), (1.75, 0.24, 0.03), "Paint")

digits = {
    "3": ("####", "...#", "...#", ".###", "...#", "...#", "####"),
    "4": ("#..#", "#..#", "#..#", "####", "...#", "...#", "...#"),
    "0": ("####", "#..#", "#..#", "#..#", "#..#", "#..#", "####"),
}
for label, y in (("30", 23), ("40", 43)):
    for x in (-22, 22):
        for digit, char in enumerate(label):
            for row, cells in enumerate(digits[char]):
                for col, filled in enumerate(cells):
                    if filled == "#":
                        box(group, f"FieldNum_{label}_{x}_{digit}_{row}_{col}",
                            (x + (digit * 5 + col - 4) * 0.72, y + (3 - row) * 0.68, 0.018),
                            (0.72, 0.68, 0.024), "Paint")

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
api.notices(group, "turf, paint and padded showcase goalpost")
