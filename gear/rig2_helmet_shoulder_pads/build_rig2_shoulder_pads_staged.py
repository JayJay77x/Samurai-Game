"""Gridiron Rig 2 shoulder pads — run in Blender 5.2's Text Editor.

Run Script starts the six-stage build. To rerun a single stage or export from
the Python Console, use:

    import bpy
    pads = bpy.app.driver_namespace["gridiron_rig2_shoulder_pads"]
    pads["stage_4_piping_stitching"]()
    pads["export_shoulder_pads"]("~/GridironExports")

Keep a 3D Viewport visible alongside the Text Editor. Frame the rig (or the
torso origin if there is no rig); the script leaves your view untouched.
Use Material Preview to see the perforations and clearcoat. FBX preserves the
geometry and material slots, not the procedural Blender shader networks.
"""

import re
from math import cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Matrix, Vector


COLLECTION = "Gridiron_ShoulderPads_Rig2"
NAMESPACE = "gridiron_rig2_shoulder_pads"
OWNED = "gridiron_pad_stage"
TRIANGLE_LIMIT = 20_000
RIG2_FIT = {
    "scale_mode": "meters",
    "unit_scale": 0.28,
    "height_studs": 5.3,
    "torso_origin": (0.0, 0.0, 0.0),
    "UpperTorso": ((1.572, 1.904, 0.961), (0.0, 0.0, 0.0)),
    "LeftUpperArm": ((0.493, 1.176, 0.678), (-1.033, 0.194, 0.055)),
    "RightUpperArm": ((0.493, 1.176, 0.678), (1.033, 0.194, 0.055)),
}
ROLES = {
    "Head": ("head",),
    "UpperTorso": ("uppertorso", "torso"),
    "LeftUpperArm": ("leftupperarm",),
    "RightUpperArm": ("rightupperarm",),
}


def rig_name(name):
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\.\d{3}$", "", name.lower()))


def bounds(points, origin, axes):
    columns = tuple(tuple((point - origin).dot(axis) for point in points) for axis in axes)
    limits = tuple((min(column), max(column)) for column in columns)
    return tuple((lo + hi) / 2 for lo, hi in limits), tuple(hi - lo for lo, hi in limits)


def weighted_points(meshes, armature):
    role_for = {name: role for role, aliases in ROLES.items() for name in aliases}
    points = {}
    for mesh in meshes:
        if not any(mod.type == "ARMATURE" and mod.object == armature for mod in mesh.modifiers):
            continue
        groups = {group.index: role_for[rig_name(group.name)] for group in mesh.vertex_groups
                  if rig_name(group.name) in role_for}
        if not groups:
            continue
        for vertex in mesh.data.vertices:
            group = max(vertex.groups, key=lambda item: item.weight, default=None)
            if group and group.weight > 0 and group.group in groups:
                points.setdefault(groups[group.group], []).append(mesh.matrix_world @ vertex.co)
    return {role: coords for role, coords in points.items() if len(coords) >= 4}


def scene_fit(scene):
    axes = tuple(Vector(axis) for axis in ((1, 0, 0), (0, 1, 0), (0, 0, 1)))
    zero = Vector((0, 0, 0))
    meshes = [obj for obj in scene.objects if obj.type == "MESH"]
    groups = []
    for obj in scene.objects:
        if rig_name(obj.name) != "footballplayerrig2":
            continue
        if obj.type == "ARMATURE":
            children = set(obj.children_recursive)
            groups.append(([mesh for mesh in meshes if mesh in children or any(
                mod.type == "ARMATURE" and mod.object == obj for mod in mesh.modifiers
            )], obj))
        else:
            groups.append((list(obj.children_recursive), None))
    groups.extend((list(col.all_objects), None) for col in bpy.data.collections
                  if rig_name(col.name) == "footballplayerrig2")
    groups.append((meshes, None))
    for group, armature in groups:
        parts = {}
        for role, aliases in ROLES.items():
            for alias in aliases:
                matches = [obj for obj in group if obj.type == "MESH" and rig_name(obj.name) == alias]
                if len(matches) == 1:
                    parts[role] = matches[0]
                    break
        points = {role: [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
                  for role, obj in parts.items()}
        if armature:
            points = weighted_points(group, armature) | points
        torso = parts.get("UpperTorso", armature)
        if torso is None or "UpperTorso" not in points:
            continue
        centers = {role: Vector(bounds(coords, zero, axes)[0]) for role, coords in points.items()}
        origin = centers["UpperTorso"]
        basis = torso.matrix_world.to_3x3()
        z = centers["Head"] - origin if "Head" in centers else basis @ axes[2]
        if z.length < 1e-6:
            continue
        z.normalize()
        x = basis @ axes[0]
        if {"LeftUpperArm", "RightUpperArm"} <= centers.keys():
            across = centers["RightUpperArm"] - centers["LeftUpperArm"]
            if across.dot(x) < 0:
                across.negate()
            x = across
        x -= z * x.dot(z)
        if x.length < 1e-6:
            continue
        x.normalize()
        y = z.cross(x)
        if y.dot(basis @ axes[1]) < 0:
            x, y = -x, -y
        measured = {role: bounds(coords, origin, (x, y, z)) for role, coords in points.items()}
        if min(measured["UpperTorso"][1]) > 1e-6:
            return origin, Matrix((x, y, z)).transposed().to_quaternion(), measured
    return None


def fit_scene(scene, auto_fit):
    if auto_fit and (result := scene_fit(scene)):
        print("[Gridiron] Pads fit: scene UpperTorso / UpperArm bounds")
        return result
    mode = RIG2_FIT["scale_mode"]
    if mode not in {"meters", "studs"}:
        raise ValueError("Rig 2 scale mode must be 'meters' or 'studs'")
    scale = (RIG2_FIT["unit_scale"] if mode == "meters" else 1) * RIG2_FIT["height_studs"] / 5.3
    if scale <= 0:
        raise ValueError("Rig 2 fit scale must be positive")
    measured = {role: tuple(tuple(scale * value[i] for i in (0, 2, 1)) for value in (center, size))
                for role in ("UpperTorso", "LeftUpperArm", "RightUpperArm")
                for size, center in (RIG2_FIT[role],)}
    print(f"[Gridiron] Pads fit: Studio anchors ({scale:g} scene units per stud)")
    return Vector(RIG2_FIT["torso_origin"]), Matrix.Identity(3).to_quaternion(), measured


def material(label, color, roughness, *, metallic=0, coat=0, texture=None):
    name = "Gridiron R2 Pads | " + label
    existing = bpy.data.materials.get(name)
    if existing:
        return existing
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.metallic = metallic
    mat.roughness = roughness
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Coat Weight"].default_value = coat
    bsdf.inputs["Coat Roughness"].default_value = 0.16
    if texture:
        coords = nodes.new("ShaderNodeTexCoord")
        bump = nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = 0.27 if texture == "mesh" else 0.13
        bump.inputs["Distance"].default_value = 0.0008
        if texture == "mesh":
            cell = nodes.new("ShaderNodeTexVoronoi")
            cell.inputs["Scale"].default_value = 510
            cell.inputs["Randomness"].default_value = 0.16
            links.new(coords.outputs["Object"], cell.inputs["Vector"])
            ramp = nodes.new("ShaderNodeValToRGB")
            ramp.color_ramp.elements[0].position = 0.20
            ramp.color_ramp.elements[0].color = (0.001, 0.001, 0.001, 1)
            ramp.color_ramp.elements[1].position = 0.32
            ramp.color_ramp.elements[1].color = (*color, 1)
            links.new(cell.outputs["Distance"], ramp.inputs["Fac"])
            links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
            links.new(ramp.outputs["Color"], bump.inputs["Height"])
            bump.inputs["Distance"].default_value = 0.003
        elif texture == "web":
            wave = nodes.new("ShaderNodeTexWave")
            wave.bands_direction = "Z"
            wave.inputs["Scale"].default_value = 150
            links.new(coords.outputs["Object"], wave.inputs["Vector"])
            links.new(wave.outputs["Color"], bump.inputs["Height"])
        else:
            grain = nodes.new("ShaderNodeTexNoise")
            grain.inputs["Scale"].default_value = 800
            links.new(coords.outputs["Object"], grain.inputs["Vector"])
            links.new(grain.outputs["Fac"], bump.inputs["Height"])
        links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def palette():
    return {
        "shell": material("Black polycarbonate", (0.014, 0.015, 0.017), 0.23, coat=0.57),
        "lower": material("Smoked polycarbonate", (0.025, 0.026, 0.029), 0.28, coat=0.39),
        "foam": material("Closed-cell collar foam", (0.024, 0.025, 0.027), 0.76, texture="grain"),
        "mesh": material("Perforated spacer mesh", (0.041, 0.041, 0.044), 0.81, texture="mesh"),
        "web": material("Black elastic webbing", (0.018, 0.018, 0.020), 0.81, texture="web"),
        "piping": material("Ivory binding", (0.84, 0.83, 0.77), 0.45, texture="grain"),
        "stitch": material("Light gray thread", (0.56, 0.55, 0.51), 0.72),
        "chrome": material("Polished nickel", (0.64, 0.66, 0.69), 0.24, metallic=0.92),
        "vent": material("Recessed vent grille", (0.007, 0.008, 0.009), 0.72),
        "mark": material("Gridiron silver ink", (0.84, 0.86, 0.88), 0.37, metallic=0.22),
    }


def smoothstep(lo, hi, value):
    t = max(0, min(1, (value - lo) / (hi - lo)))
    return t * t * (3 - 2 * t)


def rounded_box(angle, power):
    return tuple((1 if v >= 0 else -1) * abs(v)**power for v in (cos(angle), sin(angle)))


class Profile:
    def __init__(self, side, measured):
        self.side = side
        torso = measured["UpperTorso"][1]
        options = [value for role, value in measured.items()
                   if role.endswith("UpperArm") and value[0][0] * side > 0]
        if options:
            (x, y, z), (width, depth, height) = options[0]
            self.pivot = max(1.02, 2 * abs(x) / torso[0])
            self.arm_outer = self.pivot + width / torso[0]
            self.arm_inner = max(0.60, self.pivot - width / torso[0])
            self.arm_top = (2 * z + height) / torso[2]
            self.cap_y = 2 * y / torso[1]
            self.arm_depth = depth / torso[1]
            self.cap_depth = max(0.71, depth / torso[1] + 0.13)
        else:
            self.pivot, self.arm_outer, self.arm_inner = 1.31, 1.63, 1.00
            self.arm_top, self.cap_y, self.cap_depth = 0.82, 0.11, 0.83
            self.arm_depth = 0.71
        self.shoulder = max(1.09, self.arm_top + 0.26)

    def arch(self, u, v, *, liner=False):
        t = 2 * u - 1
        a = abs(t)
        front = t < 0
        roll = smoothstep(0.05, 0.63, a)
        inner = 0.43 * (1 - roll) + 0.075 * roll
        tuck = smoothstep(0.10, 0.48, a)
        outer = ((self.pivot - 0.04) * (1 - tuck)
                 + (min(0.88, self.arm_inner - 0.15) + 0.06 * smoothstep(0.78, 0.94, a)) * tuck)
        round_end = smoothstep(0.89, 1.0, a)
        x = inner + (outer - inner) * v + 0.090 * round_end * (1 - 2 * v)**3
        y = sin(t * 1.55) * (1.24 - 0.13 * v**2 + 0.045 * (not front))
        shoulder = self.shoulder + 0.09 * (1 - v) + 0.045 * sin(pi * v)
        z = shoulder - (1.88 if front else 1.69) * a**1.64
        z -= 0.14 * v * smoothstep(0.14, 0.42, a) * (1 - smoothstep(0.72, 0.93, a))
        z += 0.11 * round_end * (2 * v - 1)**4
        if liner:
            x += (v - 0.48) * (0.075 + 0.065 * roll)
            y *= 0.953
            if front:
                y += (0.12 * smoothstep(0.037, 0.066, u) * (1 - smoothstep(0.165, 0.195, u))
                      * smoothstep(0.25, 0.34, v) * (1 - smoothstep(0.66, 0.75, v)))
            z -= 0.104
        elif front:
            pocket = (smoothstep(0.074, 0.091, u) * (1 - smoothstep(0.145, 0.165, u))
                      * smoothstep(0.29, 0.35, v) * (1 - smoothstep(0.65, 0.71, v)))
            y += 0.105 * pocket
        if x >= self.arm_inner - 0.045 and abs(y - self.cap_y) < self.arm_depth + 0.09:
            clearance = (smoothstep(self.arm_inner - 0.045, self.arm_inner + 0.015, x)
                         * (1 - smoothstep(self.arm_depth + 0.025, self.arm_depth + 0.09,
                                           abs(y - self.cap_y))))
            z += max(0, self.arm_top + (0.13 if liner else 0.18) - z) * clearance
        return (self.side * x, y, z)

    def cap(self, r, angle, *, lower=False, liner=False):
        dx, dy = rounded_box(angle, 0.89 if lower else 0.81)
        root = self.pivot - (0.22 if lower else 0.43)
        tip = self.arm_outer + (0.48 if lower else 0.31)
        half_width = (tip - root) / 2
        x = (root + tip) / 2 + half_width * r * dx
        y = self.cap_y + (self.cap_depth + (0.035 if lower else 0.10)) * r * dy * (1 - 0.17 * r * dx)
        safe = self.arm_top + (0.105 if lower else 0.20)
        drape = smoothstep(self.arm_outer + 0.06, tip, x)
        crown = self.shoulder + (0.16 if lower else 0.33)
        floor = safe - (0.48 if lower else 0.34) * drape
        dome = crown - 0.24 * r**2 - 0.14 * r**6 - 0.10 * r * dx - 0.26 * drape
        z = max(floor, dome) + 0.025 * max(0, 1 - abs(floor - dome) / 0.10)**2
        if liner:
            z -= 0.060
            y += 0.020 * r * dy
            x += 0.015 * r * dx
        return (self.side * x, y, z)


class Pads:
    def __init__(self, collection, root, stage, measured):
        self.collection = collection
        self.root = root
        self.stage = stage
        self.scale = tuple(value / 2 for value in measured["UpperTorso"][1])
        self.mats = palette()
        self.sides = [(side, Profile(sign, measured)) for side, sign in (("Left", -1), ("Right", 1))]

    def point(self, co):
        return Vector(tuple(a * b for a, b in zip(co, self.scale)))

    def link(self, name, data, finish):
        obj = bpy.data.objects.new(name, data)
        self.collection.objects.link(obj)
        obj.parent = self.root
        obj[OWNED] = self.stage
        data.materials.append(self.mats[finish])
        return obj

    def mesh(self, name, verts, faces, finish):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata([self.point(co) for co in verts], [], faces)
        for face in mesh.polygons:
            face.use_smooth = True
        mesh.update()
        return self.link(name, mesh, finish)

    def wall(self, obj, thickness):
        wall = obj.modifiers.new("Molded wall", "SOLIDIFY")
        wall.thickness = thickness * min(self.scale)
        wall.offset = 0
        bevel = obj.modifiers.new("Rounded lip", "BEVEL")
        bevel.width = wall.thickness * 0.32
        bevel.segments = 2
        bevel.limit_method = "ANGLE"

    def panel(self, name, shape, rows, cols, finish, thickness, *, flip=False):
        verts = [shape(i / rows, j / cols) for i in range(rows + 1) for j in range(cols + 1)]
        stride = cols + 1
        faces = [(k, k + stride, k + stride + 1, k + 1)
                 for i in range(rows) for j in range(cols) for k in (i * stride + j,)]
        self.wall(self.mesh(name, verts, [face[::-1] for face in faces] if flip else faces,
                            finish), thickness)

    def dome(self, name, shape, finish, thickness, *, flip=False, rings=12, sectors=64):
        verts = [shape(0, 0)] + [shape(r / rings, a * tau / sectors)
                                  for r in range(1, rings + 1) for a in range(sectors)]
        faces = []
        for a in range(sectors):
            b = (a + 1) % sectors
            faces.append((0, 1 + a, 1 + b))
            for r in range(rings - 1):
                k = 1 + r * sectors
                faces.append((k + a, k + a + sectors, k + b + sectors, k + b))
        self.wall(self.mesh(name, verts, [face[::-1] for face in faces] if flip else faces,
                            finish), thickness)

    def tubes(self, name, paths, radius, finish, *, loop=False, sides=8):
        verts, faces = [], []
        for coords in paths:
            points = [Vector(co) for co in coords]
            count, base = len(points), len(verts)
            previous = None
            for i, point in enumerate(points):
                before = points[(i - 1) % count] if loop or i else point
                after = points[(i + 1) % count] if loop or i < count - 1 else point
                tangent = (after - before).normalized()
                axis = previous
                if axis is None or abs(axis.dot(tangent)) > 0.99:
                    axis = Vector((0, 0, 1)) if abs(tangent.z) < 0.90 else Vector((0, 1, 0))
                axis = (axis - tangent * axis.dot(tangent)).normalized()
                previous = axis
                across = tangent.cross(axis)
                verts.extend(point + radius * (axis * cos(a * tau / sides) + across * sin(a * tau / sides))
                             for a in range(sides))
            for i in range(count if loop else count - 1):
                k, n = base + i * sides, base + ((i + 1) % count) * sides
                faces.extend((k + j, k + (j + 1) % sides, n + (j + 1) % sides, n + j)
                             for j in range(sides))
            if not loop:
                faces.extend((tuple(base + i for i in reversed(range(sides))),
                              tuple(base + (count - 1) * sides + i for i in range(sides))))
        return self.mesh(name, verts, faces, finish)

    def ribbon(self, name, points, width, finish="web"):
        verts = [(x, y, z + sign * width / 2) for x, y, z in points for sign in (-1, 1)]
        faces = [(i, i + 2, i + 3, i + 1) for i in range(0, len(verts) - 2, 2)]
        self.wall(self.mesh(name, verts, faces, finish), 0.036)

    def mark(self, name, text, center, normal, horizontal, width, *, skew=0):
        font = bpy.data.curves.new(name, "FONT")
        font.body = text
        font.align_x = "CENTER"
        font.align_y = "CENTER"
        font.space_character = 1.10
        font.shear = skew
        font.extrude = 0.007
        font.bevel_depth = 0.002
        font.resolution_u = 8
        font.bevel_resolution = 1
        obj = self.link(name, font, "mark")
        eye = normal.normalized()
        right = self.point(horizontal)
        right = (right - eye * right.dot(eye)).normalized()
        up = eye.cross(right)
        obj.location = self.point(center)
        obj.rotation_euler = Matrix((right, up, eye)).transposed().to_euler()
        bpy.context.view_layer.update()
        # Measure text in its own plane, not the rotated world bounding box.
        xs = [corner[0] for corner in obj.bound_box]
        obj.scale = (width * self.scale[0] / (max(xs) - min(xs)),) * 3
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph), depsgraph=depsgraph)
        transform = obj.matrix_basis.copy()
        remove_object(obj)
        result = bpy.data.objects.new(name, mesh)
        self.collection.objects.link(result)
        result.parent = self.root
        result.matrix_basis = transform
        result[OWNED] = self.stage


def shift(point, *, x=0, y=0, z=0):
    return (point[0] + x, point[1] + y, point[2] + z)


def spline(knots, steps=8):
    points = [Vector(co) for co in knots]
    result = []
    for i, (b, c) in enumerate(zip(points, points[1:])):
        a, d = points[max(0, i - 1)], points[min(i + 2, len(points) - 1)]
        for j in range(steps):
            t = j / steps
            result.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t*t
                                 + (3 * b - a - 3 * c + d) * t*t*t))
    return result + [points[-1]]


def arch_edge(profile):
    return ([profile.arch(i / 72, 0, liner=True) for i in range(72)]
            + [profile.arch(1, i / 20, liner=True) for i in range(20)]
            + [profile.arch(1 - i / 72, 1, liner=True) for i in range(72)]
            + [profile.arch(0, 1 - i / 20, liner=True) for i in range(20)])


def build_arches(pads):
    for side, profile in pads.sides:
        pads.panel(side + " molded chest and back arch", profile.arch, 80, 28, "shell", 0.078,
                   flip=profile.side > 0)

        def grille(u, v):
            return shift(profile.arch(0.100 + 0.038 * u, 0.373 + 0.254 * v), y=-0.012)

        pads.panel(side + " inset vent bed", grille, 8, 12, "vent", 0.014, flip=profile.side > 0)
        slots = [[grille(t, 0.13), grille(t, 0.87)] for t in (0.18, 0.40, 0.60, 0.82)]
        pads.tubes(side + " recessed louver ribs", [[shift(p, y=-0.016) for p in row]
                                                   for row in slots], 0.007, "lower")


def build_collar_foam(pads):
    for side, profile in pads.sides:
        pads.panel(side + " curved perforated torso cushion", lambda u, v: profile.arch(u, v, liner=True),
                   64, 22, "mesh", 0.12, flip=profile.side > 0)
        neck = [shift(profile.arch(0.265 + 0.47 * i / 84, 0), x=-profile.side * 0.024, z=0.023)
                for i in range(85)]
        pads.tubes(side + " rolled neck bolster", [neck], 0.122, "foam", sides=16)


def cap_layers():
    return (("crown shoulder cap", False, "shell"), ("deltoid epaulet", True, "lower"))


def build_caps(pads):
    for side, profile in pads.sides:
        for layer, lower, finish in cap_layers():
            label = f"{side} {layer}"
            pads.dome(label, lambda r, a: profile.cap(r, a, lower=lower),
                      finish, 0.073, flip=profile.side < 0)
            pads.dome(label + " perforated cushion", lambda r, a: profile.cap(r, a, lower=lower, liner=True),
                      "mesh", 0.10, flip=profile.side < 0)


def build_piping_stitching(pads):
    for side, profile in pads.sides:
        pads.tubes(side + " torso binding", [arch_edge(profile)], 0.030, "piping", loop=True, sides=10)
        for layer, lower, _ in cap_layers():
            label = f"{side} {layer}"
            rim = [profile.cap(1, a * tau / 96, lower=lower, liner=True) for a in range(96)]
            pads.tubes(label + " rolled ivory binding", [rim], 0.047, "piping", loop=True, sides=12)
            stitch = [[shift(profile.cap(0.944, (i + t) * tau / 92, lower=lower), z=0.021)
                       for t in (0.15, 0.70)] for i in range(92)]
            pads.tubes(label + " inset stitches", stitch, 0.007, "stitch", sides=6)


def fastener(pads, name, center, normal, radius, *, finish="chrome", eyelet=False):
    n = Vector(normal).normalized()
    seeding_axis = Vector((1, 0, 0))
    u = (seeding_axis - n * n.dot(seeding_axis)).normalized()
    v = n.cross(u)
    point = Vector(center)
    if not eyelet:
        pads.dome(name, lambda r, a: point + radius * r * (u * cos(a) + v * sin(a))
                  + n * (0.016 + 0.025 * (1 - r*r)), finish, 0.022, rings=4, sectors=24)
        return
    ring = [point + radius * (u * cos(i * tau / 24) + v * sin(i * tau / 24)) for i in range(24)]
    pads.tubes(name, [ring], 0.011, finish, loop=True)
    pads.dome(name + " dark bore", lambda r, a: point - 0.004 * n
              + radius * 0.84 * r * (u * cos(a) + v * sin(a)), "vent", 0.010, rings=2, sectors=20)


def build_straps_buckles(pads):
    for index, u in enumerate((0.063, 0.174), 1):
        left, right = (profile.arch(u, 0.27) for _, profile in pads.sides)
        points = [shift(left, y=-0.040), (left[0] * 0.48, min(left[1], right[1]) - 0.088, left[2]),
                  (right[0] * 0.48, min(left[1], right[1]) - 0.088, right[2]), shift(right, y=-0.040)]
        pads.ribbon(f"Sternum elastic bridge {index}", spline(points), 0.174)

    for side, profile in pads.sides:
        s = profile.side
        front = profile.arch(0.037, 0.24)
        back = profile.arch(0.965, 0.43)
        z = min(front[2], back[2]) + 0.095
        strap = [(front[0], front[1] - 0.072, z + 0.060), (s * 0.60, -1.245, z + 0.035),
                 (s * 0.88, -1.145, z), (s * 0.997, -0.82, z - 0.016),
                 (s * 1.015, -0.16, z - 0.016), (s * 0.998, 0.70, z + 0.032),
                 (s * 0.81, 1.12, z + 0.070), (back[0], back[1] + 0.059, z + 0.105)]
        path = spline(strap, steps=16)
        pads.ribbon(side + " wraparound belly webbing", path, 0.225)
        center = path[22] + Vector((0, -0.040, 0))
        along, up = (path[23] - path[21]).normalized(), Vector((0, 0, 1))
        frame = [center + along * (0.117 * dx) + up * (0.140 * dz)
                 for i in range(48) for dx, dz in (rounded_box(i * tau / 48, 0.28),)]
        pads.tubes(side + " belly buckle frame", [frame], 0.024, "chrome", loop=True, sides=10)
        pads.tubes(side + " buckle keeper and tongue",
                   [[center - up * 0.14, center + up * 0.14], [center, center + along * 0.12]],
                   0.014, "chrome")
        for i, sample in enumerate((4, 8, 12), 1):
            fastener(pads, f"{side} belly eyelet {i}", shift(path[sample], y=-0.028), (0, -1, 0), 0.037,
                     eyelet=True)
        for i, (u, v) in enumerate(((0.062, 0.31), (0.176, 0.29), (0.224, 0.84), (0.91, 0.80)), 1):
            back_rivet = u > 0.5
            fastener(pads, f"{side} plate rivet {i}", shift(profile.arch(u, v), y=0.013 if back_rivet else -0.013),
                     (0, 1 if back_rivet else -1, 0.18), 0.043)
        for i, angle in enumerate((-0.80, 1.18), 1):
            fastener(pads, f"{side} epaulet rivet {i}", shift(profile.cap(0.84, angle, lower=True), z=0.014),
                     (0, 0.20 if angle > 0 else -0.20, 1), 0.038)


def surface_normal(pads, shape, u, v, outward):
    a = pads.point(shape(u + 0.001, v)) - pads.point(shape(u - 0.001, v))
    b = pads.point(shape(u, v + 0.001)) - pads.point(shape(u, v - 0.001))
    normal = a.cross(b).normalized()
    return normal if normal.dot(Vector(outward)) > 0 else -normal


def build_branding(pads):
    for side, profile in pads.sides:
        r, angle = 0.52, -pi / 2
        normal = surface_normal(pads, profile.cap, r, angle, (0, 0, 1))
        pads.mark(side + " GD shoulder insignia", "GD", shift(profile.cap(r, angle), z=0.028),
                  normal, (1, 0, 0), 0.27, skew=0.24)
    profile = pads.sides[1][1]
    u, v = 0.218, 0.49
    normal = surface_normal(pads, profile.arch, u, v, (0, -1, 0))
    pads.mark("GRIDIRON chest wordmark", "GRIDIRON", shift(profile.arch(u, v), y=-0.033),
              normal, (1, 0, 0), 0.43, skew=0.18)


def remove_object(obj):
    data = obj.data
    bpy.data.objects.remove(obj, do_unlink=True)
    if data is not None and data.users == 0:
        if isinstance(data, bpy.types.Mesh):
            bpy.data.meshes.remove(data)
        elif isinstance(data, bpy.types.Curve):
            bpy.data.curves.remove(data)


def remove_stage(collection, number):
    for obj in list(collection.objects):
        stage = obj.get(OWNED)
        if isinstance(stage, int) and stage > 0 and (number is None or stage == number):
            if len(obj.users_collection) == 1:
                remove_object(obj)
            else:
                collection.objects.unlink(obj)


def owned_collection(scene, *, create):
    collection = bpy.data.collections.get(COLLECTION)
    if collection is None:
        if not create:
            raise RuntimeError("Build the shoulder pads before exporting them")
        collection = bpy.data.collections.new(COLLECTION)
        collection[OWNED] = True
        scene.collection.children.link(collection)
    elif not collection.get(OWNED) or scene.collection.children.get(COLLECTION) != collection:
        raise RuntimeError(f"{COLLECTION} exists outside this builder's active scene")
    return collection


def prepare(scene, auto_fit, *, rebuild=False):
    collection = owned_collection(scene, create=True)
    root = next((obj for obj in collection.objects if obj.get(OWNED) == 0), None)
    if root is None:
        root = bpy.data.objects.new("Gridiron Rig 2 pads fit origin", None)
        root.empty_display_size = 0.035
        root.empty_display_type = "PLAIN_AXES"
        collection.objects.link(root)
        root[OWNED] = 0
        rebuild = True
    if rebuild:
        bpy.context.view_layer.update()
        origin, rotation, measured = fit_scene(scene, auto_fit)
        root.location = origin
        root.rotation_mode = "QUATERNION"
        root.rotation_quaternion = rotation
        for role, (center, size) in measured.items():
            root[role] = (*center, *size)
        for role in ROLES:
            if role not in measured and role in root:
                del root[role]
        remove_stage(collection, None)
    measured = {role: (tuple(root[role][:3]), tuple(root[role][3:])) for role in ROLES if role in root}
    return collection, root, measured


def require_object_mode():
    if bpy.context.mode != "OBJECT":
        raise RuntimeError("Switch to Object Mode before building or exporting shoulder pads")


def redraw():
    for window in bpy.context.window_manager.windows:
        for area in window.screen.areas:
            if area.type == "VIEW_3D":
                area.tag_redraw()
    if not bpy.app.background and bpy.context.window and bpy.context.screen:
        if bpy.ops.wm.redraw_timer.poll():
            try:
                bpy.ops.wm.redraw_timer(type="DRAW_WIN_SWAP", iterations=1)
            except RuntimeError:
                pass


def stage(number, build, auto_fit):
    require_object_mode()
    collection, root, measured = prepare(bpy.context.scene, auto_fit)
    remove_stage(collection, number)
    build(Pads(collection, root, number, measured))
    bpy.context.view_layer.update()
    print(f"[Gridiron] Pads {number}/6: {build.__name__.removeprefix('build_').replace('_', ' ')}")
    redraw()
    return collection


def stage_1_arches(auto_fit=True):
    return stage(1, build_arches, auto_fit)


def stage_2_collar_foam(auto_fit=True):
    return stage(2, build_collar_foam, auto_fit)


def stage_3_caps(auto_fit=True):
    return stage(3, build_caps, auto_fit)


def stage_4_piping_stitching(auto_fit=True):
    return stage(4, build_piping_stitching, auto_fit)


def stage_5_straps_buckles(auto_fit=True):
    return stage(5, build_straps_buckles, auto_fit)


def stage_6_branding_materials(auto_fit=True):
    return stage(6, build_branding, auto_fit)


STAGES = (stage_1_arches, stage_2_collar_foam, stage_3_caps, stage_4_piping_stitching,
          stage_5_straps_buckles, stage_6_branding_materials)


def pad_meshes(collection):
    return [obj for obj in collection.objects if obj.type == "MESH" and obj.get(OWNED, 0) > 0]


def triangle_counts(collection):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    counts = {}
    for obj in pad_meshes(collection):
        evaluated = obj.evaluated_get(depsgraph)
        mesh = evaluated.to_mesh()
        try:
            mesh.calc_loop_triangles()
            counts[obj.name] = len(mesh.loop_triangles)
        finally:
            evaluated.to_mesh_clear()
    return counts


def check_budget(collection):
    counts = triangle_counts(collection)
    if not counts:
        raise RuntimeError("There are no shoulder pad meshes to check")
    if too_large := {name: n for name, n in counts.items() if n >= TRIANGLE_LIMIT}:
        raise RuntimeError(f"Shoulder pad meshes exceed the per-mesh budget: {too_large}")
    name = max(counts, key=counts.get)
    print(f"[Gridiron] Pads: {len(counts)} meshes, {sum(counts.values()):,} triangles total; "
          f"largest is {name} at {counts[name]:,} triangles")
    return counts


def run_all_stages(delay=0.85, *, auto_fit=True):
    """Start the build; positive delay uses non-blocking Blender UI timers."""
    require_object_mode()
    if delay < 0:
        raise ValueError("Stage delay cannot be negative")
    state = bpy.app.driver_namespace
    scene = bpy.context.scene
    window = bpy.context.window
    key = NAMESPACE + "_timer"
    if (previous := state.pop(key, None)) and bpy.app.timers.is_registered(previous):
        bpy.app.timers.unregister(previous)
    collection, _, _ = prepare(scene, auto_fit, rebuild=True)
    stages = iter(STAGES)
    if not delay or not window or bpy.app.background:
        for build in stages:
            build(auto_fit)
        check_budget(collection)
        return collection

    def advance():
        if window not in bpy.context.window_manager.windows or window.scene != scene:
            state.pop(key, None)
            print("[Gridiron] Pads build stopped because the active scene changed")
            return None
        try:
            with bpy.context.temp_override(window=window):
                if (build := next(stages, None)) is not None:
                    build(auto_fit)
                    return delay
                check_budget(collection)
        except Exception:
            state.pop(key, None)
            raise
        state.pop(key, None)
        return None

    state[key] = advance
    bpy.app.timers.register(advance, first_interval=0)
    return collection


def export_shoulder_pads(directory):
    """Export only generated pad meshes; modifiers are evaluated in the FBX."""
    require_object_mode()
    collection = owned_collection(bpy.context.scene, create=False)
    pending = bpy.app.driver_namespace.get(NAMESPACE + "_timer")
    if pending and bpy.app.timers.is_registered(pending):
        raise RuntimeError("Wait for all shoulder pad stages before exporting")
    meshes = pad_meshes(collection)
    layer = bpy.context.view_layer
    if any(not obj.visible_get(view_layer=layer) for obj in meshes):
        raise RuntimeError("Make all shoulder pad meshes visible in the active view layer before exporting")
    check_budget(collection)
    directory = Path(directory).expanduser().resolve()
    directory.mkdir(parents=True, exist_ok=True)
    filepath = directory / "Gridiron_ShoulderPads_Rig2.fbx"
    active = layer.objects.active
    selected = list(bpy.context.selected_objects)
    try:
        for obj in selected:
            obj.select_set(False)
        for obj in meshes:
            obj.select_set(True)
        layer.objects.active = meshes[0]
        result = bpy.ops.export_scene.fbx(filepath=str(filepath), use_selection=True,
                                          object_types={"MESH"}, use_mesh_modifiers=True,
                                          add_leaf_bones=False, bake_anim=False)
        if "FINISHED" not in result:
            raise RuntimeError("Blender did not finish exporting the shoulder pads")
    finally:
        for obj in meshes:
            obj.select_set(False)
        for obj in selected:
            obj.select_set(True)
        layer.objects.active = active
    print(f"[Gridiron] Pads export: {filepath}")
    return filepath


if __name__ == "__main__":
    bpy.app.driver_namespace[NAMESPACE] = {function.__name__: function for function in
                                          (*STAGES, run_all_stages, export_shoulder_pads, triangle_counts)}
    run_all_stages()
