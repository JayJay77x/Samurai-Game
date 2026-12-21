SETTINGS = {
    "Concrete": (19, 0.022, 0.53, 0.25, 0.15),
    "Ground": (16, 0.026, 0.5, 0.30, 0.13),
    "Seat": (72, 0.009, 0.35, 0.14, 0.18),
    "Steel": (63, 0.010, 0.30, 0.22, 0.22),
    "Canopy": (48, 0.010, 0.32, 0.22, 0.24),
    "Gold": (58, 0.008, 0.28, 0.19, 0.22),
    "Post": (56, 0.008, 0.27, 0.20, 0.25),
    "Pad": (90, 0.013, 0.49, 0.26, 0.22),
    "Binding": (110, 0.012, 0.45, 0.20, 0.19),
    "Seam": (134, 0.009, 0.46, 0.18, 0.15),
    "Paint": (39, 0.009, 0.42, 0.12, 0.14),
}


def detail(tree, shader, key, color, rough):
    turf = key.startswith("Turf") or key == "Apron"
    config = (23, 0.031, 0.60, 0.52, 0.12) if turf else SETTINGS.get(key)
    if config is None:
        return
    scale, depth, strength, tint, roughness_range = config
    for node in list(tree.nodes):
        if node != shader and node.type != "OUTPUT_MATERIAL":
            tree.nodes.remove(node)

    def node(kind, label, x, y):
        result = tree.nodes.new(kind)
        result.label = label
        result.location = (x, y)
        return result

    def socket(sockets, ident):
        return next(item for item in sockets if item.identifier == ident)

    def feed(source, target, ident):
        tree.links.new(source, socket(target.inputs, ident))

    if turf or key == "Paint":
        geometry = node("ShaderNodeNewGeometry", "Continuous field coordinates", -1050, 210)
        position = socket(geometry.outputs, "Position")
    else:
        coord = node("ShaderNodeTexCoord", "Stud-space coordinates", -1050, 210)
        position = socket(coord.outputs, "Object")

    def noise(label, frequency, y):
        result = node("ShaderNodeTexNoise", label, -800, y)
        socket(result.inputs, "Scale").default_value = frequency
        socket(result.inputs, "Detail").default_value = 2.5
        feed(position, result, "Vector")
        return socket(result.outputs, "Fac")

    grain = noise("Surface grain", scale, -180)
    wear = noise("Broad wear and tint", 0.22 if turf else 1.6, 210)
    relief = grain
    if turf:
        cells = node("ShaderNodeTexVoronoi", "Blade clumps", -800, -520)
        cells.feature = "DISTANCE_TO_EDGE"
        socket(cells.inputs, "Scale").default_value = 26
        feed(position, cells, "Vector")
        mix = node("ShaderNodeMath", "Broken relief", -510, -260)
        mix.operation = "MULTIPLY"
        tree.links.new(grain, mix.inputs[0])
        tree.links.new(cells.outputs[0], mix.inputs[1])
        relief = mix.outputs[0]
    elif key in {"Pad", "Binding"}:
        weave = node("ShaderNodeTexBrick", "Staggered fabric threads", -800, -520)
        weave.offset = 0.5
        for ident, value in (
            ("Scale", 95), ("Brick Width", 0.8), ("Row Height", 0.36), ("Mortar Size", 0.07),
        ):
            socket(weave.inputs, ident).default_value = value
        # Brick textures use XY; fold height into Y so threads remain visible on the sleeve.
        tilt = node("ShaderNodeVectorMath", "Weave projection", -1030, -320)
        tilt.operation = "ADD"
        tree.links.new(position, tilt.inputs[0])
        xyz = node("ShaderNodeSeparateXYZ", "Sleeve height", -1320, -510)
        tree.links.new(position, xyz.inputs[0])
        height = node("ShaderNodeCombineXYZ", "Thread direction", -1120, -510)
        tree.links.new(xyz.outputs[2], height.inputs[1])
        tree.links.new(height.outputs[0], tilt.inputs[1])
        feed(tilt.outputs[0], weave, "Vector")
        mix = node("ShaderNodeMath", "Softened thread relief", -510, -260)
        mix.operation = "MULTIPLY"
        tree.links.new(grain, mix.inputs[0])
        tree.links.new(weave.outputs[1], mix.inputs[1])
        relief = mix.outputs[0]

    ramp = node("ShaderNodeValToRGB", "Color variation", -290, 220)
    for element, position, gain in zip(ramp.color_ramp.elements, (0.20, 0.80), (1 - tint, 1 + tint)):
        element.position = position
        element.color = tuple(min(1.0, v * gain) for v in color[:3]) + (1,)
    tree.links.new(wear, ramp.inputs[0])
    feed(ramp.outputs[0], shader, "Base Color")

    spread = node("ShaderNodeMapRange", "Wear roughness", -290, -30)
    socket(spread.inputs, "To Min").default_value = max(0.0, rough - roughness_range)
    socket(spread.inputs, "To Max").default_value = min(1.0, rough + roughness_range)
    feed(wear, spread, "Value")
    feed(spread.outputs[0], shader, "Roughness")

    bump = node("ShaderNodeBump", "Micro relief", -290, -350)
    socket(bump.inputs, "Strength").default_value = strength
    socket(bump.inputs, "Distance").default_value = depth
    feed(relief, bump, "Height")
    feed(bump.outputs[0], shader, "Normal")
