"""Gridiron Pro helmet v3. In Blender 5.2, exec this file as __main__ to build.

For live review, load it into a namespace with __name__ set to "gridiron_v3"
and call build_stage(1) through build_stage(5) in separate MCP calls. Call
export_helmet(r"C:\Gridiron\Exports") separately after approving the build.
Hide earlier versions to compare one helmet at a time on the same rig.
"""

from math import cos, exp, pi, sin, tau
from pathlib import Path
import re

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


COLLECTION = "Gridiron_Rig2_Helmet_V3"
STAGES = (
    "GH3 01 | Curved Polycarbonate Shell",
    "GH3 02 | Open-Sightline Facemask Cage",
    "GH3 03 | Clear Clips, Brow Plate & Buckles",
    "GH3 04 | Dark Interior Liner & Pads",
    "GH3 05 | White Chin Cup & Flat Straps",
)
COLORWAYS = {
    "crimson_chrome": ((0.38, 0.012, 0.022, 1), (0.88, 0.34, 0.38, 1)),
    "gridiron_green_gold": ((0.030, 0.21, 0.082, 1), (0.79, 0.52, 0.20, 1)),
    "stealth_black_gold": ((0.022, 0.025, 0.029, 1), (0.79, 0.52, 0.20, 1)),
}
HEAD_SIZE_STUDS = (1.180, 1.180, 1.180)
HEAD_OFFSET_STUDS = (0.0, 1.434, 0.039)
AZIMUTH_STEPS = 72
CROWN_ROWS = 22
HELMET_TOP = 1.48
HELMET_CHIN = -1.01
CROWN_PANEL = ((-0.52, 0.58), (-0.31, 0.36), (0.31, 0.36),
               (0.52, 0.58), (0.31, 0.77), (-0.31, 0.77))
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
    name = f"GH v3 / {colorway} / {label}"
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
        "shell": material(colorway, "Candy polycarbonate", body, 0.15, metal=0.85, coat=1),
        "chrome": material(colorway, "Rose-red chrome cage", chrome, 0.07, metal=0.98),
        "silver": material(colorway, "Brushed silver fasteners", (0.66, 0.70, 0.73, 1), 0.23,
                           metal=0.98, bump=0.08),
        "liner": material(colorway, "Matte black shell interior", (0.006, 0.007, 0.009, 1), 0.87),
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


def shell_edge_angle(theta):
    side = abs(theta)
    return (1.31 + 1.13 * smoothstep(0.34, 1.37, side)
            - 0.41 * smoothstep(1.65, pi, side))


def shell_point(theta, u):
    side = abs(theta)
    a = u * shell_edge_angle(theta)
    sweep = smoothstep(0.58, 0.99, u) * exp(-((side - 1.12) / 0.40)**2)
    x = 1.13 * sin(a) * sin(theta) * (1 + 0.045*cos(a))
    y = 0.08 + 0.13*(1-cos(a)) - (1.39 + 0.11*smoothstep(1.42, pi, side))*sin(a)*cos(theta)
    z = 0.18 + 1.30*cos(a) + 0.06*sin(a)**2*cos(theta)
    y -= 0.28*sweep
    point = Vector((x, y, z))
    surface_direction = Vector((x / 1.13**2, (y - 0.15) / 1.47**2, (z - 0.18) / 1.30**2))
    taper = smoothstep(0.04, 0.24, u)
    ear = 0.039 * exp(-((side - 1.50)/0.24)**2 - ((u - 0.76)/0.135)**2)
    crown = 0.021 * exp(-(theta/0.49)**2 - ((u-0.57)/0.21)**2)
    return point - taper * (ear + crown) * surface_direction.normalized()


def shell_topology():
    verts = [shell_point(0, 0)]
    verts.extend(shell_point(-pi + tau*j/AZIMUTH_STEPS, i/CROWN_ROWS)
                 for i in range(1, CROWN_ROWS+1) for j in range(AZIMUTH_STEPS))

    def idx(i, j):
        return 1+(i-1)*AZIMUTH_STEPS+j%AZIMUTH_STEPS

    faces = [(0, idx(1,j), idx(1,j+1)) for j in range(AZIMUTH_STEPS)]
    faces.extend((idx(i,j), idx(i+1,j), idx(i+1,j+1), idx(i,j+1))
                 for i in range(1,CROWN_ROWS) for j in range(AZIMUTH_STEPS))
    return verts, faces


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
        for label, angle, u in (("temple", 0.87, 0.67), ("jaw", 1.12, 0.87),
                                ("upper snap", 1.32, 0.59), ("lower snap", 1.38, 0.96)):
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

    def sheet(self, name, verts, faces, finish, thickness, offset=0, lining=None):
        obj = self.mesh(name, verts, faces, finish)
        wall = obj.modifiers.new("Molded wall", "SOLIDIFY")
        wall.thickness, wall.offset = thickness, offset
        if lining:
            obj.data.materials.append(self.mats[lining])
            wall.material_offset = wall.material_offset_rim = 1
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


def station(fraction):
    return HELMET_TOP + fraction*(HELMET_CHIN - HELMET_TOP)


def cage_junctions(seats):
    points = {}
    for s, side in ((-1, "L"), (1, "R")):
        for name, xyz in (
            ("brow", (0.90, -1.25, station(0.39))),
            ("mouth_upper", (0.82, -1.40, station(0.665))),
            ("mouth_lower", (0.77, -1.46, station(0.725))),
            ("chin", (0.64, -1.48, station(0.965))),
        ):
            points[f"{name}_{side}"] = Vector((s*xyz[0], xyz[1], xyz[2]))
        for name in ("temple", "jaw"):
            p, n = seats[name, side]
            points[f"{name}_{side}"] = p + 0.037*n
    return points


def conformal_panel(e, name, polygon, finish, lift, *, rings=4, perimeter=5):
    center = tuple(sum(p[i] for p in polygon)/len(polygon) for i in range(2))
    samples = [tuple(a+(b-a)*j/perimeter for a,b in zip(start,end))
               for start,end in zip(polygon, polygon[1:]+polygon[:1]) for j in range(perimeter)]

    def surface(uv):
        return shell_point(*uv) + lift*shell_normal(*uv)

    verts = [surface(center)] + [surface(tuple(a+(b-a)*i/rings for a,b in zip(center,uv)))
                                  for i in range(1,rings+1) for uv in samples]
    n = len(samples)
    area = sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(samples,samples[1:]+samples[:1]))
    faces = [(0, j+1, (j+1)%n+1) for j in range(n)]
    faces += [(1+i*n+j, 1+(i+1)*n+j, 1+(i+1)*n+(j+1)%n, 1+i*n+(j+1)%n)
              for i in range(rings-1) for j in range(n)]
    if area > 0:
        faces = [tuple(reversed(f)) for f in faces]
    return e.mesh(name, verts, faces, finish)


def inset_outline(poly, ratio):
    center = tuple(sum(p[i] for p in poly)/len(poly) for i in range(2))
    return [tuple(c + ratio*(a-c) for c,a in zip(center,uv)) for uv in poly]


def shell_stage(e, topology):
    verts, faces = topology
    e.sheet("01 | Smooth ovoid quad shell", verts, faces, "shell", 0.058, offset=-1, lining="liner")
    conformal_panel(e, "Wide hexagonal flex panel | dark perimeter seam",
                    CROWN_PANEL, "dark", 0.010, rings=5)
    conformal_panel(e, "Wide hexagonal flex panel | candy crimson insert",
                    inset_outline(CROWN_PANEL, 0.90), "shell", 0.017, rings=5)
    for s, side in ((-1, "L"), (1, "R")):
        profile = [(s*1.26,0.68), (s*1.72,0.66), (s*1.66,0.85), (s*1.39,0.91)]
        # Small corner chamfers preserve the tapered-sided port without a sharp reflection.
        bezel = [tuple((1-t)*a+t*b for a,b in zip(start,end))
                 for start,end in zip(profile,profile[1:]+profile[:1]) for t in (0.08,0.92)]
        conformal_panel(e, f"{side} tapered trapezoid ear bezel", bezel, "dark", 0.010,
                        rings=3, perimeter=3)
        conformal_panel(e, f"{side} recessed ear port insert", inset_outline(bezel,0.72), "liner",
                        0.016, rings=3, perimeter=3)
        for i in range(2):
            a, u = 1.59+0.29*i, 0.47+0.03*i
            slot = [(s*(a-0.105),u+0.020), (s*(a+0.088),u-0.025),
                    (s*(a+0.124),u-0.003), (s*(a-0.073),u+0.040)]
            conformal_panel(e, f"{side} swept dark intake {i+1}", slot, "dark", 0.011,
                            rings=2, perimeter=3)


def cage_stage(e, seats):
    p = cage_junctions(seats)
    crown_rail = Vector((0, -1.47, station(0.39)))
    chin_rail = Vector((0, -1.68, station(0.98)))
    outer = [crown_rail, p["brow_R"], p["mouth_upper_R"], p["mouth_lower_R"], p["chin_R"],
             chin_rail, p["chin_L"], p["mouth_lower_L"], p["mouth_upper_L"], p["brow_L"]]
    e.tube("Closed full-height perimeter | two lateral sightline struts",
           path(outer, 7, loop=True, tension=0.56), 0.043, "chrome")
    for name, pos, height in (("mouth_upper", -1.65, 0.665), ("mouth_lower", -1.69, 0.725)):
        e.tube(f"Unbroken {name.replace('_', ' ')} rail",
               path([p[f"{name}_L"], (0, pos, station(height)), p[f"{name}_R"]], 9),
               0.041, "chrome")
    for side in ("L", "R"):
        e.tube(f"{side} sweep to temple mount", path([p[f"brow_{side}"], p[f"temple_{side}"]], 6),
               0.043, "chrome")
        e.tube(f"{side} sweep to jaw mount", path([p[f"mouth_lower_{side}"], p[f"jaw_{side}"]], 6),
               0.043, "chrome")
        for name in ("brow", "mouth_upper", "mouth_lower"):
            e.fitting(f"{side} {name} | welded collar", p[f"{name}_{side}"], Vector((0,1,0)),
                      ((-0.041,0.019),(-0.020,0.043),(0.021,0.043),(0.040,0.019)), "chrome", 10)


def clip_stage(e, seats):
    for (label, side), (p, n) in seats.items():
        if "snap" in label:
            e.fitting(f"{side} {label} | black quick-release buckle", p, n,
                      ((-0.012,0.075),(0.009,0.089),(0.042,0.081),(0.055,0.066)), "dark", 8, 1.42)
            e.fitting(f"{side} {label} | release button", p, n,
                      ((0.049,0.035),(0.064,0.031)), "strap", 8)
        else:
            e.fitting(f"{side} {label} | flush clear clip", p, n,
                      ((-0.022, 0.10), (0.014, 0.112), (0.067, 0.097), (0.087, 0.075)),
                      "clip", stretch=1.38)
            e.fitting(f"{side} {label} | recessed thumbscrew", p, n,
                      ((0.058, 0.041), (0.088, 0.049), (0.102, 0.043)), "silver", 12)
            axis = n.cross(Vector((0, 0, 1))).normalized()
            e.tube(f"{side} {label} | drive slot", [p + 0.103*n - 0.023*axis, p + 0.103*n + 0.023*axis],
                   0.005, "dark", sides=6)
    brow_plate = [(-0.33,0.94), (-0.27,0.86), (0.27,0.86), (0.33,0.94),
                  (0.26,1.003), (-0.26,1.003)]
    conformal_panel(e, "Prominent centered black brow plate", brow_plate, "dark", 0.021,
                    rings=4, perimeter=4)
    points = [shell_point(theta, 0.987) + 0.003*shell_normal(theta, 0.987)
              for theta in [-0.26 + j*0.52/12 for j in range(13)]]
    e.tube("Black molded nose bumper on brow edge", points, 0.059, "dark", sides=10)
    for s in (-1,1):
        theta = s*0.21
        e.fitting("Brow plate silver fastener", shell_point(theta,0.929), shell_normal(theta,0.929),
                  ((0.015,0.025),(0.033,0.022)), "silver", 10)


def patch(e, name, shape, rows, cols, finish, thickness, skip=None):
    verts = [shape(i/rows, j/cols) for i in range(rows+1) for j in range(cols+1)]
    stride = cols + 1
    faces = [(k, k+1, k+stride+1, k+stride) for i in range(rows) for j in range(cols)
             if not skip or not skip(i, j) for k in [i*stride+j]]
    e.sheet(name, verts, faces, finish, thickness)


def padding_stage(e):
    for title, a, b, top, bottom in (("Crown impact liner", -1.40, 1.40, 0.07, 0.96),
                                      ("Rear occipital liner", 1.38, 4.91, 0.16, 0.96),
                                      ("L cheek pad", -1.71, -0.84, 0.60, 0.95),
                                      ("R cheek pad", 0.84, 1.71, 0.60, 0.95)):
        def shape(u, v):
            theta = (a + (b-a)*v + pi) % tau - pi
            height = top + (bottom-top)*u
            p = shell_point(theta, height)
            return p - (0.075+0.04*sin(pi*u)*sin(pi*v))*shell_normal(theta, height)
        patch(e, title, shape, 8, 16, "foam", 0.115)
    knots = [shell_point(theta, 0.955) - 0.055*shell_normal(theta, 0.955)
             for theta in [((1.69 + j*(tau-3.38)/21 + pi) % tau) - pi for j in range(22)]]
    e.tube("Sculpted rear neck roll", knots, 0.088, "foam", sides=10)


def cup_point(u, v):
    x = (2*v-1)*(0.54 + 0.065*sin(pi*u))
    y = -1.36 - 0.18*sin(pi*u)*sin(pi*v) + 0.20*abs(2*v-1)**2
    z = -0.93 + 0.39*u + 0.107*abs(2*v-1)**2
    return Vector((x, y, z))


def chin_stage(e, seats):
    patch(e, "Full-height satin white chin cup with side vents", cup_point, 9, 22, "cup", 0.043,
          skip=lambda i, j: 3 <= i <= 5 and j in (3,4,7,8,13,14,17,18))
    patch(e, "Recessed chin cup foam", lambda u, v: cup_point(0.12+u*0.76, 0.13+v*0.74) +
          Vector((0, 0.080, 0)), 6, 12, "foam", 0.035)
    for i, side in ((0,"L"),(1,"R")):
        e.tube(f"{side} black chin cup bumper", [cup_point(j/10, 0.025+i*0.95)
                                                for j in range(11)], 0.044, "dark", sides=9)
    for (label, side), (p, n) in seats.items():
        if "snap" not in label:
            continue
        sign = -1 if side == "L" else 1
        upper = label.startswith("upper")
        start = cup_point(0.79 if upper else 0.23, 0.035 if sign < 0 else 0.965)
        end = p + 0.029*n
        pad = shell_point(sign*1.08, 0.78 if upper else 0.93)
        pad += 0.027*shell_normal(sign*1.08, 0.78 if upper else 0.93)
        knots = [start, (sign*0.69, -1.16, -0.48 if upper else -0.75), pad, end]
        strap = path(knots, 5, tension=0.32)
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
        root = bpy.data.objects.new("Gridiron Pro Helmet v3 | Rig 2 head center", None)
        col.objects.link(root)
        root.empty_display_size = 0.06
        root.location, rotation, root.scale = body_fit(scene, auto_fit, unit_scale, torso_origin)
        root.rotation_mode = "QUATERNION"
        root.rotation_quaternion = rotation
    else:
        if col.users != 1 or col.get("colorway") != colorway:
            raise RuntimeError("Use build_all_staged to change colors on an unshared v3 helmet")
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
            bvh = BVHTree.FromPolygons(*topology)
            {2: cage_stage, 3: clip_stage, 5: chin_stage}[stage_num](e, hardware_layout(bvh))
    else:
        padding_stage(e)
    bpy.context.view_layer.update()
    print(f"[Gridiron v3] {name}: {triangle_count(stage):,} evaluated triangles")
    return stage


def build_all_staged(colorway="crimson_chrome", auto_fit=True, *, unit_scale=0.28,
                     torso_origin=(0, 0, 0)):
    if colorway not in COLORWAYS or unit_scale <= 0:
        raise ValueError("Choose a listed colorway and a positive unit_scale")
    col = root_collection(bpy.context.scene)
    if col is not None:
        if col.users != 1 or not col.get("colorway"):
            raise RuntimeError("Refusing to replace a shared or unmanaged v3 helmet collection")
        wipe(col)
        bpy.data.collections.remove(col)
    for stage in range(1, 6):
        build_stage(stage, colorway, auto_fit, unit_scale=unit_scale, torso_origin=torso_origin)
    col = root_collection(bpy.context.scene)
    total = triangle_count(col)
    print(f"[Gridiron v3] Helmet assembly: {total:,} evaluated triangles (limit < {TRIANGLE_LIMIT:,})")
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
    filepath = directory / "Gridiron_Rig2_Helmet_V3.fbx"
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
