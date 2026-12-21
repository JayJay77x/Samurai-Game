from pathlib import Path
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

from collections import defaultdict
import os

MAX_TRIANGLES = 19000
MESH_STAGES = {2, 3, 4, 5, 8, 9, 10}


def mesh_groups(scene):
    groups = defaultdict(list)
    for obj in sorted(scene.objects, key=lambda item: item.name):
        stage = obj.get(api.STAGE_KEY)
        if obj.type != "MESH" or not obj.get(api.OWNER) or stage not in MESH_STAGES:
            continue
        if len(obj.data.materials) != 1:
            raise RuntimeError(f"{obj.name}: generated mesh must have exactly one material.")
        groups[(stage, obj.data.materials[0].name)].append(obj)
    if {stage for stage, _ in groups} != MESH_STAGES:
        raise RuntimeError("Run construction stages 01-05 plus 08-10 before exporting.")
    return groups


def pack(collection, name, objects, depsgraph):
    vertices, faces, smoothing = [], [], []
    index = 1

    def flush():
        data = bpy.data.meshes.new(f"{name}_{index:02d}")
        data[api.OWNER] = True
        data.from_pydata(vertices, [], faces)
        data.update()
        data.materials.append(objects[0].data.materials[0])
        for polygon, smooth in zip(data.polygons, smoothing):
            polygon.use_smooth = smooth
        obj = bpy.data.objects.new(data.name, data)
        collection.objects.link(obj)
        print(f"[Gridiron] {obj.name}: {len(faces)} triangles")

    for obj in objects:
        evaluated = obj.evaluated_get(depsgraph)
        data = evaluated.data
        data.calc_loop_triangles()
        triangles = data.loop_triangles
        if len(triangles) > MAX_TRIANGLES:
            raise RuntimeError(f"{obj.name} exceeds {MAX_TRIANGLES} triangles.")
        if faces and len(faces) + len(triangles) > MAX_TRIANGLES:
            flush()
            vertices, faces, smoothing = [], [], []
            index += 1
        offset = len(vertices)
        vertices.extend(evaluated.matrix_world @ vertex.co for vertex in data.vertices)
        faces.extend(tuple(offset + v for v in tri.vertices) for tri in triangles)
        smoothing.extend(data.polygons[tri.polygon_index].use_smooth for tri in triangles)
    if faces:
        flush()


def export():
    source = api.scene()
    groups = mesh_groups(source)
    output = source.get("ExportDirectory") or os.environ.get("GRIDIRON_EXPORT_DIR") or "//GridironExports"
    if output.startswith("//") and not bpy.data.filepath:
        raise RuntimeError("Save the .blend or set an absolute ExportDirectory on GridironStadium.")
    directory = Path(bpy.path.abspath(output)).expanduser().resolve()
    directory.mkdir(parents=True, exist_ok=True)
    output_file = directory / "GridironStadium.fbx"
    window = bpy.context.window
    if window is None:
        raise RuntimeError("Run from Blender's Text Editor or blender --background.")
    previous, previous_layer = window.scene, window.view_layer
    temporary = bpy.data.scenes.new("GridironExportTemp")
    try:
        evaluation_layer = source.view_layers.new("GridironExportEvaluation")
        try:
            with bpy.context.temp_override(scene=source, view_layer=evaluation_layer):
                depsgraph = bpy.context.evaluated_depsgraph_get()
                for (stage, finish), objects in sorted(groups.items()):
                    pack(temporary.collection, f"Stage{stage:02d}_{finish}", objects, depsgraph)
        finally:
            source.view_layers.remove(evaluation_layer)
        window.scene = temporary
        result = bpy.ops.export_scene.fbx(
            filepath=str(output_file), check_existing=False, object_types={"MESH"},
            use_selection=False, bake_anim=False, axis_forward="-Z", axis_up="Y",
            global_scale=0.01, apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE",
            mesh_smooth_type="FACE", path_mode="AUTO",
        )
        if result != {"FINISHED"}:
            raise RuntimeError(f"FBX export returned {result}.")
        print(f"[Gridiron] Exported {output_file}")
    finally:
        window.scene = previous
        window.view_layer = previous_layer
        for obj in list(temporary.objects):
            data = obj.data
            bpy.data.objects.remove(obj, do_unlink=True)
            if data.users == 0:
                bpy.data.meshes.remove(data)
        bpy.data.scenes.remove(temporary)


export()
