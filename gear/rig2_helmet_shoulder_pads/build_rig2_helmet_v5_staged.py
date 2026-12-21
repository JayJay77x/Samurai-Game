r"""Gridiron Pro helmet v5. In Blender 5.2, exec this file as __main__ to build.

For live review, load it into a namespace with __name__ set to "gridiron_v5"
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
from mathutils.geometry import delaunay_2d_cdt


COLLECTION = "Gridiron_Rig2_Helmet_V5"
STAGES = (
    "GH5 01 | Curved Polycarbonate Shell",
    "GH5 02 | Open-Sightline Facemask Cage",
    "GH5 03 | Clear Clips, Brow Plate & Buckles",
    "GH5 04 | Dark Interior Liner & Pads",
    "GH5 05 | White Chin Cup & Flat Straps",
)
COLORWAYS = {
    "crimson_chrome": ((0.47, 0.009, 0.027, 1), (0.76, 0.098, 0.158, 1)),
    "gridiron_green_gold": ((0.030, 0.21, 0.082, 1), (0.79, 0.52, 0.20, 1)),
    "stealth_black_gold": ((0.022, 0.025, 0.029, 1), (0.79, 0.52, 0.20, 1)),
}
HEAD_SIZE_STUDS = (1.180, 1.180, 1.180)
HEAD_OFFSET_STUDS = (0.0, 1.434, 0.039)
HEAD_RADIUS_STUDS = HEAD_SIZE_STUDS[0] / 2
JAW_RIM_RELIEF = 0.025 / HEAD_RADIUS_STUDS
CHEEK_FOAM_RELIEF = 0.060 / HEAD_RADIUS_STUDS
CROWN_LINER_RELIEF = 0.080 / HEAD_RADIUS_STUDS
BROW_RAIL_FRACTIONS = (0.307, 0.365)
AZIMUTH_STEPS = 60
CROWN_ROWS = 18
HELMET_TOP = 1.48
HELMET_CHIN = -1.01
CROWN_PANEL = ((-0.76, 0.56), (-0.50, 0.23), (0.50, 0.23),
               (0.76, 0.56), (0.47, 0.76), (-0.47, 0.76))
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
             texture="Noise", bump=0, flake=False):
    name = f"GH v5 / {colorway} / {label}"
    if mat := bpy.data.materials.get(name):
        return mat
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = color
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    for socket, value in (
        ("Base Color", color), ("Roughness", roughness), ("Metallic", metal),
        ("Coat Weight", coat), ("Coat Roughness", 0.14 if flake else 0.075),
        ("Specular IOR Level", 0.50),
        ("Transmission Weight", transmission),
    ):
        if (target := bsdf.inputs.get(socket)) is not None:
            target.default_value = value
    if bump:
        coord = nodes.new("ShaderNodeTexCoord")
        noise = nodes.new("ShaderNodeTex" + texture)
        noise.inputs["Scale"].default_value = 270 if flake else 95 if texture == "Voronoi" else 120
        vector = coord.outputs["Generated"]
        if metal and coat == 0:
            brush = nodes.new("ShaderNodeVectorMath")
            brush.operation = "MULTIPLY"
            brush.inputs[1].default_value = (2.8, 0.16, 2.8)
            links.new(vector, brush.inputs[0])
            vector = brush.outputs["Vector"]
        relief = nodes.new("ShaderNodeBump")
        relief.inputs["Strength"].default_value = bump
        relief.inputs["Distance"].default_value = 0.00024 if flake else 0.0016
        links.new(vector, noise.inputs["Vector"])
        links.new(noise.outputs["Distance" if texture == "Voronoi" else "Fac"], relief.inputs["Height"])
        links.new(relief.outputs["Normal"], bsdf.inputs["Normal"])
        if flake:
            if "Coat Tint" in bsdf.inputs:
                bsdf.inputs["Coat Tint"].default_value = tuple(0.72+0.28*c for c in color[:3]) + (1,)
            variation = nodes.new("ShaderNodeMapRange")
            variation.inputs["To Min"].default_value = 0.20
            variation.inputs["To Max"].default_value = 0.29
            links.new(noise.outputs["Distance"], variation.inputs["Value"])
            links.new(variation.outputs["Result"], bsdf.inputs["Roughness"])
    return mat


def materials(colorway):
    body, chrome = COLORWAYS[colorway]
    return {
        "shell": material(colorway, "Candy polycarbonate", body, 0.24, metal=0.66, coat=0.78,
                          texture="Voronoi", bump=0.27, flake=True),
        "chrome": material(colorway, "Candy chrome cage", chrome, 0.13, metal=0.91, coat=0.50),
        "silver": material(colorway, "Brushed silver fasteners", (0.66, 0.70, 0.73, 1), 0.23,
                           metal=0.98, bump=0.08),
        "liner": material(colorway, "Matte black shell interior", (0.006, 0.007, 0.009, 1), 0.87),
        "dark": material(colorway, "Recess and gasket", (0.015, 0.017, 0.021, 1), 0.54),
        "clip": material(colorway, "Water-clear polycarbonate", (0.96, 0.99, 1, 1), 0.085,
                         transmission=1, coat=0.35),
        "cup": material(colorway, "Satin white molded cup", (0.84, 0.86, 0.83, 1), 0.32, coat=0.32),
        "foam": material(colorway, "Textured EVA lining", (0.022, 0.023, 0.025, 1), 0.78,
                         texture="Voronoi", bump=0.55),
        "strap": material(colorway, "Woven graphite nylon", (0.053, 0.058, 0.063, 1), 0.66,
                          texture="Voronoi", bump=0.35),
    }


def smoothstep(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def shell_edge_angle(theta):
    side = abs(theta)
    return (1.16 + 1.30*smoothstep(0.40, 1.37, side)
            + 0.14*exp(-((side-1.31)/0.26)**2)
            - 0.38*smoothstep(1.65, pi, side))


def shell_point(theta, u):
    side = abs(theta)
    a = u*shell_edge_angle(theta)
    cheek = smoothstep(0.50, 0.98, u)*exp(-((side-1.13)/0.41)**2)
    x = 1.13*sin(a)*sin(theta)*(1+0.055*cos(a))
    y = 0.08 + 0.096*(1-cos(a)) - (1.43 + 0.064*smoothstep(1.42, pi, side))*sin(a)*cos(theta)
    z = 0.18 + 1.30*cos(a) + 0.035*sin(a)**2*cos(theta)
    point = Vector((x, y-0.35*cheek, z))
    jaw = smoothstep(0.74, 0.97, u)*smoothstep(0.62, 0.90, side)*(1-smoothstep(1.32, 1.63, side))
    return point + JAW_RIM_RELIEF*jaw*point.normalized()


def rounded_polygon(poly, chamfer=0.08, spans=3):
    corners = [tuple((1-t)*a+t*b for a,b in zip(start,end))
               for start,end in zip(poly,poly[1:]+poly[:1]) for t in (chamfer,1-chamfer)]
    return [tuple(a+(b-a)*i/spans for a,b in zip(start,end))
            for start,end in zip(corners,corners[1:]+corners[:1]) for i in range(spans)]


def inside(uv, poly):
    x,y = uv
    return sum((a[1]>y)!=(b[1]>y) and x < a[0]+(b[0]-a[0])*(y-a[1])/(b[1]-a[1])
               for a,b in zip(poly,poly[1:]+poly[:1])) % 2


def cut_tessellation(points, holes):
    points = [p for p in points if not any(inside(p, loop) for loop in holes)]
    edges = []
    for loop in holes:
        start = len(points)
        edges.extend((start+i, start+(i+1)%len(loop)) for i in range(len(loop)))
        points.extend(loop)
    uv, _, faces, *_ = delaunay_2d_cdt([Vector(p) for p in points], edges, [], 0, 1e-6, False)
    result = []
    for f in faces:
        p = tuple(sum(uv[j][i] for j in f)/len(f) for i in range(2))
        if not any(inside(p, loop) for loop in holes):
            a,b,c = [uv[j] for j in f]
            orientation = (b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x)
            result.append(tuple(f if orientation>0 else reversed(f)))
    return uv, result


def shell_topology():
    ports = [("Flex crown", rounded_polygon(CROWN_PANEL), "shell", 0.024)]
    for s, side in ((-1,"L"), (1,"R")):
        vent = [(s*x,y) for x,y in ((0.99,0.47),(1.11,0.441),(1.25,0.470),
                                     (1.65,0.476),(1.31,0.510),(1.13,0.527))]
        ear = [(s*x,y) for x,y in ((1.27,0.768),(1.53,0.730),(1.60,0.770),(1.42,0.812))]
        ports += [(f"{side} single swept temple vent", rounded_polygon(vent,0.08,2), "liner", 0.090),
                  (f"{side} small tapered ear opening", rounded_polygon(ear,0.14,2), None, 0.070)]
    top = 0.05
    grid = [(-pi+tau*j/AZIMUTH_STEPS, top+(1-top)*i/CROWN_ROWS)
            for i in range(CROWN_ROWS+1) for j in range(AZIMUTH_STEPS+1)]
    uv, tris = cut_tessellation(grid, [p[1] for p in ports])
    verts = [shell_point(0,0)]
    normals = [Vector((0,0,1))]
    remap, angles, crown = [], {}, []
    for theta,u in uv:
        theta = -pi if abs(abs(theta)-pi)<1e-5 else theta
        key = (round(theta,5), round(u,5))
        if key not in angles:
            angles[key] = len(verts)
            verts.append(shell_point(theta,u))
            normals.append(shell_normal(theta,u))
            if abs(u-top)<1e-5:
                crown.append((theta,angles[key]))
        remap.append(angles[key])
    faces = [tuple(remap[i] for i in reversed(tri)) for tri in tris]
    ring = [idx for _,idx in sorted(crown)]
    faces.extend((0,idx,ring[(j+1)%len(ring)]) for j,idx in enumerate(ring))
    return verts,faces,ports,normals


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
        for label, angle, u in (("temple", 0.92, 0.724), ("jaw", 1.07, 0.907),
                                ("upper snap", 1.21, 0.665), ("lower snap", 1.47, 0.946)):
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
    for s,side in ((-1,"L"), (1,"R")):
        for name,xyz in (
            ("brow_top", (0.70,-1.16,station(BROW_RAIL_FRACTIONS[0]))),
            ("brow_bottom", (0.66,-1.18,station(BROW_RAIL_FRACTIONS[1]))),
            ("mouth_top", (0.52,-1.29,station(0.663))),
            ("mouth_bottom", (0.48,-1.32,station(0.718))),
            ("chin_corner", (0.39,-1.31,station(0.973))),
            ("mouth_top_outer", (0.81,-1.18,station(0.660))),
            ("mouth_bottom_outer", (0.79,-1.20,station(0.713))),
            ("chin_corner_outer", (0.67,-1.09,station(0.930))),
        ):
            points[name,side] = Vector((s*xyz[0],xyz[1],xyz[2]))
        for mount, label, height in (
            ("temple", "brow_top", 0.059), ("temple", "brow_bottom", -0.058),
            ("jaw", "mouth_top", 0.072), ("jaw", "mouth_bottom", -0.033),
            ("jaw", "chin_corner", -0.082),
        ):
            p,n = seats[mount,side]
            long,_ = hardware_axes(n,side)
            points[label+"_seat",side] = p+0.034*n+height*long
    return points


def inset_outline(poly, ratio):
    center = tuple(sum(p[i] for p in poly)/len(poly) for i in range(2))
    return [tuple(c+ratio*(a-c) for c,a in zip(center,uv)) for uv in poly]


def inset_point(uv, depth):
    return shell_point(*uv)-depth*shell_normal(*uv)


def port_strip(e, name, rings, finish, thickness):
    n = len(rings[0])
    faces = [(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j)
             for i in range(len(rings)-1) for j in range(n)]
    e.sheet(name,[p for ring in rings for p in ring],faces,finish,thickness)


def shell_stage(e, topology):
    verts,faces,ports,normals = topology
    shell = e.sheet("Continuous curved shell with actual apertures", verts, faces, "shell", 0.043,
                    offset=-1, lining="liner")
    shell.data.normals_split_custom_set_from_vertices(normals)
    for i,(label,poly,finish,depth) in enumerate(ports):
        crown = i == 0
        inner = inset_outline(poly,0.92 if crown else 0.82 if finish else 0.94)
        shoulders = [inset_point(p,0.005) for p in poly]
        lip = [inset_point(p,depth+0.006) for p in inner]
        if crown:
            foot = [inset_point(p,depth+0.006) for p in inset_outline(poly,0.87)]
            rise = [inset_point(p,-0.012) for p in inner]
            port_strip(e,label+" | recessed seam gasket",[shoulders,lip,foot],"dark",0.014)
            port_strip(e,label+" | raised molded edge",[foot,rise],"shell",0.018)
        else:
            port_strip(e,label+" | recessed dark wall",[shoulders,lip],"liner",0.013)
        if finish:
            if not crown:
                inner = inset_outline(poly,0.84)
            n = len(inner)
            center = tuple(sum(p[k] for p in inner)/n for k in range(2))
            ratios = (0.25,0.50,0.75,1)
            rings = [inset_outline(inner,r) for r in ratios]
            surface = lambda r: -0.012-0.020*(1-r*r) if crown else depth+0.006
            coords = [inset_point(center,surface(0))] + [
                inset_point(p,surface(r)) for r,ring in zip(ratios,rings) for p in ring]
            faces = [(0,j+1,(j+1)%n+1) for j in range(n)]
            faces += [(1+k*n+j,1+(k+1)*n+j,1+(k+1)*n+(j+1)%n,1+k*n+(j+1)%n)
                       for k in range(len(rings)-1) for j in range(n)]
            signed = sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(inner,inner[1:]+inner[:1]))
            if signed>0:
                faces = [tuple(reversed(f)) for f in faces]
            e.sheet(label+(" | domed flex panel" if crown else " | dark recessed floor"),
                    coords,faces,finish,0.018)


def cage_stage(e, seats):
    p = cage_junctions(seats)
    specs = (("brow_top",BROW_RAIL_FRACTIONS[0],-1.30,0.041),
             ("brow_bottom",BROW_RAIL_FRACTIONS[1],-1.31,0.039),
             ("mouth_top",0.663,-1.38,0.041),("mouth_bottom",0.718,-1.41,0.041),
             ("chin_corner",0.98,-1.38,0.043))
    for name,fraction,depth,radius in specs:
        joints = [p[name,"L"], (0,depth,station(fraction)), p[name,"R"]]
        if name.startswith("brow"):
            bend = (0.87,-0.93,station(fraction-0.018))
            joints = [(-bend[0],bend[1],bend[2]), *joints, bend]
        else:
            joints = [p[name+"_outer","L"], *joints, p[name+"_outer","R"]]
            return_z = station(fraction+(-0.088 if name == "chin_corner" else 0.009))
            bend = (0.89,-0.92,return_z)
            joints = [(-bend[0],bend[1],bend[2]), *joints, bend]
        joints = [p[name+"_seat","L"], *joints, p[name+"_seat","R"]]
        e.tube(name.replace("_"," ")+" | continuous left-to-right",
               path(joints,5 if name.startswith("brow") else 4,tension=0.63),
               radius,"chrome", sides=10)
    for s,side in ((-1,"L"), (1,"R")):
        nodes = [p[name,side] for name in ("brow_top","brow_bottom","mouth_top","mouth_bottom","chin_corner")]
        e.tube(f"{side} inset lateral eye strut", path(nodes,4,tension=0.44),0.038,"chrome")
        joints = [p["mouth_top_outer",side], p["mouth_bottom_outer",side],
                  (s*0.77,-1.21,station(0.837)), p["chin_corner_outer",side]]
        e.tube(f"{side} curved outer cheek return",path(joints,4,tension=0.53),
               0.039,"chrome",sides=9)


def hardware_axes(n, side):
    s = 1 if side == "R" else -1
    tangent = Vector((s*0.20, 0.70, 0.71))
    long = (tangent-n*tangent.dot(n)).normalized()
    return long,n.cross(long)


def oval_clamp(e, name, p, n, side):
    long,wide = hardware_axes(n,side)
    profile = ((-0.026,0.151,0.091),(0.017,0.157,0.099),(0.066,0.146,0.090),
               (0.085,0.112,0.073),(0.080,0.058,0.056),(0.051,0.053,0.051),
               (-0.026,0.052,0.051))
    steps = 20
    verts = [p+z*n+a*cos(tau*j/steps)*long+
             b*(0.92+0.10*cos(tau*j/steps))*sin(tau*j/steps)*wide
             for z,a,b in profile for j in range(steps)]
    faces = [(i*steps+j, i*steps+(j+1)%steps, ((i+1)%len(profile))*steps+(j+1)%steps,
              ((i+1)%len(profile))*steps+j) for i in range(len(profile)) for j in range(steps)]
    e.mesh(name+" | oval clear clamp with countersink",verts,faces,"clip")
    e.fitting(name+" | recessed silver screw",p,n,
                 ((-0.025,0.034),(0.043,0.034),(0.053,0.051),
                  (0.065,0.050),(0.069,0.039)),"silver",16)
    e.tube(name+" | screw drive slot", [p+0.070*n-0.025*wide,p+0.070*n+0.025*wide],
           0.0035,"liner",sides=6)


def cam_lock(e, name, p, n, side, release):
    long,wide = hardware_axes(n,side)
    outline = rounded_polygon([(-1,-1),(1,-1),(1,1),(-1,1)],0.17,1)
    profile = ((-0.024,0.110,0.061),(0.018,0.114,0.064),(0.057,0.101,0.054),
               (0.064,0.086,0.046))
    verts = [p+z*n+x*a*long+y*b*wide for z,a,b in profile for x,y in outline]
    steps = len(outline)
    faces = [(i*steps+j,i*steps+(j+1)%steps,(i+1)*steps+(j+1)%steps,(i+1)*steps+j)
             for i in range(len(profile)-1) for j in range(steps)]
    faces += [tuple(reversed(range(steps))),tuple(range((len(profile)-1)*steps,len(profile)*steps))]
    e.mesh(name+" | flush rectangular cam lock",verts,faces,"liner")
    for i,t in enumerate((-0.039,0.006,0.046),1):
        e.tube(f"{name} | cam rib {i}",[p+0.065*n+t*long-0.043*wide,p+0.065*n+t*long+0.043*wide],
               0.006,"dark",sides=6)
    if release:
        pin = p+0.045*n+0.076*long
        e.tube(name+" | captive silver hinge pin",[pin-0.054*wide,pin+0.054*wide],
               0.014,"silver",sides=10)
        outline = rounded_polygon([(0.05,-0.037),(0.205,-0.041),
                                   (0.215,0.025),(0.052,0.037)],0.16,2)
        verts = [p+x*long+y*wide+(0.041+0.19*(x-0.052))*n for x,y in outline]
        e.sheet(name+" | molded quick-release pull tab",verts,
                [tuple(range(len(outline)))],"liner",0.030)


def clip_stage(e, seats):
    for (label,side),(p,n) in seats.items():
        name = f"{side} {label}"
        if "snap" in label:
            cam_lock(e,name,p,n,side,release=label.startswith("upper"))
        else:
            oval_clamp(e,name,p,n,side)
    plate = [(-0.32,0.923),(-0.255,0.856),(0.255,0.856),(0.32,0.923),
             (0.26,0.991),(-0.26,0.991)]
    outline = rounded_polygon(plate,0.13,3)
    center = (0,0.924)
    verts = [inset_point(center,-0.019)] + [inset_point(p,-0.020) for p in outline]
    e.sheet("Black molded brow plate",verts,[(0,(j+1)%len(outline)+1,j+1)
            for j in range(len(outline))],"liner",0.021)
    points = [inset_point((theta,0.982),-0.004)
              for theta in [-0.25+j*0.50/14 for j in range(15)]]
    e.tube("Low-profile black forehead bumper",points,0.043,"dark",sides=10)


def patch(e, name, shape, rows, cols, finish, thickness, skip=None):
    verts = [shape(i/rows, j/cols) for i in range(rows+1) for j in range(cols+1)]
    stride = cols + 1
    faces = [(k, k+1, k+stride+1, k+stride) for i in range(rows) for j in range(cols)
             if not skip or not skip(i, j) for k in [i*stride+j]]
    e.sheet(name, verts, faces, finish, thickness)


def keep_clear(point, clearance_studs, radius):
    minimum = 1+clearance_studs/HEAD_RADIUS_STUDS+radius
    return max(point.length,minimum)*point.normalized()


def padding_stage(e):
    pads = [("Brow sweatband", -0.55,0.55,0.84,0.954,0.071,0.0,0.015),
            ("L jaw cushion",-1.23,-0.88,0.62,0.94,0.114,CHEEK_FOAM_RELIEF,0.020),
            ("R jaw cushion",0.88,1.23,0.62,0.94,0.114,CHEEK_FOAM_RELIEF,0.020)]
    for j in range(5):
        theta = 1.58+j*0.78
        pads.append((f"Separate occipital / crown foam rib {j+1}",theta,theta+0.59,
                     0.19 if j%2 else 0.25,0.86,0.087,CROWN_LINER_RELIEF,0.020))
    thickness = 0.061
    for name,a,b,top,bottom,depth,relief,reserve in pads:
        def shape(t,v):
            theta = (a+(b-a)*v+pi)%tau-pi
            u = top+(bottom-top)*t
            crown = sin(pi*t)**0.65*sin(pi*v)**0.64
            rib = 0.010*cos(6*tau*t)*sin(pi*v)**2
            point = inset_point((theta,u),0.059+max(0.028,depth-relief)*crown+rib)
            return keep_clear(point,reserve,thickness/2+0.014)
        patch(e,name,shape,6,6,"foam",thickness)
    rim = [keep_clear(inset_point((-pi+j*tau/AZIMUTH_STEPS,0.987),0.014),0.015,0.024)
           for j in range(AZIMUTH_STEPS)]
    e.tube("Continuous narrow black rubber opening edge",rim,0.024,"dark",loop=True,sides=8)
    rear = [keep_clear(inset_point((((a+pi)%tau)-pi,0.953),0.048),0.018,0.064)
            for a in [1.63+j*(tau-3.26)/24 for j in range(25)]]
    e.tube("Separate padded occipital collar",rear,0.064,"foam",sides=10)


def cup_point(u,v):
    s = 2*v-1
    return Vector((s*(0.51+0.066*sin(pi*u)),
                   -1.201-0.169*sin(pi*u)*sin(pi*v)+0.16*s*s,
                   -0.927+0.41*u+0.11*s*s+0.018*sin(pi*u)))


def chin_stage(e, seats):
    grille = [(i/9,j/20) for i in range(10) for j in range(21)]
    vents = [[(0.48+0.24*cos(tau*j/20), v+0.086*sin(tau*j/20)+tilt*cos(tau*j/20))
              for j in range(20)] for v,tilt in ((0.246,-0.033),(0.754,0.033))]
    uv,faces = cut_tessellation(grille,vents)
    center = [cup_point(*p) for p in uv]
    e.sheet("Smooth satin chin cup | two actual oval ventilation holes",center,
            [tuple(reversed(f)) for f in faces],"cup",0.049)
    for i,side in ((0,"L"),(1,"R")):
        e.tube(f"{side} black rubber cup bumper",
               [cup_point(j/11,0.024+i*0.952)+Vector((0,0.016,0)) for j in range(12)],
               0.041,"dark",sides=10)
    patch(e,"Thick chin cup contact pad behind shell",
          lambda u,v: cup_point(0.16+u*0.68,0.39+v*0.22)+Vector((0,0.070,0)),
          6,6,"foam",0.040)
    for (label,side),(p,n) in seats.items():
        if "snap" not in label:
            continue
        s = 1 if side == "R" else -1
        upper = label.startswith("upper")
        u = 0.76 if upper else 0.25
        start = cup_point(u,0.035 if s < 0 else 0.965)+Vector((0,0.021,0))
        long,_ = hardware_axes(n,side)
        end = p+0.029*n-0.057*long
        if upper:
            uv_guides = [(s*0.87,0.902),(s*1.06,0.791)]
        else:
            uv_guides = [(s*0.91,0.979),(s*1.22,0.966)]
        knots = [start]+[inset_point(uv,-0.041) for uv in uv_guides]+[end]
        strap = path(knots,6,tension=0.46)
        def ribbon(u,v):
            i = round(u*(len(strap)-1))
            direction = (strap[min(i+1,len(strap)-1)]-strap[max(0,i-1)]).normalized()
            bias = Vector((s*0.54,-0.8,0.08)).lerp(n,smoothstep(0.35,1,u))
            width = direction.cross(bias).normalized()
            return strap[i]+(v-0.5)*0.109*width
        patch(e,f"{side} {label} | tight woven strap",ribbon,len(strap)-1,1,"strap",0.015)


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
        root = bpy.data.objects.new("Gridiron Pro Helmet v5 | Rig 2 head center", None)
        col.objects.link(root)
        root.empty_display_size = 0.06
        root.location, rotation, root.scale = body_fit(scene, auto_fit, unit_scale, torso_origin)
        root.rotation_mode = "QUATERNION"
        root.rotation_quaternion = rotation
    else:
        if col.users != 1 or col.get("colorway") != colorway:
            raise RuntimeError("Use build_all_staged to change colors on an unshared v5 helmet")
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
    print(f"[Gridiron v5] {name}: {triangle_count(stage):,} evaluated triangles")
    return stage


def build_all_staged(colorway="crimson_chrome", auto_fit=True, *, unit_scale=0.28,
                     torso_origin=(0, 0, 0)):
    if colorway not in COLORWAYS or unit_scale <= 0:
        raise ValueError("Choose a listed colorway and a positive unit_scale")
    col = root_collection(bpy.context.scene)
    if col is not None:
        if col.users != 1 or not col.get("colorway"):
            raise RuntimeError("Refusing to replace a shared or unmanaged v5 helmet collection")
        wipe(col)
        bpy.data.collections.remove(col)
    for stage in range(1, 6):
        build_stage(stage, colorway, auto_fit, unit_scale=unit_scale, torso_origin=torso_origin)
    col = root_collection(bpy.context.scene)
    total = triangle_count(col)
    print(f"[Gridiron v5] Helmet assembly: {total:,} evaluated triangles (limit < {TRIANGLE_LIMIT:,})")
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
    filepath = directory / "Gridiron_Rig2_Helmet_V5.fbx"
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
