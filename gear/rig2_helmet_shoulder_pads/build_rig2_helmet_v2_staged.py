"""Gridiron Pro helmet v2. In Blender 5.2, exec this file as __main__ to build.

For live review, load it into a namespace with __name__ set to "gridiron_v2"
and call build_stage(1) through build_stage(5) in separate MCP calls. Call
export_helmet(r"C:\Gridiron\Exports") separately after approving the build.
"""

from math import cos, pi, sin, tau
from pathlib import Path
import re

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt


COLLECTION = "Gridiron_Rig2_Helmet_V2"
STAGES = (
    "GH 01 | Polycarbonate Shell",
    "GH 02 | Tubular Facemask Cage",
    "GH 03 | Clips, Bumper & Screws",
    "GH 04 | Interior Foam Liner & Pads",
    "GH 05 | Chinstrap Cup & Straps",
)
COLORWAYS = {
    "crimson_chrome": ((0.38, 0.012, 0.022, 1), (0.81, 0.70, 0.64, 1)),
    "gridiron_green_gold": ((0.030, 0.21, 0.082, 1), (0.79, 0.52, 0.20, 1)),
    "stealth_black_gold": ((0.022, 0.025, 0.029, 1), (0.79, 0.52, 0.20, 1)),
}
HEAD_SIZE_STUDS = (1.180, 1.180, 1.180)
HEAD_OFFSET_STUDS = (0.0, 1.434, 0.039)
EAR_U = 0.80
TOP_U = 0.055
AZIMUTH_STEPS = 56
TRIANGLE_LIMIT = 20_000


def norm_name(name):
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\.\d{3}$", "", name.lower()))


def body_fit(scene, auto_fit, unit_scale, torso_origin):
    if auto_fit:
        target = "footballplayerrig2"
        groups = [obj.children_recursive for obj in scene.objects if norm_name(obj.name) == target]
        groups.extend(col.all_objects for col in scene.collection.children_recursive
                      if norm_name(col.name) == target)
        groups.append(scene.objects)
        for group in groups:
            heads = [obj for obj in group if obj.type == "MESH" and norm_name(obj.name) == "head"]
            if len(heads) != 1:
                continue
            head = heads[0]
            rot = head.matrix_world.to_quaternion()
            world_points = [head.matrix_world @ Vector(corner) for corner in head.bound_box]
            points = [rot.inverted() @ p for p in world_points]
            lo = Vector(tuple(min(p[i] for p in points) for i in range(3)))
            hi = Vector(tuple(max(p[i] for p in points) for i in range(3)))
            if min(hi - lo) > 1e-6:
                return rot @ ((hi + lo) / 2), rot, (hi - lo) / 2
    x, vertical, depth = HEAD_OFFSET_STUDS
    pos = Vector(torso_origin) + unit_scale * Vector((x, depth, vertical))
    wx, wy, wz = HEAD_SIZE_STUDS
    return pos, (1, 0, 0, 0), unit_scale / 2 * Vector((wx, wz, wy))


def material(colorway, label, color, roughness, *, metal=0, coat=0, transmission=0,
             texture="Noise", bump=0):
    name = f"GH v2 / {colorway} / {label}"
    if mat := bpy.data.materials.get(name):
        return mat
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = color
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    for socket, value in (
        ("Base Color", color), ("Roughness", roughness), ("Metallic", metal),
        ("Coat Weight", coat), ("Coat Roughness", 0.03), ("Specular IOR Level", 0.50),
        ("Transmission Weight", transmission),
    ):
        if (target := bsdf.inputs.get(socket)) is not None:
            target.default_value = value
    if bump:
        coord = nodes.new("ShaderNodeTexCoord")
        noise = nodes.new("ShaderNodeTex" + texture)
        noise.inputs["Scale"].default_value = 120 if texture == "Noise" else 78
        vector = coord.outputs["Generated"]
        if metal and coat == 0:
            brush = nodes.new("ShaderNodeVectorMath")
            brush.operation = "MULTIPLY"
            brush.inputs[1].default_value = (2.8, 0.16, 2.8)
            links.new(vector, brush.inputs[0])
            vector = brush.outputs["Vector"]
        relief = nodes.new("ShaderNodeBump")
        relief.inputs["Strength"].default_value = bump
        relief.inputs["Distance"].default_value = 0.00023
        links.new(vector, noise.inputs["Vector"])
        links.new(noise.outputs["Distance" if texture == "Voronoi" else "Fac"], relief.inputs["Height"])
        links.new(relief.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def materials(colorway):
    body, chrome = COLORWAYS[colorway]
    return {
        "shell": material(colorway, "Candy polycarbonate", body, 0.14, metal=0.85, coat=1, bump=0.08),
        "chrome": material(colorway, "Polished cage", chrome, 0.21, metal=1, bump=0.10),
        "dark": material(colorway, "Recess and gasket", (0.015, 0.017, 0.021, 1), 0.54),
        "clip": material(colorway, "Water-clear polycarbonate", (0.96, 0.99, 1, 1), 0.085,
                         transmission=1, coat=0.35),
        "cup": material(colorway, "Satin white molded cup", (0.84, 0.86, 0.83, 1), 0.32, coat=0.32),
        "foam": material(colorway, "Textured EVA lining", (0.023, 0.022, 0.025, 1), 0.78,
                         texture="Voronoi", bump=0.42),
        "strap": material(colorway, "Woven graphite nylon", (0.053, 0.058, 0.063, 1), 0.66,
                          texture="Voronoi", bump=0.35),
    }


def smoothstep(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def shell_point(theta, u):
    flank = abs(theta)
    limit = (1.12 + 1.20 * smoothstep(0.48, 0.98, flank)
             - 0.36 * smoothstep(1.78, 2.94, flank))
    a = u * limit
    radial = sin(a)
    x = 1.125 * radial * sin(theta)
    # Rear volume is longer than the forehead and tucks inward at the neck.
    radius_y = 1.42 + 0.055 * smoothstep(1.5, 3.0, flank)
    y = 0.065 - radius_y * radial * cos(theta)
    crown = cos(a)
    z = 0.24 + (-1.73 * abs(crown)**0.80 if crown < 0 else 1.24 * crown**0.58)
    return Vector((x, y, z))


def outline(center, radius, n, slant=0):
    a, u = center
    ra, ru = radius
    return [(a + ra * cos(tau * j / n), u + ru * sin(tau * j / n) + slant * cos(tau * j / n))
            for j in range(n)]


def inside(point, poly):
    x, y = point
    hits = [(a[1] > y) != (b[1] > y) and
            x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]
            for a, b in zip(poly, poly[1:] + poly[:1])]
    return sum(hits) % 2


def shell_topology():
    panel = [(-0.37, 0.32), (-0.26, 0.18), (0.26, 0.18),
             (0.37, 0.32), (0.24, 0.48), (-0.24, 0.48)]
    midpoints = []
    for a, b in zip(panel, panel[1:] + panel[:1]):
        midpoints.extend((tuple(0.94 * x + 0.06 * y for x, y in zip(a, b)),
                          tuple(0.06 * x + 0.94 * y for x, y in zip(a, b))))
    ports = [("Front crown flex recess", midpoints)]
    for sign, side in ((-1, "L"), (1, "R")):
        ports.append((f"{side} circular ear portal", outline((sign * 1.38, EAR_U), (0.163, 0.063), 24)))
        for i in range(2):
            a = 1.44 + i * 0.31
            ports.append((f"{side} swept intake {i+1}",
                          outline((sign * a, 0.54 + 0.045 * i), (0.107, 0.022), 12, -sign * 0.030)))
    holes = [poly for _, poly in ports]
    points = [(-pi + tau * j / AZIMUTH_STEPS, TOP_U + (1 - TOP_U) * i / 17)
              for i in range(18) for j in range(AZIMUTH_STEPS + 1)]
    points = [p for p in points if not any(inside(p, hole) for hole in holes)]
    edges = []
    for hole in holes:
        start = len(points)
        edges.extend((start + j, start + (j + 1) % len(hole)) for j in range(len(hole)))
        points.extend(hole)
    uv, _, triangles, *_ = delaunay_2d_cdt([Vector(p) for p in points], edges, [], 0, 1e-6, False)
    verts = [shell_point(0, 0)]
    remap, unique, top_ring = [], {}, []
    for theta, u in uv:
        wrapped = -pi if abs(abs(theta) - pi) < 1e-5 else theta
        key = (round(wrapped, 5), round(u, 5))
        if key not in unique:
            unique[key] = len(verts)
            verts.append(shell_point(wrapped, u))
            if abs(u - TOP_U) < 1e-5:
                top_ring.append((wrapped, unique[key]))
        remap.append(unique[key])
    faces = []
    for f in triangles:
        center = tuple(sum(uv[k][i] for k in f) / len(f) for i in range(2))
        if any(inside(center, hole) for hole in holes):
            continue
        a, b, c = [uv[k] for k in f]
        forward = (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x)
        faces.append(tuple(remap[k] for k in (reversed(f) if forward else f)))
    ring = [idx for _, idx in sorted(top_ring)]
    faces.extend((0, idx, ring[(j + 1) % len(ring)]) for j, idx in enumerate(ring))
    return verts, faces, ports


def shell_normal(theta, u):
    du = shell_point(theta, u + 0.001) - shell_point(theta, u - 0.001)
    da = shell_point(theta + 0.001, u) - shell_point(theta - 0.001, u)
    return du.cross(da).normalized()


def project(bvh, theta, u):
    aimed = shell_point(theta, u)
    outward = shell_normal(theta, u)
    point, normal, _, _ = bvh.ray_cast(aimed + 0.15 * outward, -outward, 0.30)
    if point is None:
        raise RuntimeError(f"Hardware anchor lies in a shell opening: {(theta, u)}")
    return point, normal if normal.dot(outward) > 0 else -normal


def hardware_layout(bvh):
    seats = {}
    for sign, side in ((-1, "L"), (1, "R")):
        for label, angle, u in (("temple", 0.89, 0.63), ("jaw", 1.02, 0.92),
                                ("upper snap", 1.16, 0.665), ("lower snap", 1.25, 0.955)):
            seats[label, side] = project(bvh, sign * angle, u)
    return seats


class PartBuilder:
    def __init__(self, col, root, colorway):
        self.col, self.root, self.mats = col, root, materials(colorway)

    def mesh(self, name, verts, faces, finish, smooth=True):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        mesh.update()
        mesh.materials.append(self.mats[finish])
        for poly in mesh.polygons:
            poly.use_smooth = smooth
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        return obj

    def sheet(self, name, verts, faces, finish, thickness, offset=0):
        obj = self.mesh(name, verts, faces, finish)
        wall = obj.modifiers.new("Molded wall", "SOLIDIFY")
        wall.thickness, wall.offset = thickness, offset
        return obj

    def tube(self, name, points, radius, finish, *, loop=False, sides=10):
        points = [Vector(p) for p in points]
        n = len(points)
        verts = []
        previous = None
        for i, p in enumerate(points):
            forward = (points[(i + 1) % n] - points[(i - 1) % n] if loop or 0 < i < n - 1
                       else points[1] - p if i == 0 else p - points[-2]).normalized()
            frame = previous if previous is not None else Vector((0, 0, 1))
            frame = frame - frame.dot(forward) * forward
            frame = frame.normalized() if frame.length > 0.01 else forward.orthogonal().normalized()
            across = forward.cross(frame)
            verts.extend(p + radius * (cos(tau * j / sides) * frame + sin(tau * j / sides) * across)
                         for j in range(sides))
            previous = frame
        faces = [(i * sides + j, i * sides + (j + 1) % sides,
                  ((i + 1) % n) * sides + (j + 1) % sides, ((i + 1) % n) * sides + j)
                 for i in range(n if loop else n - 1) for j in range(sides)]
        if not loop:
            faces += [tuple(reversed(range(sides))), tuple(range((n - 1) * sides, n * sides))]
        return self.mesh(name, verts, faces, finish)

    def fitting(self, name, p, normal, profile, finish, sides=16, stretch=1):
        axis = Vector((0, 0, 1))
        u = (axis - axis.dot(normal) * normal).normalized()
        v = normal.cross(u)
        verts = [p + h * normal + r * (stretch * cos(tau*j/sides)*u + sin(tau*j/sides)*v)
                 for h, r in profile for j in range(sides)]
        n = len(profile)
        faces = [(i*sides+j, i*sides+(j+1)%sides, (i+1)*sides+(j+1)%sides, (i+1)*sides+j)
                 for i in range(n-1) for j in range(sides)]
        faces += [tuple(reversed(range(sides))), tuple(range((n-1)*sides, n*sides))]
        return self.mesh(name, verts, faces, finish)


def path(knots, steps=5, loop=False, tension=0.70):
    pts = [Vector(p) for p in knots]
    n = len(pts)
    out = []
    for i in range(n if loop else n-1):
        a, b = pts[i], pts[(i+1)%n]
        c = pts[(i-1)%n] if loop or i else a
        d = pts[(i+2)%n] if loop or i+2 < n else b
        m, k = (b-c) * tension/2, (d-a) * tension/2
        out.append(a)
        for j in range(1, steps):
            t = j / steps
            out.append((2*t**3-3*t*t+1)*a + (t**3-2*t*t+t)*m
                       + (-2*t**3+3*t*t)*b + (t**3-t*t)*k)
    if not loop:
        out.append(pts[-1])
    return out


def cage_junctions(seats):
    points = {}
    for s, side in ((-1, "L"), (1, "R")):
        for name, pos in (("brow", (0.81, -1.23, 0.60)), ("mid", (0.91, -1.37, 0.36)),
                          ("guard", (0.90, -1.50, -0.13)), ("lower", (0.81, -1.51, -0.37)),
                          ("chin", (0.69, -1.46, -0.59))):
            points[f"P_{name}_{side}"] = Vector((s * pos[0], *pos[1:]))
        for mount in ("temple", "jaw"):
            point, normal = seats[mount, side]
            points[f"P_{mount}_{side}"] = point + 0.035 * normal
    points["P_center_top"] = Vector((0, -1.46, 0.61))
    points["P_center_mid"] = Vector((0, -1.56, 0.36))
    points["P_center_bot"] = Vector((0, -1.68, -0.13))
    points["P_center_low"] = Vector((0, -1.67, -0.39))
    points["P_center_chin"] = Vector((0, -1.59, -0.60))
    return points


def shell_stage(e, topology):
    verts, faces, ports = topology
    e.sheet("01 | Sculpted aero shell", verts, faces, "shell", 0.047, offset=-1)
    for label, loop in ports:
        center = tuple(sum(p[i] for p in loop) / len(loop) for i in range(2))
        crown = label.startswith("Front crown")
        intake = "intake" in label
        inner = [tuple(c + (x-c)*(0.89 if crown else 0.82) for c, x in zip(center, p)) for p in loop]
        outer_ring = [shell_point(*p) - 0.004*shell_normal(*p) for p in loop]
        inset = [shell_point(*p) - (0.041 if crown else 0.060)*shell_normal(*p) for p in inner]
        n = len(loop)
        e.mesh(label + " | dark inset bezel", outer_ring + inset,
               [(i, n+i, n+(i+1)%n, (i+1)%n) for i in range(n)], "dark")
        if crown or intake:
            inset_center = shell_point(*center) - (0.040 if crown else 0.105)*shell_normal(*center)
            e.mesh(label + (" | floating crimson insert" if crown else " | recessed back"),
                   [inset_center] + inset, [(0, (i+1)%n+1, i+1) for i in range(n)],
                   "shell" if crown else "dark")


def cage_stage(e, seats):
    p = cage_junctions(seats)
    outer = ("P_center_top", "P_brow_R", "P_temple_R", "P_mid_R", "P_guard_R", "P_jaw_R",
             "P_lower_R", "P_chin_R", "P_center_chin", "P_chin_L", "P_lower_L", "P_jaw_L",
             "P_guard_L", "P_mid_L", "P_temple_L", "P_brow_L")
    e.tube("Closed welded outer cage", path([p[k] for k in outer], 5, loop=True), 0.044, "chrome")
    for label, sides, center in (("Lower eye rail", "mid", "mid"),
                                  ("High jaw rail", "guard", "bot"), ("Lower jaw rail", "lower", "low")):
        e.tube(label, path([p[f"P_{sides}_L"], p[f"P_center_{center}"], p[f"P_{sides}_R"]], 6),
               0.042, "chrome")
    e.tube("Center eye and nose bridge", path([p[k] for k in ("P_center_top", "P_center_mid",
           "P_center_bot")]), 0.039, "chrome")
    for side in ("L", "R"):
        e.tube(f"{side} cheek bridge", path([p[f"P_guard_{side}"], p[f"P_lower_{side}"]]),
               0.037, "chrome")
    for node in ("P_mid_L", "P_mid_R", "P_guard_L", "P_guard_R", "P_lower_L", "P_lower_R",
                 "P_center_top", "P_center_mid", "P_center_bot"):
        e.fitting(node + " | welded collar", p[node], Vector((0, 1, 0)),
                  ((-0.040, 0.018), (-0.022, 0.042), (0.021, 0.042), (0.040, 0.018)),
                  "chrome", 10)


def clip_stage(e, seats):
    for (label, side), (p, n) in seats.items():
        if "snap" in label:
            e.fitting(f"{side} {label} | rubber gasket", p, n, ((-0.018, 0.074), (0.013, 0.074)),
                      "dark")
            e.fitting(f"{side} {label} | captive steel stud", p, n,
                      ((0.006, 0.059), (0.023, 0.064), (0.038, 0.050), (0.046, 0.044)), "chrome")
        else:
            e.fitting(f"{side} {label} | flush clear clip", p, n,
                      ((-0.022, 0.10), (0.014, 0.112), (0.067, 0.097), (0.087, 0.075)),
                      "clip", stretch=1.38)
            e.fitting(f"{side} {label} | recessed thumbscrew", p, n,
                      ((0.058, 0.041), (0.088, 0.049), (0.102, 0.043)), "chrome", 12)
            axis = n.cross(Vector((0, 0, 1))).normalized()
            e.tube(f"{side} {label} | drive slot", [p + 0.103*n - 0.023*axis, p + 0.103*n + 0.023*axis],
                   0.005, "dark", sides=6)
    points = [shell_point(j * 0.80/12 - 0.40, 0.99) - 0.024*shell_normal(j * 0.80/12 - 0.40, 0.99)
              for j in range(13)]
    e.tube("Seated molded forehead bumper", points, 0.069, "dark", sides=12)


def patch(e, name, shape, rows, cols, finish, thickness, skip=None):
    verts = [shape(i/rows, j/cols) for i in range(rows+1) for j in range(cols+1)]
    stride = cols + 1
    faces = [(k, k+1, k+stride+1, k+stride) for i in range(rows) for j in range(cols)
             if not skip or not skip(i, j) for k in [i*stride+j]]
    e.sheet(name, verts, faces, finish, thickness)


def padding_stage(e):
    for title, a, b, top, bottom in (("Crown impact liner", -1.25, 1.25, 0.16, 0.50),
                                      ("Rear occipital liner", 1.82, 4.46, 0.26, 0.95),
                                      ("L cheek pad", -1.22, -0.88, 0.57, 0.94),
                                      ("R cheek pad", 0.88, 1.22, 0.57, 0.94)):
        def shape(u, v):
            theta = (a + (b-a)*v + pi) % tau - pi
            height = top + (bottom-top)*u
            p = shell_point(theta, height)
            return p - (0.075+0.04*sin(pi*u)*sin(pi*v))*shell_normal(theta, height)
        patch(e, title, shape, 8, 16, "foam", 0.085)
    knots = [shell_point(theta, 0.955) - 0.055*shell_normal(theta, 0.955)
             for theta in [((1.69 + j*(tau-3.38)/21 + pi) % tau) - pi for j in range(22)]]
    e.tube("Sculpted rear neck roll", knots, 0.088, "foam", sides=10)


def cup_point(u, v):
    x = (2*v-1) * (0.42 + 0.045*sin(pi*u))
    y = -1.19 - 0.22*sin(pi*u)*sin(pi*v) + 0.13*abs(2*v-1)**2
    z = -0.53 + 0.24*u + 0.055*abs(2*v-1)**2
    return Vector((x, y, z))


def chin_stage(e, seats):
    patch(e, "Ventilated satin white chin cup", cup_point, 8, 20, "cup", 0.042,
          skip=lambda i, j: 3 <= i <= 4 and j in (5, 6, 9, 10, 13, 14))
    patch(e, "Recessed chin cup foam", lambda u, v: cup_point(0.12+u*0.76, 0.03+v*0.94) +
          Vector((0, 0.080, 0)), 6, 12, "foam", 0.035)
    for (label, side), (p, n) in seats.items():
        if "snap" not in label:
            continue
        sign = -1 if side == "L" else 1
        upper = label.startswith("upper")
        start = cup_point(0.78 if upper else 0.20, 0.045 if sign < 0 else 0.955) + Vector((0, 0.017, 0))
        end = p + 0.027*n
        knots = (start, (sign*0.57, -1.13, -0.28 if upper else -0.50),
                 (sign*0.89, -0.98, end.z-0.12), end)
        strap = path(knots, 5)
        def ribbon(u, v):
            i = round(u*(len(strap)-1))
            longitudinal = (strap[min(i+1, len(strap)-1)] - strap[max(0, i-1)]).normalized()
            width = longitudinal.cross(Vector((0, -1, 0))).normalized()
            on_stud = n.cross(longitudinal).normalized()
            if width.dot(on_stud) < 0:
                on_stud.negate()
            width = width.lerp(on_stud, smoothstep(0.70, 1, u)).normalized()
            return strap[i] + (v-0.5)*0.105*width
        patch(e, f"{side} {label} | woven flat webbing", ribbon, len(strap)-1, 1, "strap", 0.018)


def root_collection(scene):
    return scene.collection.children.get(COLLECTION)


def wipe(col):
    for child in list(col.children):
        if child.users == 1 and not child.use_fake_user:
            wipe(child)
            bpy.data.collections.remove(child)
        else:
            col.children.unlink(child)
    for obj in list(col.objects):
        data = obj.data
        if obj.users > 1:
            col.objects.unlink(obj)
        else:
            bpy.data.objects.remove(obj, do_unlink=True)
            if data is not None and not data.users:
                bpy.data.meshes.remove(data)


def ensure_root(colorway, auto_fit, unit_scale, torso_origin):
    if colorway not in COLORWAYS or unit_scale <= 0:
        raise ValueError("Choose a listed colorway and a positive unit_scale")
    scene = bpy.context.scene
    col = root_collection(scene)
    if col is None:
        if bpy.data.collections.get(COLLECTION):
            raise RuntimeError(f"{COLLECTION} belongs to another scene; switch to that scene to rebuild")
        col = bpy.data.collections.new(COLLECTION)
        scene.collection.children.link(col)
        col["colorway"] = colorway
        root = bpy.data.objects.new("Gridiron Pro Helmet v2 | Rig 2 head center", None)
        col.objects.link(root)
        root.empty_display_size = 0.06
        root.location, rotation, root.scale = body_fit(scene, auto_fit, unit_scale, torso_origin)
        root.rotation_mode = "QUATERNION"
        root.rotation_quaternion = rotation
    else:
        if col.users != 1 or col.get("colorway") != colorway:
            raise RuntimeError("Use build_all_staged to change colors on an unshared v2 helmet")
        root = next(o for o in col.objects if o.type == "EMPTY")
    return col, root


def triangle_count(col):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    total = 0
    for obj in col.all_objects:
        if obj.type != "MESH":
            continue
        evaluated = obj.evaluated_get(depsgraph)
        mesh = evaluated.to_mesh()
        try:
            mesh.calc_loop_triangles()
            tris = len(mesh.loop_triangles)
            if tris >= 10_000:
                raise RuntimeError(f"{obj.name}: {tris:,} triangles exceeds the per-mesh budget")
            total += tris
        finally:
            evaluated.to_mesh_clear()
    return total


def build_stage(stage_num, colorway="crimson_chrome", auto_fit=True, *, unit_scale=0.28,
                torso_origin=(0, 0, 0)):
    if stage_num not in range(1, 6):
        raise ValueError("Helmet stages are numbered 1–5")
    bpy.context.view_layer.update()
    col, root = ensure_root(colorway, auto_fit, unit_scale, torso_origin)
    name = STAGES[stage_num - 1]
    stage = next((c for c in col.children if c.get("stage_number") == stage_num), None)
    if stage is None:
        stage = bpy.data.collections.new(name)
        stage["stage_number"] = stage_num
        col.children.link(stage)
    else:
        if stage.users != 1:
            raise RuntimeError(f"{name} is shared by another collection")
        wipe(stage)
    e = PartBuilder(stage, root, colorway)
    if stage_num in (1, 2, 3, 5):
        topology = shell_topology()
        if stage_num == 1:
            shell_stage(e, topology)
        else:
            bvh = BVHTree.FromPolygons(topology[0], topology[1], all_triangles=True)
            {2: cage_stage, 3: clip_stage, 5: chin_stage}[stage_num](e, hardware_layout(bvh))
    else:
        padding_stage(e)
    bpy.context.view_layer.update()
    print(f"[Gridiron v2] {name}: {triangle_count(stage):,} evaluated triangles")
    return stage


def build_all_staged(colorway="crimson_chrome", auto_fit=True, *, unit_scale=0.28,
                     torso_origin=(0, 0, 0)):
    if colorway not in COLORWAYS or unit_scale <= 0:
        raise ValueError("Choose a listed colorway and a positive unit_scale")
    col = root_collection(bpy.context.scene)
    if col is not None:
        if col.users != 1 or not col.get("colorway"):
            raise RuntimeError("Refusing to replace a shared or unmanaged v2 helmet collection")
        wipe(col)
        bpy.data.collections.remove(col)
    for stage in range(1, 6):
        build_stage(stage, colorway, auto_fit, unit_scale=unit_scale, torso_origin=torso_origin)
    col = root_collection(bpy.context.scene)
    total = triangle_count(col)
    print(f"[Gridiron v2] Helmet assembly: {total:,} evaluated triangles (limit < {TRIANGLE_LIMIT:,})")
    if total >= TRIANGLE_LIMIT:
        raise RuntimeError("Helmet assembly exceeds its triangle budget")
    return col


def layer_branch(root):
    yield root
    for child in root.children:
        yield from layer_branch(child)


def export_helmet(output_dir, fmt="FBX"):
    if fmt.upper() != "FBX":
        raise ValueError("Helmet export format must be FBX")
    col = root_collection(bpy.context.scene)
    if not col or {c.get("stage_number") for c in col.children} != set(range(1, 6)):
        raise RuntimeError("Build all five helmet stages before exporting")
    if bpy.context.mode != "OBJECT":
        raise RuntimeError("Set Blender to Object Mode before exporting")
    directory = Path(output_dir).expanduser()
    directory.mkdir(parents=True, exist_ok=True)
    filepath = directory / "Gridiron_Rig2_Helmet_V2.fbx"
    layer = bpy.context.view_layer
    active, selected = layer.objects.active, tuple(bpy.context.selected_objects)
    objects = tuple(col.all_objects)
    helmet_layer = layer.layer_collection.children.get(col.name)
    if helmet_layer is None:
        raise RuntimeError("Helmet collection is not in the active view layer")
    flags = []
    for branch in layer_branch(helmet_layer):
        flags.append((branch, "exclude", branch.exclude))
        flags.append((branch, "hide_viewport", branch.hide_viewport))
        flags.extend((branch.collection, key, getattr(branch.collection, key))
                     for key in ("hide_viewport", "hide_select"))
    flags.extend((obj, key, getattr(obj, key))
                 for obj in objects for key in ("hide_viewport", "hide_select"))
    object_state = []
    try:
        for item, key, _ in flags:
            if getattr(item, key):
                setattr(item, key, False)
        layer.update()
        for obj in objects:
            hidden = obj.hide_get()
            object_state.append((obj, obj.select_get(), hidden))
            if hidden:
                obj.hide_set(False)
        layer.update()
        if triangle_count(col) >= TRIANGLE_LIMIT:
            raise RuntimeError("Helmet assembly exceeds its triangle budget")
        for obj in selected:
            obj.select_set(False)
        for obj in objects:
            obj.select_set(True)
        bpy.ops.export_scene.fbx(filepath=str(filepath), use_selection=True, use_mesh_modifiers=True,
                                 object_types={"EMPTY", "MESH"}, bake_anim=False)
    finally:
        try:
            for obj, was_selected, was_hidden in object_state:
                obj.select_set(was_selected)
                obj.hide_set(was_hidden)
            for obj in selected:
                obj.select_set(True)
            layer.objects.active = active
        finally:
            for item, key, enabled in flags:
                if getattr(item, key) != enabled:
                    setattr(item, key, enabled)
            layer.update()
    return filepath


if __name__ == "__main__":
    build_all_staged()
