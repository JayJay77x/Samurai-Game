from math import cos, pi, sin, tau

from mathutils import Vector

def build(api, group, sections=("base", "neck", "uprights"), origin=(0, 0, 0),
          facing=1, prefix="Goalpost"):
    dim = api.dim
    height = dim.CROSSBAR_TOP - dim.CROSSBAR_RADIUS
    span = dim.UPRIGHT_CLEAR + 2 * dim.UPRIGHT_RADIUS
    pad_height = dim.PAD_HEIGHT
    upright_top = dim.CROSSBAR_TOP + dim.UPRIGHT_EXTENSION
    setback = dim.POST_SETBACK
    def point(point):
        x, y, z = point
        return (origin[0] + facing * x, origin[1] + facing * y, origin[2] + z)

    def mesh(name, points, faces, finish, smooth=False):
        obj = api.mesh(group, f"{prefix}_{name}", [point(v) for v in points], faces, (0, 0, 0), finish)
        if smooth:
            for poly in obj.data.polygons:
                poly.use_smooth = len(poly.vertices) == 4
        return obj

    def tube(name, start, end, radius, finish="Post", sides=32):
        return api.cylinder(group, f"{prefix}_{name}", point(start), point(end), radius, finish, sides)

    def swept(name, centers, radius, finish="Post", sides=32):
        points = []
        centers = [Vector(p) for p in centers]
        for i, center in enumerate(centers):
            tangent = (centers[min(i + 1, len(centers) - 1)] - centers[max(i - 1, 0)]).normalized()
            u = Vector((1, 0, 0)) if abs(tangent.x) < 0.9 else Vector((0, 1, 0))
            v = tangent.cross(u).normalized()
            u = v.cross(tangent).normalized()
            for k in range(sides):
                theta = k * tau / sides
                points.append(center + radius * (cos(theta) * u + sin(theta) * v))
        faces = quads(len(centers), sides)
        end = len(points) - sides
        faces.extend((tuple(reversed(range(sides))), tuple(range(end, end + sides))))
        mesh(name, points, faces, finish, smooth=True)

    def quads(rings, sides):
        return [(a * sides + k, a * sides + (k + 1) % sides,
                 (a + 1) * sides + (k + 1) % sides, (a + 1) * sides + k)
                for a in range(rings - 1) for k in range(sides)]

    def sleeve(name, profile, finish, folds=False):
        sides = 64
        points = []
        for radius, z in profile:
            for k in range(sides):
                theta = k * tau / sides
                ripple = (0.012 * cos(theta * 8) + 0.007 * sin(theta * 13)) if folds else 0
                r = radius + ripple
                points.append((r * cos(theta), setback + r * sin(theta), z * pad_height / 6.8))
        mesh(name, points, quads(len(profile), sides), finish, smooth=True)

    if "base" in sections:
        # Rounded annular foam: the opening exposes the mast instead of capping it.
        sleeve("OchreSleeve", [(0.47, 0.08), (0.90, 0.08), (0.99, 0.18), (1.00, 0.32),
                              (1.00, 6.38), (0.99, 6.56), (0.91, 6.72), (0.77, 6.8),
                              (0.54, 6.8), (0.45, 6.73), (0.42, 6.60), (0.42, 0.08),
                              (0.47, 0.08)], "Pad", folds=True)
        for label, radius, z in (("Foot", 0.977, 0.22), ("Shoulder", 0.968, 6.58),
                                 ("Opening", 0.456, 6.71)):
            sleeve(f"{label}Piping", [(radius + 0.022 * cos(k * tau / 8),
                                       z + 0.022 * sin(k * tau / 8))
                                      for k in range(9)], "Binding")
        for j in range(8):
            theta = j * tau / 8
            # Radial stitched folds around the rolled fabric shoulder.
            for k in range(5):
                radius = 0.56 + k * 0.079
                end = radius + 0.042
                start_z = pad_height + 0.013 - max(0, radius - 0.77) * 0.53
                end_z = pad_height + 0.013 - max(0, end - 0.77) * 0.53
                tube(f"Stitch_{j}_{k}", (radius * cos(theta), setback + radius * sin(theta), start_z),
                     (end * cos(theta), setback + end * sin(theta), end_z), 0.011, "Seam", 6)
        tube("CoverSeam", (0.99, setback, 0.27), (0.99, setback, pad_height - 0.28), 0.022, "Seam", 8)
        tube("MastFoot", (0, setback, 0.02), (0, setback, pad_height + 0.1), dim.POST_RADIUS)

    if "neck" in sections:
        bend = 1.15
        centers = [(0, setback, pad_height - 0.05)]
        for step in range(17):
            angle = step * pi / 32
            centers.append((0, setback - bend + bend * cos(angle), height - bend + bend * sin(angle)))
        centers.append((0, 0, height))
        swept("RolledGooseneck", centers, dim.POST_RADIUS)
        tube("Crossbar", (-span / 2 - 0.2, 0, height), (span / 2 + 0.2, 0, height), dim.CROSSBAR_RADIUS)
        tube("WeldCollar", (0, 0.21, height), (0, 0.32, height), 0.28)
        for sign in (-1, 1):
            x = sign * span / 2
            tube(f"UprightSocket_{sign}", (x, 0, height), (x, 0, height + 0.48), 0.21)

    if "uprights" in sections:
        for sign in (-1, 1):
            x = sign * span / 2
            tube(f"Upright_{sign}", (x, 0, dim.CROSSBAR_TOP), (x, 0, upright_top), dim.UPRIGHT_RADIUS)
            tube(f"Cap_{sign}", (x, 0, upright_top - 0.06), (x, 0, upright_top), dim.UPRIGHT_RADIUS + 0.01)
            tube(f"RibbonTie_{sign}", (x, 0, upright_top - 0.19), (x, 0, upright_top - 0.13), 0.185,
                 "Seam", 16)
            verts = []
            for i in range(13):
                t = i / 12
                for j in range(2):
                    verts.append((x + sign * (0.18 + t * 1.5),
                                  0.07 + 0.19 * sin(t * tau * 1.15 + 0.55 * j) * t,
                                  upright_top - 0.15 - t * 0.36 - j * (0.29 - t * 0.08)))
            mesh(f"WindRibbon_{sign}", verts, [(k, k + 1, k + 3, k + 2)
                                               for k in range(0, 24, 2)], "Gold", smooth=True)
