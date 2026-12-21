from collections import defaultdict
from math import ceil, hypot
from pathlib import Path
from random import Random
import runpy
import bpy

helper = bpy.data.texts.get("stadium_common.py")
api = helper.as_module() if helper else type("API", (), runpy.run_path(
    str(Path(__file__).resolve().with_name("stadium_common.py"))
))

scene = api.scene()
field = scene.collection.children.get("Gridiron_05")
if not field or not field.objects.get("TurfBand_01") or field.objects.get("YardLine_Foreground"):
    raise RuntimeError("Run the updated stage 05 before applying blade paint.")
group = api.stage(10)
rng = Random(2510)
batches = defaultdict(list)


def surface(y):
    return 0.01 if 65 <= y <= 79 else 0.0


def grass(y):
    if 65 <= y <= 79:
        return "Apron"
    band = int((y + 26) / 6.5)
    return "TurfDark" if band // 2 % 2 else ("TurfLight" if band % 2 else "TurfMid")


def blade(x, y, dx, dy, paint):
    z = surface(y)
    width = rng.uniform(0.009, 0.025)
    h = rng.uniform(0.022, 0.074)
    lean = rng.uniform(0.015, 0.064)
    side = lean * rng.uniform(-0.55, 0.55)
    left = (x - dy * width, y + dx * width, z - 0.003)
    right = (x + dy * width, y - dx * width, z - 0.003)
    tip = (x + dx * lean - dy * side, y + dy * lean + dx * side, z + h)
    root = grass(y)
    if not paint:
        batches[root].append((left, right, tip))
        return
    joint = tuple((a + b) / 2 for a, b in zip(left, right))
    mid_left = tuple(a * 0.56 + b * 0.44 for a, b in zip(left, tip))
    mid_right = tuple(a * 0.56 + b * 0.44 for a, b in zip(right, tip))
    batches[root].extend(((left, joint, mid_left), (joint, mid_right, mid_left), (joint, right, mid_right)))
    batches["Paint"].append((mid_left, mid_right, tip))


def fringe(a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = max(1, ceil(hypot(dx, dy) / 0.11))
    length = hypot(dx, dy)
    nx, ny = dy / length, -dx / length
    for i in range(n):
        t = (i + rng.random()) / n
        out = rng.uniform(-0.046, 0.071)
        x, y = a[0] + dx * t, a[1] + dy * t
        blade(x + nx * out, y + ny * out, nx, ny, rng.random() > (0.14 if out < 0 else 0.44))
        if i % 3 == 0:
            blade(x - nx * 0.095, y - ny * 0.095, -nx, -ny, True)


def patch(x, y, w, d, exposed=(True, True, True, True)):
    # Recess the continuous coat slightly inside the blade fringe.
    bottom, right, top, left = exposed
    l, r = x - w / 2, x + w / 2
    b, t = y - d / 2, y + d / 2
    corners = ((l, b), (r, b), (r, t), (l, t))
    shape = ((l + 0.023 * left, b + 0.023 * bottom), (r - 0.023 * right, b + 0.023 * bottom),
             (r - 0.023 * right, t - 0.023 * top), (l + 0.023 * left, t - 0.023 * top))
    z = surface(y) + 0.004
    coat = tuple((px, py, z) for px, py in shape)
    batches["Paint"].extend(((coat[0], coat[1], coat[2]), (coat[0], coat[2], coat[3])))
    for i, edge in enumerate(exposed):
        if edge:
            fringe(corners[i], corners[(i + 1) % 4])


yardlines = (-12, 8, 18, 28, 38, 48, 58, 66)
patch(0, -1.85, 272, 0.55)
for i, y in enumerate(yardlines, 1):
    patch(0, y, 272, 0.42 if i % 2 == 0 else 0.30)
for side in (-1, 1):
    patch(side * 136, 26, 0.45, 76)
for i in range(29):
    y = -8 + 2.5 * i
    if abs(y + 1.85) >= 1 and all(abs(y - line) >= 0.9 for line in yardlines):
        for x in (-42, -26, -11, 11, 26, 42):
            patch(x, y, 1.75, 0.24)

digits = {
    "3": ("####", "...#", "...#", ".###", "...#", "...#", "####"),
    "4": ("#..#", "#..#", "#..#", "####", "...#", "...#", "...#"),
    "0": ("####", "#..#", "#..#", "#..#", "#..#", "#..#", "####"),
}
for label, y in (("30", 23), ("40", 43)):
    for x in (-22, 22):
        for digit, char in enumerate(label):
            cells = {(col, 6 - row) for row, line in enumerate(digits[char])
                     for col, mark in enumerate(line) if mark == "#"}
            for col, row in sorted(cells):
                edges = tuple((col + dx, row + dy) not in cells
                              for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0)))
                patch(x + (digit * 5 + col - 4) * 0.72, y + (row - 3) * 0.68, 0.72, 0.68, edges)

for finish, triangles in sorted(batches.items()):
    for start in range(0, len(triangles), 8000):
        vertices, faces = [], []
        for triangle in triangles[start:start + 8000]:
            faces.append(tuple(range(len(vertices), len(vertices) + 3)))
            vertices.extend(triangle)
        api.mesh(group, f"TurfBlade_{finish}_{start // 8000:02d}", vertices, faces, (0, 0, 0), finish)

api.notices(group, "blade-edge chalk, hashes and yard numbers")
