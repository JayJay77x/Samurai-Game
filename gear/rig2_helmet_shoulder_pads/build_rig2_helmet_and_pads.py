"""Build original Gridiron equipment in the active Blender 5.2 scene."""

import re
from math import cos, pi, sin, tau
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector


RIG2_FIT = {
    "scale_mode": "meters",
    "unit_scale": 0.28,
    "height_studs": 5.3,
    "torso_origin": (0.0, 0.0, 0.0),  # Blender coordinates, in scene units
    "Head": ((1.180, 1.180, 1.180), (0.0, 1.434, 0.039)),
    "UpperTorso": ((1.572, 1.904, 0.961), (0.0, 0.0, 0.0)),
    "LeftUpperArm": ((0.493, 1.176, 0.678), (-1.033, 0.194, 0.055)),
    "RightUpperArm": ((0.493, 1.176, 0.678), (1.033, 0.194, 0.055)),
}
COLORWAYS = {
    "crimson_chrome": ((0.42, 0.009, 0.035), (0.83, 0.58, 0.55)),
    "gridiron_green_gold": ((0.023, 0.25, 0.092), (0.79, 0.51, 0.15)),
    "stealth_black_gold": ((0.016, 0.022, 0.021), (0.79, 0.51, 0.15)),
}
COLLECTION = "Gridiron_Rig2_Gear"


def set_bsdf_input(bsdf, names, value):
    for name in ((names,) if isinstance(names, str) else names):
        socket = bsdf.inputs.get(name)
        if socket is not None:
            socket.default_value = value
            return True
    return False


def rig_name(name):
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\.\d{3}$", "", name.lower()))


def bounds(points, origin, axes):
    offsets = [point - origin for point in points]
    limits = [(min(values), max(values)) for axis in axes
              for values in ([point.dot(axis) for point in offsets],)]
    return tuple((line[0] + line[-1]) / 2 for line in limits), tuple(
        line[-1] - line[0] for line in limits
    )


def weighted_points(meshes, roles):
    role_for = {name: role for role, names in roles.items() for name in names}
    points = {}
    for obj in meshes:
        groups = {group.index: role_for[rig_name(group.name)] for group in obj.vertex_groups
                  if rig_name(group.name) in role_for}
        if not groups:
            continue
        for vertex in obj.data.vertices:
            dominant = max(vertex.groups, key=lambda group: group.weight, default=None)
            if dominant and dominant.weight > 0 and dominant.group in groups:
                points.setdefault(groups[dominant.group], []).append(obj.matrix_world @ vertex.co)
    return {role: coords for role, coords in points.items() if len(coords) >= 4}


def scene_fit(scene):
    world_axes = tuple(Vector(axis) for axis in ((1, 0, 0), (0, 1, 0), (0, 0, 1)))
    meshes = [obj for obj in scene.objects if obj.type == "MESH"]
    roles = {
        "Head": ("head",),
        "UpperTorso": ("uppertorso", "torso"),
        "LeftUpperArm": ("leftupperarm",),
        "RightUpperArm": ("rightupperarm",),
    }
    targets = [obj for obj in scene.objects if rig_name(obj.name) == "footballplayerrig2"]
    groups = [(list(obj.children_recursive), None) for obj in targets if obj.type != "ARMATURE"]
    for obj in targets:
        if obj.type == "ARMATURE":
            skinned = [mesh for mesh in meshes if any(
                mod.type == "ARMATURE" and mod.object == obj for mod in mesh.modifiers
            )]
            local = set(obj.children_recursive) | set(skinned)
            groups.append(([mesh for mesh in meshes if mesh in local], obj))
    groups.extend((list(col.all_objects), None) for col in bpy.data.collections
                  if rig_name(col.name) == "footballplayerrig2")
    groups.append((meshes, None))
    for group, armature in groups:
        parts = {}
        for role, names in roles.items():
            for name in names:
                matches = [obj for obj in group if obj.type == "MESH" and rig_name(obj.name) == name]
                if len(matches) == 1:
                    parts[role] = matches[0]
                    break
        points = {role: [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
                  for role, obj in parts.items()}
        if armature and len(parts) < len(roles):
            points = weighted_points([obj for obj in group if any(
                mod.type == "ARMATURE" and mod.object == armature for mod in obj.modifiers
            )], roles) | points
        if not {"Head", "UpperTorso"} <= points.keys():
            continue
        centers = {role: Vector(bounds(coords, Vector((0, 0, 0)), world_axes)[0])
                   for role, coords in points.items()}
        origin = centers["UpperTorso"]
        z = centers["Head"] - origin
        if z.length < 1e-6:
            continue
        z.normalize()
        torso = parts.get("UpperTorso", armature)
        x = torso.matrix_world.to_3x3() @ world_axes[0]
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
        axes = (x, y, z)
        # A tilted or offset head must not change the direction the face opening points.
        front = torso.matrix_world.to_3x3() @ Vector((0, -1, 0))
        if y.dot(front) > 0:
            x, y = -x, -y
            axes = (x, y, z)
        measured = {role: bounds(coords, origin, axes) for role, coords in points.items()}
        if min(measured["Head"][1] + measured["UpperTorso"][1]) <= 1e-6:
            continue
        return origin, Matrix(axes).transposed().to_quaternion(), measured
    return None


def fit_scene(scene, auto_fit):
    if auto_fit and (detected := scene_fit(scene)):
        print("[Gridiron] Fit: scene Head / UpperTorso bounds")
        return detected
    mode = RIG2_FIT["scale_mode"]
    if mode not in {"meters", "studs"}:
        raise ValueError("RIG2_FIT['scale_mode'] must be 'meters' or 'studs'")
    scale = (RIG2_FIT["unit_scale"] if mode == "meters" else 1.0) * RIG2_FIT["height_studs"] / 5.3
    if scale <= 0:
        raise ValueError("Rig 2 fit scale must be positive")

    def blender_axes(value):
        return tuple(scale * value[i] for i in (0, 2, 1))

    fit = {role: (blender_axes(center), blender_axes(size))
           for role, (size, center) in ((name, RIG2_FIT[name]) for name in
                                        ("Head", "UpperTorso", "LeftUpperArm", "RightUpperArm"))}
    print(f"[Gridiron] Fit: measured Rig 2 defaults ({mode}, {scale:g} scene units/stud)")
    return Vector(RIG2_FIT["torso_origin"]), Matrix.Identity(3).to_quaternion(), fit


def material(name, color, roughness, *, metallic=0, coat=0, transmission=0,
             texture="Noise", frequency=145, bump=0.11):
    mat = bpy.data.materials.new("Gridiron Rig2 / " + name)
    mat.diffuse_color = (*color, 1)
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    for key, value in (
        ("Base Color", (*color, 1)), ("Roughness", roughness), ("Metallic", metallic),
        ("Coat Weight", coat), ("Coat Roughness", 0.19), ("Specular IOR Level", 0.5),
        ("Transmission Weight", transmission),
    ):
        set_bsdf_input(bsdf, key, value)
    if bump:
        tex = nodes.new("ShaderNodeTex" + texture)
        coord = nodes.new("ShaderNodeTexCoord")
        source = coord.outputs["Generated"]
        if metallic:
            mapping = nodes.new("ShaderNodeVectorMath")
            mapping.operation = "MULTIPLY"
            mapping.inputs[1].default_value = (2.5, 0.11, 2.5)
            links.new(source, mapping.inputs[0])
            source = mapping.outputs["Vector"]
        links.new(source, tex.inputs["Vector"])
        tex.inputs["Scale"].default_value = frequency
        normal = nodes.new("ShaderNodeBump")
        normal.inputs["Strength"].default_value = bump
        normal.inputs["Distance"].default_value = 0.002 if texture == "Voronoi" else 0.0005
        links.new(tex.outputs["Distance" if texture == "Voronoi" else "Fac"], normal.inputs["Height"])
        links.new(normal.outputs["Normal"], bsdf.inputs["Normal"])
        if coat:
            links.new(normal.outputs["Normal"], bsdf.inputs["Coat Normal"])
    return mat


def palette(colorway):
    shell, metal = COLORWAYS[colorway]
    return {
        "shell": material("Microflake polycarbonate", shell, 0.29, coat=0.52, bump=0.08),
        "arch": material("Gloss graphite", (0.016, 0.021, 0.019), 0.24, coat=0.55),
        "chrome": material("Brushed chrome", metal, 0.24, metallic=0.97, bump=0.08),
        "clips": material("Clear polycarbonate", (0.94, 0.98, 1.0), 0.13, transmission=1, bump=0),
        "white": material("Satin ivory", (0.83, 0.86, 0.83), 0.34, coat=0.18),
        "foam": material("Perforated mesh over foam", (0.018, 0.021, 0.024), 0.83,
                         texture="Voronoi", frequency=95, bump=0.35),
        "web": material("Graphite webbing", (0.043, 0.050, 0.055), 0.72, frequency=175, bump=0.27),
    }


class Equipment:
    def __init__(self, collection, root, mats, scale):
        self.collection, self.root, self.mats, self.scale = collection, root, mats, scale

    def point(self, co):
        return tuple(a * b for a, b in zip(co, self.scale))

    def link(self, name, data, finish):
        obj = bpy.data.objects.new(name, data)
        self.collection.objects.link(obj)
        obj.parent = self.root
        data.materials.append(self.mats[finish])
        return obj

    def mesh(self, name, verts, faces, finish, *, smooth=True):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        points = [bm.verts.new(self.point(v)) for v in verts]
        for face in faces:
            poly = bm.faces.new([points[i] for i in face])
            poly.smooth = smooth
        bmesh.ops.delete(bm, geom=[v for v in points if not v.link_faces], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        return self.link(name, mesh, finish)

    def skin(self, name, rows, cols, shape, finish, thickness, *, skip=None, subdiv=2):
        verts = [shape(i / rows, j / cols) for i in range(rows + 1) for j in range(cols + 1)]
        stride = cols + 1
        faces = [(k, k + 1, k + stride + 1, k + stride)
                 for i in range(rows) for j in range(cols)
                 if skip is None or not skip(i, j) for k in (i * stride + j,)]
        obj = self.mesh(name, verts, faces, finish)
        self.surface(obj, thickness, subdiv)
        return obj

    def surface(self, obj, thickness, subdiv):
        if subdiv:
            contour = obj.modifiers.new("Sculpt contour", "SUBSURF")
            contour.levels = contour.render_levels = subdiv
        rim = obj.vertex_groups.new(name="Molded rim")
        wall = obj.modifiers.new("Molded wall", "SOLIDIFY")
        wall.thickness = thickness * min(self.scale)
        wall.offset = 0
        wall.rim_vertex_group = rim.name
        bevel = obj.modifiers.new("Soft edges", "BEVEL")
        bevel.limit_method = "VGROUP"
        bevel.vertex_group = rim.name
        bevel.width = thickness * 0.31 * min(self.scale)
        bevel.segments = 1

    def tube(self, name, points, radius, finish, *, loop=False, mesh=False):
        data = bpy.data.curves.new(name, "CURVE")
        data.dimensions = "3D"
        spans = len(points) if loop else len(points) - 1
        data.resolution_u = min(12, max(1, 480 // spans))
        data.bevel_depth = radius * min(self.scale)
        data.bevel_resolution = 4
        data.use_fill_caps = True
        spline = data.splines.new("BEZIER")
        spline.bezier_points.add(len(points) - 1)
        for point, co in zip(spline.bezier_points, points):
            point.co = self.point(co)
            point.handle_left_type = point.handle_right_type = "AUTO"
        spline.use_cyclic_u = loop
        obj = self.link(name, data, finish)
        if mesh:
            bpy.context.view_layer.update()
            evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
            new_mesh = bpy.data.meshes.new_from_object(evaluated)
            if not new_mesh.materials:
                new_mesh.materials.append(self.mats[finish])
            bpy.data.objects.remove(obj, do_unlink=True)
            bpy.data.curves.remove(data)
            obj = bpy.data.objects.new(name, new_mesh)
            self.collection.objects.link(obj)
            obj.parent = self.root
            for face in new_mesh.polygons:
                face.use_smooth = True
        return obj

    def blob(self, name, center, size, finish):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=1)
        for vert in bm.verts:
            vert.co = self.point(tuple(c + s * v for c, s, v in zip(center, size, vert.co)))
        for face in bm.faces:
            face.smooth = True
        bm.to_mesh(mesh)
        bm.free()
        return self.link(name, mesh, finish)

    def ribbon(self, name, points, width, finish="web", along=0):
        verts = [tuple(c + sign * width / 2 if i == along else c for i, c in enumerate(co))
                 for co in points for sign in (-1, 1)]
        faces = [(j, j + 1, j + 3, j + 2) for j in range(0, len(verts) - 2, 2)]
        obj = self.mesh(name, verts, faces, finish)
        self.surface(obj, 0.025, 1)
        return obj

    def buckle(self, name, center, width, height):
        x, y, z = center
        corners = [(x - width, y, z - height), (x + width, y, z - height),
                   (x + width, y, z + height), (x - width, y, z + height)]
        points = []
        for i, corner in enumerate(corners):
            for adjacent in (corners[i - 1], corners[(i + 1) % 4]):
                points.append(tuple(a * 0.84 + b * 0.16 for a, b in zip(corner, adjacent)))
        self.tube(name, points, 0.034, "chrome", loop=True)
        self.tube(name + " keeper", [(x, y, z - height), (x, y, z + height)], 0.023, "chrome")


def helmet(e):
    segments, rings = 44, 11

    def shell(u, v, inset=0):
        theta = v * tau
        front = max(0, cos(theta))
        rear = max(0, -cos(theta))
        stop = 2.22 - 0.92 * front**7 - 0.25 * rear**5
        angle = u * stop
        groove = 0.045 * max(0, 1 - abs(sin(theta) * sin(angle)) / 0.28)
        groove *= max(0, 1 - abs(u - 0.43) / 0.43) * front
        radius = sin(angle) * (1 - inset - groove)
        return (1.12 * radius * sin(theta), -1.14 * radius * cos(theta) + 0.08,
                (1.14 - inset - groove) * cos(angle) + 0.21)

    def apertures(i, j):
        u, v = (i + 0.5) / rings, (j + 0.5) / segments
        side = min(abs(v - 0.25), abs(v - 0.75))
        vent = min(abs(v - center) for center in (0.30, 0.3625, 0.6375, 0.70))
        return ((u - 18.5 / 22) ** 2 / (3.5 / 22)**2 + (side / 0.035)**2 < 1
                or (0.40 < u <= 0.50 and vent < 0.02))

    verts = [shell(0, 0)] + [shell(i / rings, j / segments)
                            for i in range(1, rings + 1) for j in range(segments)]

    def idx(i, j):
        return 1 + (i - 1) * segments + j % segments

    faces = [(0, idx(1, j + 1), idx(1, j)) for j in range(segments)]
    faces.extend((idx(i, j), idx(i, j + 1), idx(i + 1, j + 1), idx(i + 1, j))
                 for i in range(1, rings) for j in range(segments) if not apertures(i, j))
    e.surface(e.mesh("Sculpted vented polycarbonate shell", verts, faces, "shell"), 0.078, 1)
    e.tube("Crown flex seam", [shell(u, v, -0.006) for u, v in
                              [(0.72, 0.953), (0.51, 0.927), (0.27, 0.901), (0.15, 0.0),
                               (0.27, 0.099), (0.51, 0.073), (0.72, 0.047), (0.80, 0)]],
           0.013, "web", loop=True)
    e.tube("Foam liner rim", [shell(0.96, j / 40, 0.055) for j in range(40)], 0.078, "foam", loop=True)
    for j, (start, end) in enumerate(((0.105, 0.19), (0.32, 0.68), (0.81, 0.895)), 1):
        e.skin(f"Matte foam liner {j}", 12, 14,
               lambda u, v: shell(0.14 + 0.76 * u, start + (end - start) * v, 0.075),
               "foam", 0.065)
    e.tube("Brow bumper", [(-0.73, -0.69, 0.60), (-0.38, -0.98, 0.57), (0, -1.02, 0.56),
                           (0.38, -0.98, 0.57), (0.73, -0.69, 0.60)], 0.087, "foam")
    e.tube("Rear neck roll", [shell(0.985, 0.28 + j * 0.044, 0.024) for j in range(11)],
           0.095, "foam")
    for i, (z, depth, width) in enumerate(((0.55, 1.20, 1.01), (0.39, 1.32, 1.05),
                                          (-0.28, 1.58, 1.05), (-0.47, 1.63, 1.02),
                                          (-0.66, 1.59, 0.96))):
        e.tube(f"{'Brow' if i < 2 else 'Jaw'} bar {i + 1 if i < 2 else i - 1}",
               [(x * width, -depth + 0.96 * abs(x)**3, z + 0.15 * abs(x)**2)
                for x in (-1, -0.81, -0.55, 0, 0.55, 0.81, 1)], 0.047, "chrome", mesh=True)
    e.tube("Center nose bar", [(0, -1.20, 0.55), (0, -1.32, 0.39),
                               (0, -1.46, 0.11), (0, -1.58, -0.28)],
           0.043, "chrome", mesh=True)
    for s, side in ((-1, "Left"), (1, "Right")):
        e.blob(side + " cheek pad", (s * 1.012, -0.22, -0.27), (0.11, 0.29, 0.25), "foam")
        e.tube(side + " side strut", [(s * 0.91, -0.50, 0.72), (s * 1.04, -0.50, 0.42),
                                     (s * 1.06, -0.58, -0.09), (s * 1.04, -0.69, -0.42),
                                     (s * 0.96, -0.63, -0.51)], 0.052, "chrome", mesh=True)
        for tier, (x, y, z) in enumerate(((0.89, -0.60, 0.64), (1.03, -0.44, -0.23)), 1):
            e.blob(f"{side} clear mounting clip {tier}", (s * x, y, z), (0.14, 0.16, 0.12), "clips")
            e.blob(f"{side} thumbscrew {tier}", (s * (x + 0.115), y - 0.02, z),
                   (0.052, 0.071, 0.071), "chrome")
            e.tube(f"{side} thumbscrew slot {tier}", [(s * (x + 0.161), y - 0.059, z),
                                                     (s * (x + 0.161), y + 0.016, z)], 0.01, "web")
        for tier, anchor_z in enumerate((0.24, -0.48), 1):
            e.ribbon(f"{side} chinstrap webbing {tier}", [(s * 0.45, -1.38, -0.73),
                     (s * 0.71, -1.15, -0.69), (s * 0.96, -0.71, (anchor_z - 0.73) / 2),
                     (s * 1.09, -0.24, anchor_z)], 0.12, along=2)
            e.blob(f"{side} snap buckle {tier}", (s * 1.108, -0.26, anchor_z),
                   (0.067, 0.103, 0.082), "chrome")
    e.skin("Satin white ventilated chin cup", 10, 22,
           lambda u, v: ((v * 2 - 1) * (0.45 + 0.09 * sin(pi * u)),
                         -1.37 - 0.23 * sin(pi * u) * sin(pi * v),
                         -0.91 + 0.37 * u + 0.09 * (v * 2 - 1)**2),
           "white", 0.048, skip=lambda i, j: 4 <= i <= 5 and j in (5, 6, 10, 11, 15, 16))
    e.blob("Chin cup inner foam", (0, -1.40, -0.73), (0.43, 0.08, 0.138), "foam")


def shoulder_pads(e, fit):
    torso_size = fit["UpperTorso"][1]
    for s, side in ((-1, "Left"), (1, "Right")):
        arm = [part for role, part in fit.items() if role.endswith("UpperArm") and part[0][0] * s > 0]
        if arm:
            (ax, ay, az), (aw, ad, ah) = arm[0]
            pivot = max(1.02, abs(ax) / e.scale[0])
            cap_reach = max(0.31, aw / torso_size[0] + 0.14)
            arm_top = (az + ah / 2) / e.scale[2]
            arm_outer = (abs(ax) + aw / 2) / e.scale[0]
            cap_z = max(0.89, arm_top + 0.23)
            cap_y = ay / e.scale[1]
            cap_depth = max(0.68, ad / torso_size[1] + 0.06)
        else:
            pivot, cap_reach, cap_z, cap_y, cap_depth = 1.31, 0.46, 1.02, 0.11, 0.76
            arm_top, arm_outer = 0.82, 1.63

        def arch(u, v, inset=0):
            theta = (u - 0.5) * 2.54
            rib = 0.084 * max(0, cos(u * tau * 8))**3 * sin(pi * v)**2
            return (s * (0.22 + (pivot - 0.14) * v + 0.08 * sin(pi * u)),
                    (1.19 - 0.19 * v - inset + rib) * sin(theta),
                    (1.08 - inset + rib) * cos(theta) - 0.45 * abs(2 * u - 1)**1.8 + 0.06 * v)

        e.skin(side + " corrugated hard-shell arch", 72, 12, arch, "arch", 0.065, subdiv=1)
        e.skin(side + " perforated mesh cushion", 40, 20,
               lambda u, v: arch(u, v, 0.105), "foam", 0.115, subdiv=1,
               skip=lambda i, j: 2 < i < 37 and 2 < j < 17 and i % 4 == 0 and j % 4 == 0)
        points = [arch(u / 24, 0) for u in range(24)]
        points += [arch(1, v / 8) for v in range(8)]
        points += [arch(1 - u / 24, 1) for u in range(24)]
        points += [arch(0, 1 - v / 8) for v in range(8)]
        e.tube(side + " white arch piping", points, 0.029, "white", loop=True)
        e.tube(side + " padded neck collar", [arch(0.29 + 0.42 * j / 10, 0.0, 0.018)
                                             for j in range(11)], 0.106, "foam")

        for layer in range(2):
            def cap(u, v):
                root = pivot - 0.30 + 0.26 * layer
                reach = root + (cap_reach + 0.18) * u - 0.10 * (2 * v - 1)**2
                drape = min(1, max(0, (reach - arm_outer - 0.05) / 0.23))
                crown = (cap_z + 0.20 * sin(pi * u) - 0.24 * (2 * v - 1)**2
                         - 0.27 * u**2 - 0.15 * layer)
                z = max(crown, arm_top + 0.18 - drape * 0.40)
                return (s * reach,
                        cap_y + (cap_depth - 0.09 * layer) * (2 * v - 1) * (1 - 0.23 * u),
                        z)

            label = f"{side} {'overlap shoulder cap' if layer == 0 else 'floating deltoid epaulet'}"
            e.skin(label, 14, 16, cap, "arch", 0.075)
            e.tube(label + " white edge", [cap(j / 8, 0) for j in range(8)]
                   + [cap(1, j / 12) for j in range(12)]
                   + [cap(1 - j / 8, 1) for j in range(8)]
                   + [cap(0, 1 - j / 12) for j in range(12)], 0.027, "white", loop=True)
            e.skin(label + " underside foam", 10, 12,
                   lambda u, v: (*cap(u, v)[:2], cap(u, v)[2] - 0.062), "foam", 0.083)

        for u, v in ((0.10, 0.30), (0.10, 0.75), (0.21, 0.77), (0.43, 0.93), (0.56, 0.93)):
            x, y, z = arch(u, v, -0.036)
            e.blob(side + " plate rivet", (x, y, z), (0.053, 0.047, 0.044), "chrome")
        strap_x = s * 0.91
        for index, z in enumerate((-0.31, -0.56), 1):
            e.ribbon(f"{side} torso tension strap {index}",
                     [(s * 0.67, -1.04, -0.05), (strap_x, -1.09, z),
                      (s * 1.09, -0.59, z - 0.09), (s * 1.16, 0.20, z - 0.06),
                      (s * 0.97, 0.82, z), (s * 0.66, 1.02, -0.05)], 0.14, along=2)
            e.buckle(f"{side} brushed rectangular buckle {index}", (strap_x, -1.13, z), 0.128, 0.095)

    for i, z in enumerate((0.24, -0.04), 1):
        e.ribbon(f"Sternum webbing bridge {i}", [(-0.54, -1.13, z), (-0.28, -1.23, z),
                 (0.28, -1.23, z), (0.54, -1.13, z)], 0.13, along=2)
        e.buckle(f"Sternum adjuster {i}", (0.06, -1.26, z), 0.12, 0.080)


def clear_gear(scene):
    scene_children = scene.collection.children
    old_collections = [col for col in scene_children
                       if re.fullmatch(rf"{COLLECTION}(?:\.\d{{3,}})?", col.name)]
    released = set()
    for old in old_collections:
        scene_children.unlink(old)
        if not old.users:
            released.update(old.objects)
            bpy.data.collections.remove(old)

    data_blocks = set()
    while unused := {obj for obj in released if not obj.users}:
        released -= unused
        for obj in unused:
            if obj.type in {"MESH", "CURVE"}:
                data_blocks.add((obj.type, obj.data))
            bpy.data.objects.remove(obj)
    for kind, data in data_blocks:
        if not data.users:
            (bpy.data.meshes if kind == "MESH" else bpy.data.curves).remove(data)
    for mat in list(bpy.data.materials):
        if mat.name.startswith("Gridiron Rig2 / ") and not mat.users:
            bpy.data.materials.remove(mat)


def root_empty(col, name, origin, rotation):
    obj = bpy.data.objects.new(name, None)
    col.objects.link(obj)
    obj.empty_display_type = "PLAIN_AXES"
    obj.empty_display_size = 0.1
    obj.location = origin
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = rotation
    return obj


def export_fbx(collection, directory):
    directory = Path(directory).expanduser()
    directory.mkdir(parents=True, exist_ok=True)
    layer = bpy.context.view_layer
    active = layer.objects.active
    selected = list(bpy.context.selected_objects)
    if active and active.mode != "OBJECT":
        raise RuntimeError("Switch to Object Mode before exporting Rig 2 gear")
    try:
        for obj in selected:
            obj.select_set(False)
        for obj in collection.objects:
            obj.select_set(True)
        filepath = directory / "Gridiron_Rig2_Gear.fbx"
        bpy.ops.export_scene.fbx(filepath=str(filepath), use_selection=True,
                                 object_types={"EMPTY", "MESH", "OTHER"},
                                 use_mesh_modifiers=True, add_leaf_bones=False, bake_anim=False)
        print(f"[Gridiron] Export: {filepath}")
    finally:
        for obj in collection.objects:
            obj.select_set(False)
        for obj in selected:
            obj.select_set(True)
        layer.objects.active = active


def build_all(colorway="crimson_chrome", auto_fit=True, export_dir=None):
    if colorway not in COLORWAYS:
        raise ValueError(f"Unknown colorway {colorway!r}; choose from {', '.join(COLORWAYS)}")
    scene = bpy.context.scene
    bpy.context.view_layer.update()
    origin, rotation, fit = fit_scene(scene, auto_fit)
    clear_gear(scene)
    col = bpy.data.collections.new(COLLECTION)
    scene.collection.children.link(col)
    mats = palette(colorway)
    for name, role, build in (("Gridiron_Helmet_Rig2", "Head", helmet),
                              ("Gridiron_ShoulderPads_Rig2", "UpperTorso", shoulder_pads)):
        center, size = fit[role]
        root = root_empty(col, name, origin + rotation @ Vector(center), rotation)
        gear = Equipment(col, root, mats, tuple(s / 2 for s in size))
        if role == "Head":
            build(gear)
        else:
            build(gear, fit)
    if export_dir is not None:
        export_fbx(col, export_dir)
    print(f"[Gridiron] {colorway}: {len(col.objects)} objects in {col.name}")
    return col


if __name__ == "__main__":
    build_all()
