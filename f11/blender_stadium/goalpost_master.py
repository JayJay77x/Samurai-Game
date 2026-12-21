from math import cos, pi, sin, tau

from mathutils import Vector

HEIGHT = 10.2
SPAN = 18.6
PAD_HEIGHT = 6.8
UPRIGHT_TOP = 29.7
SETBACK = 3.2


def build(api, group, sections=("base", "neck", "uprights"), origin=(0, 0, 0),
          facing=1, prefix="Goalpost"):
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
                points.append((r * cos(theta), SETBACK + r * sin(theta), z))
        mesh(name, points, quads(len(profile), sides), finish, smooth=True)

    if "base" in sections:
        # Rounded annular foam: the opening exposes the mast instead of capping it.
        sleeve("OchreSleeve", [(0.47, 0.08), (0.90, 0.08), (0.99, 0.18), (1.00, 0.32),
                              (1.00, 6.38), (0.99, 6.56), (0.91, 6.72), (0.77, PAD_HEIGHT),
                              (0.54, PAD_HEIGHT), (0.45, 6.73), (0.42, 6.60), (0.42, 0.08),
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
                start_z = PAD_HEIGHT + 0.013 - max(0, radius - 0.77) * 0.53
                end_z = PAD_HEIGHT + 0.013 - max(0, end - 0.77) * 0.53
                tube(f"Stitch_{j}_{k}", (radius * cos(theta), SETBACK + radius * sin(theta), start_z),
                     (end * cos(theta), SETBACK + end * sin(theta), end_z), 0.011, "Seam", 6)
        tube("CoverSeam", (0.99, SETBACK, 0.27), (0.99, SETBACK, 6.48), 0.022, "Seam", 8)
        tube("MastFoot", (0, SETBACK, 0.02), (0, SETBACK, 6.9), 0.36)

    if "neck" in sections:
        bend = 1.15
        centers = [(0, SETBACK, 6.75)]
        for step in range(17):
            angle = step * pi / 32
            centers.append((0, SETBACK - bend + bend * cos(angle), HEIGHT - bend + bend * sin(angle)))
        centers.append((0, 0, HEIGHT))
        swept("RolledGooseneck", centers, 0.36)
        tube("Crossbar", (-SPAN / 2 - 0.30, 0, HEIGHT), (SPAN / 2 + 0.30, 0, HEIGHT), 0.28)
        tube("WeldCollar", (0, 0.21, HEIGHT), (0, 0.32, HEIGHT), 0.38)
        for sign in (-1, 1):
            x = sign * SPAN / 2
            tube(f"UprightSocket_{sign}", (x, 0, HEIGHT), (x, 0, HEIGHT + 0.48), 0.29)

    if "uprights" in sections:
        for sign in (-1, 1):
            x = sign * SPAN / 2
            tube(f"Upright_{sign}", (x, 0, HEIGHT + 0.15), (x, 0, UPRIGHT_TOP), 0.22)
            tube(f"Cap_{sign}", (x, 0, UPRIGHT_TOP - 0.06), (x, 0, UPRIGHT_TOP + 0.04), 0.234)
            tube(f"RibbonTie_{sign}", (x, 0, UPRIGHT_TOP - 0.19), (x, 0, UPRIGHT_TOP - 0.13), 0.24,
                 "Seam", 16)
            verts = []
            for i in range(13):
                t = i / 12
                for j in range(2):
                    verts.append((x + sign * (0.18 + t * 1.5),
                                  0.07 + 0.19 * sin(t * tau * 1.15 + 0.55 * j) * t,
                                  UPRIGHT_TOP - 0.15 - t * 0.36 - j * (0.29 - t * 0.08)))
            mesh(f"WindRibbon_{sign}", verts, [(k, k + 1, k + 3, k + 2)
                                               for k in range(0, 24, 2)], "Gold", smooth=True)
