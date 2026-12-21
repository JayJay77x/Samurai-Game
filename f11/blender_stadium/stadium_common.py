import math
from pathlib import Path
import runpy
from types import SimpleNamespace
import bpy
from mathutils import Vector

NAME = "GridironStadium"
OWNER = "GridironStadiumGenerator"
STAGE_KEY = "GridironStage"
ORIGIN = (0, 220, 4000)
root = Path(bpy.path.abspath(__file__)).resolve().parent
dim = SimpleNamespace(**runpy.run_path(str(root / "stadium_dimensions.py")))
surface_detail = runpy.run_path(str(root / "stadium_surfaces.py"))["detail"]
COLORS = {
    "Concrete": ("49515B", 0.84, 0.0), "Seat": ("35465D", 0.55, 0.0),
    "Steel": ("3B495E", 0.44, 0.66), "Canopy": ("243143", 0.51, 0.54),
    "Glass": ("668DA5", 0.28, 0.45), "Gold": ("DBA735", 0.5, 0.38),
    "Lamp": ("FFF0D3", 0.38, 0.0), "TurfLight": ("486533", 0.92, 0),
    "TurfMid": ("405E30", 0.93, 0), "TurfDark": ("354F28", 0.94, 0),
    "Apron": ("293F26", 0.95, 0), "Ground": ("202921", 0.94, 0),
    "Paint": ("F7F5E9", 0.89, 0), "Post": ("F4CA23", 0.42, 0.0),
    "Pad": ("D38F26", 0.8, 0), "Binding": ("EBA635", 0.8, 0),
    "Seam": ("B9731C", 0.87, 0),
}


def scene(create=False):
    result = bpy.data.scenes.get(NAME)
    if result is None and create:
        result = bpy.data.scenes.new(NAME)
        result[OWNER] = True
        result["RobloxOrigin"] = ORIGIN
        result.unit_settings.system = "NONE"
    if result is None or not result.get(OWNER):
        raise RuntimeError("Run 01_scene_setup first; an unowned scene will not be reused.")
    return result


def stage(number, target=None):
    target = scene() if target is None else target
    name = f"Gridiron_{number:02d}" if target.name == NAME else f"{target.name}_{number:02d}"
    group = bpy.data.collections.get(name)
    if group is None:
        group = bpy.data.collections.new(name)
        group[OWNER] = True
        group[STAGE_KEY] = number
        target.collection.children.link(group)
    if (not group.get(OWNER) or group.get(STAGE_KEY) != number
            or target.collection.children.get(name) != group or group.users != 1):
        raise RuntimeError(f"{name} is unowned or shared; refusing to rebuild it.")
    for obj in list(group.objects):
        if obj.get(OWNER) and obj.get(STAGE_KEY) == number:
            if len(obj.users_collection) != 1 or any(s != target for s in obj.users_scene):
                raise RuntimeError(f"{obj.name} is shared; unlink it before rebuilding.")
    for obj in list(group.objects):
        if not obj.get(OWNER) or obj.get(STAGE_KEY) != number:
            continue
        data = obj.data
        bpy.data.objects.remove(obj, do_unlink=True)
        if data and data.users == 0 and data.get(OWNER):
            bpy.data.batch_remove((data,))
    return group


def linear(channel):
    value = channel / 255
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def node_of_type(nodes, type_id, class_id):
    return next((node for node in nodes if node.type == type_id), None) or nodes.new(class_id)


def material(key):
    name = "Gridiron_" + key
    result = bpy.data.materials.get(name)
    if result is None:
        result = bpy.data.materials.new(name)
        result[OWNER] = True
    elif not result.get(OWNER):
        raise RuntimeError(f"{name} is unowned.")
    code, rough, metal = COLORS[key]
    color = tuple(linear(int(code[i:i + 2], 16)) for i in (0, 2, 4)) + (1,)
    result.diffuse_color = color
    result.use_nodes = True
    nodes, links = result.node_tree.nodes, result.node_tree.links
    shader = node_of_type(nodes, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    output = next((node for node in nodes if node.type == "OUTPUT_MATERIAL" and node.is_active_output), None)
    if output is None:
        output = node_of_type(nodes, "OUTPUT_MATERIAL", "ShaderNodeOutputMaterial")
    # Socket identifiers are stable across UI languages.
    inputs = {socket.identifier: socket for socket in shader.inputs}
    inputs["Base Color"].default_value = color
    inputs["Roughness"].default_value = rough
    inputs["Metallic"].default_value = metal
    links.new(shader.outputs[0], output.inputs[0])
    if key == "Lamp":
        inputs["Emission Color"].default_value = color
        inputs["Emission Strength"].default_value = 3.0
    if result.get("SurfaceDetailVersion") != 1:
        surface_detail(result.node_tree, shader, key, color, rough)
        result["SurfaceDetailVersion"] = 1
    return result


def place(group, name, data, location):
    data[OWNER] = True
    obj = bpy.data.objects.new(name, data)
    obj[OWNER] = True
    obj[STAGE_KEY] = group[STAGE_KEY]
    obj.location = location
    group.objects.link(obj)
    return obj


def mesh(group, name, vertices, faces, location, finish):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    data.update()
    obj = place(group, name, data, location)
    data.materials.append(material(finish))
    return obj


def box(group, name, location, size, finish, basis=None):
    x, y, z = (v / 2 for v in size)
    points = [(-x,-y,-z), (x,-y,-z), (x,y,-z), (-x,y,-z),
              (-x,-y,z), (x,-y,z), (x,y,z), (-x,y,z)]
    faces = [(3,2,1,0), (4,5,6,7), (0,1,5,4), (1,2,6,5), (2,3,7,6), (3,0,4,7)]
    if basis is not None:
        points = [basis @ Vector(p) for p in points]
    obj = mesh(group, name, points, faces, location, finish)
    if finish in {"Concrete", "Seat", "Steel", "Canopy", "Glass", "Gold", "Lamp"}:
        bevel = obj.modifiers.new("Edge radius", "BEVEL")
        bevel.width = min(0.04, min(size) * 0.16)
        bevel.segments = 2
    return obj


def repeat(obj, count, step):
    array = obj.modifiers.new("Repeat", "ARRAY")
    array.count = count
    array.use_relative_offset = False
    array.use_constant_offset = True
    array.constant_offset_displace = step


def seat_row(group, name, location, count, basis=None):
    for part, offset, size in (
        ("Pan", (0, -0.10, 1.40), (1.52, 1.32, 0.23)),
        ("Back", (0, 0.56, 1.92), (1.52, 0.20, 1.10)),
        ("Pedestal", (0, 0.16, 0.67), (0.19, 0.54, 1.36)),
    ):
        shift = Vector(offset)
        step = Vector((dim.SEAT_PITCH, 0, 0))
        if basis is not None:
            shift, step = basis @ shift, basis @ step
        obj = box(group, f"{name}_{part}", Vector(location) + shift, size,
                  "Steel" if part == "Pedestal" else "Seat", basis)
        repeat(obj, count, step)


def bar(group, name, start, end, width, depth, finish):
    a, b = Vector(start), Vector(end)
    delta = b - a
    return box(group, name, (a + b) / 2, (width, depth, delta.length), finish,
               Vector((0, 0, 1)).rotation_difference(delta.normalized()).to_matrix())


def cylinder(group, name, start, end, radius, finish, sides=24):
    a, b = Vector(start), Vector(end)
    delta = b - a
    rot = Vector((0, 0, 1)).rotation_difference(delta.normalized())
    points = []
    for height in (-delta.length / 2, delta.length / 2):
        for i in range(sides):
            theta = math.tau * i / sides
            points.append(rot @ Vector((radius * math.cos(theta), radius * math.sin(theta), height)))
    faces = [tuple(reversed(range(sides))), tuple(range(sides, sides * 2))]
    for i in range(sides):
        j = (i + 1) % sides
        faces.append((i, j, j + sides, i + sides))
    obj = mesh(group, name, points, faces, (a + b) / 2, finish)
    for face in list(obj.data.polygons)[2:]:
        face.use_smooth = True
    return obj


def spot(group, name, location, target, watts, degrees):
    data = bpy.data.lights.new(name, "SPOT")
    data.energy, data.spot_size, data.spot_blend = watts, math.radians(degrees), 0.55
    data.color = (1.0, 0.87, 0.72)
    obj = place(group, name, data, location)
    obj.rotation_euler = (Vector(target) - Vector(location)).to_track_quat("-Z", "Y").to_euler()


def notices(group, label):
    print(f"[Gridiron] {label}: {len(group.objects)} objects in {group.name}")
