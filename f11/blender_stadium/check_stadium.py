import os
from pathlib import Path
import runpy
import tempfile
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
root = source_path.resolve().parent
order = (1, 2, 3, 8, 9, 4, 5, 10, 6)
stage_files = {index: next(root.glob(f"{index:02d}_*.py")) for index in order}
stages = [stage_files[index] for index in order]
export = root / "07_export_fbx.py"
for path in sorted(root.glob("*.py")):
    raw = path.read_bytes()
    assert b"\r" not in raw and len(raw) < 8000, path.name
    compile(raw, str(path), "exec")
    print(f"{path.name}: {len(raw)} LF bytes; Python compile OK")


def run(path):
    runpy.run_path(str(path), run_name="__main__")


original = bpy.context.window.scene
original_objects = tuple(original.objects)
text_block = bpy.data.texts.load(str(stages[0]))
try:
    synthetic = str(root / "Synthetic.blend" / text_block.name)
    exec(compile(text_block.as_string(), synthetic, "exec"), {"__file__": synthetic})
    assert bpy.data.scenes["GridironStadium"].collection.children.get("Gridiron_01") is not None
finally:
    bpy.data.texts.remove(text_block)
for path in stages:
    run(path)
scene = bpy.data.scenes["GridironStadium"]
assert tuple(scene["RobloxOrigin"]) == (0, 220, 4000)
before = {group.name: tuple(sorted(obj.name for obj in group.objects))
          for group in scene.collection.children}
assert len(before) == len(order) and all(before[f"Gridiron_{i:02d}"] for i in order if i != 1)
paint = scene.collection.children["Gridiron_10"]
assert not scene.collection.children["Gridiron_05"].objects.get("YardLine_Foreground")
assert any(obj.name.startswith("TurfBlade_Paint_") for obj in paint.objects)
assert any(obj.name.startswith("TurfBlade_Turf") for obj in paint.objects)
assert all(len(obj.data.polygons) <= 8000 for obj in paint.objects)
for i in range(1, 7):
    assert f"Mast_{i:02d}_BraceA_0_0" in before["Gridiron_08"]
    rail = scene.collection.children["Gridiron_09"].objects[f"HeadFrame_{i:02d}_MountRails"]
    assert any(mod.type == "ARRAY" and mod.count == 3 for mod in rail.modifiers)
    assert f"Tower_{i:02d}_Housing" in before["Gridiron_04"]
assert not any("_Pylon_" in name or "_Outrigger_" in name for name in before["Gridiron_04"])
field = scene.collection.children["Gridiron_05"]
art = bpy.data.objects.new("ArtBot_Reserved", None)
field.objects.link(art)
shared = field.objects["FarGoal_OchreSleeve"]
original.collection.objects.link(shared)
try:
    run(stage_files[5])
except RuntimeError as error:
    assert "shared" in str(error)
else:
    raise AssertionError("A shared stage object was accepted for rebuilding.")
assert original.objects.get(shared.name) == shared
original.collection.objects.unlink(shared)
for path in stages:
    run(path)
after = {group.name: tuple(sorted(obj.name for obj in group.objects if obj != art))
         for group in scene.collection.children}
assert before == after and field.objects.get(art.name) == art
assert tuple(original.objects) == original_objects
assert bpy.context.window.scene == original
assert not any("logo" in obj.name.lower() for obj in scene.objects)
assert tuple(round(v, 2) for v in field.objects["FarGoal_Crossbar"].location) == (0, 180, 9.75)
assert tuple(round(v, 2) for v in field.objects["NearGoal_Crossbar"].location) == (0, -180, 9.75)
def post_meshes(prefix):
    return {obj.name.removeprefix(prefix): len(obj.data.polygons)
            for obj in field.objects if obj.name.startswith(prefix)}


assert post_meshes("FarGoal_") == post_meshes("NearGoal_")
assert "RolledGooseneck" in post_meshes("FarGoal_")
assert tuple(round(v, 2) for v in field.objects["TurfBand_01"].location) == (0, -172.5, -0.5)
assert len([obj for obj in field.objects if obj.name.startswith("TurfBand_")]) == 24
with bpy.context.temp_override(scene=scene, view_layer=scene.view_layers[0]):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    expected_tri_count = sum(sum(len(p.vertices) - 2 for p in obj.evaluated_get(depsgraph).data.polygons)
                             for obj in scene.objects if obj.type == "MESH")

with tempfile.TemporaryDirectory(prefix="Gridiron Stadium ") as folder:
    scene["ExportDirectory"] = folder
    file = Path(folder) / "GridironStadium.fbx"
    source_layer = scene.view_layers[0]
    bowl_layer = source_layer.layer_collection.children["Gridiron_02"]
    layers_before = tuple(layer.name for layer in scene.view_layers)
    view_layer_before = bpy.context.window.view_layer
    try:
        for excluded in (False, True):
            bowl_layer.exclude = excluded
            run(export)
            assert file.is_file() and file.stat().st_size > 0
            assert bpy.context.window.scene == original
            assert bpy.context.window.view_layer == view_layer_before
            assert bpy.data.scenes.get("GridironExportTemp") is None
            assert bowl_layer.exclude == excluded
            assert tuple(layer.name for layer in scene.view_layers) == layers_before
    finally:
        bowl_layer.exclude = False
    validation = bpy.data.scenes.new("GridironImportValidation")
    bpy.context.window.scene = validation
    try:
        assert bpy.ops.import_scene.fbx(filepath=os.fspath(file)) == {"FINISHED"}
        assert len(validation.objects) > 4
        bounds = [obj.matrix_world @ vertex.co for obj in validation.objects
                  if obj.type == "MESH" for vertex in obj.data.vertices]
        assert 2.8 < max(v.x for v in bounds) - min(v.x for v in bounds) < 5
        assert 4.99 < max(v.y for v in bounds) - min(v.y for v in bounds) < 5.01
        tri_count = 0
        for obj in validation.objects:
            assert obj.type == "MESH" and len(obj.data.materials) == 1
            obj.data.calc_loop_triangles()
            tris = len(obj.data.loop_triangles)
            assert 0 < tris < 20000
            tri_count += tris
        assert tri_count == expected_tri_count
    finally:
        bpy.context.window.scene = original
        bpy.data.scenes.remove(validation)
print(f"Stadium check: {len(order)} stages rerun, unrelated objects preserved, two FBX exports; "
      f"reimported {tri_count} triangles at expected scale")
