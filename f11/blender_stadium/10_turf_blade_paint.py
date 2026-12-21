from collections import defaultdict
from math import ceil, hypot
from pathlib import Path
from random import Random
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

scene = api.scene()
dim = api.dim
field = scene.collection.children.get("Gridiron_05")
band = field.objects.get("TurfBand_01") if field else None
if band is None or abs(band.location.y + (dim.FIELD_LENGTH - dim.STRIPE_DEPTH) / 2) > 0.001:
    raise RuntimeError("Run the updated stage 05 before applying blade paint.")
group = api.stage(10)
rng = Random(2510)
batches = defaultdict(list)


def grass(x, y):
    if abs(y) >= dim.FIELD_LENGTH / 2 or abs(x) >= dim.FIELD_WIDTH / 2:
        return "Apron"
    band = int((y + dim.FIELD_LENGTH / 2) / dim.STRIPE_DEPTH)
    return "TurfLight" if band % 2 else "TurfDark"


def blade(x, y, dx, dy, paint):
    z = 0.0
    width = rng.uniform(0.009, 0.025)
    h = rng.uniform(0.022, 0.074)
    lean = rng.uniform(0.015, 0.064)
    side = lean * rng.uniform(-0.55, 0.55)
    left = (x - dy * width, y + dx * width, z - 0.003)
    right = (x + dy * width, y - dx * width, z - 0.003)
    tip = (x + dx * lean - dy * side, y + dy * lean + dx * side, z + h)
    root = grass(x, y)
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
    z = 0.004
    coat = tuple((px, py, z) for px, py in shape)
    batches["Paint"].extend(((coat[0], coat[1], coat[2]), (coat[0], coat[2], coat[3])))
    for i, edge in enumerate(exposed):
        if edge:
            fringe(corners[i], corners[(i + 1) % 4])


half_width = dim.FIELD_WIDTH / 2
half_length = dim.FIELD_LENGTH / 2
for y in range(-int(dim.GOAL_Y), int(dim.GOAL_Y) + 1, 15):
    patch(0, y, dim.FIELD_WIDTH - 2 * dim.LINE, dim.GOAL_LINE if abs(y) == dim.GOAL_Y else dim.LINE,
          (True, False, True, False))
for side in (-1, 1):
    patch(side * (half_width - dim.LINE / 2), 0, dim.LINE, dim.FIELD_LENGTH)
    patch(0, side * (half_length - dim.LINE / 2), dim.FIELD_WIDTH - 2 * dim.LINE, dim.LINE,
          (True, False, True, False))
for y in range(-int(dim.GOAL_Y) + 3, int(dim.GOAL_Y), 3):
    if y % 15:
        for x in (-half_width + 2, -dim.HASH_X, dim.HASH_X, half_width - 2):
            patch(x, y, 2, dim.LINE)

digits = {
    "3": ("####", "...#", "...#", ".###", "...#", "...#", "####"),
    "4": ("#..#", "#..#", "#..#", "####", "...#", "...#", "...#"),
    "0": ("####", "#..#", "#..#", "#..#", "#..#", "#..#", "####"),
    "1": (".##.", "..#.", "..#.", "..#.", "..#.", "..#.", ".###"),
    "2": ("####", "...#", "...#", "####", "#...", "#...", "####"),
    "5": ("####", "#...", "#...", "####", "...#", "...#", "####"),
}
cell_h = dim.NUMBER_HEIGHT / 7
cell_w = 0.75
for y in range(-120, 121, 30):
    label = str(int((dim.GOAL_Y - abs(y)) / 3))
    for side in (-1, 1):
        x = side * (half_width - dim.NUMBER_TOP_INSET + dim.NUMBER_HEIGHT / 2)
        for digit, char in enumerate(label):
            cells = {(col, 6 - row) for row, line in enumerate(digits[char])
                     for col, mark in enumerate(line) if mark == "#"}
            for col, row in sorted(cells):
                edges = tuple((col + side * edge_y, row - side * edge_x) not in cells
                              for edge_x, edge_y in ((0, -1), (1, 0), (0, 1), (-1, 0)))
                patch(x - side * (row - 3) * cell_h, y + side * (digit * 5 + col - 4) * cell_w,
                      cell_h, cell_w, edges)

for finish, triangles in sorted(batches.items()):
    for start in range(0, len(triangles), 8000):
        vertices, faces = [], []
        for triangle in triangles[start:start + 8000]:
            faces.append(tuple(range(len(vertices), len(vertices) + 3)))
            vertices.extend(triangle)
        api.mesh(group, f"TurfBlade_{finish}_{start // 8000:02d}", vertices, faces, (0, 0, 0), finish)

api.notices(group, "blade-edge chalk, hashes and yard numbers")
