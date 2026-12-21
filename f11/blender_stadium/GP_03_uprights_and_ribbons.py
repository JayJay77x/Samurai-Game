from pathlib import Path
import runpy

import bpy

script = globals().get("__file__")
space = bpy.context.space_data
if space and space.type == "TEXT_EDITOR" and space.text and space.text.filepath:
    script = space.text.filepath
if not script:
    raise RuntimeError("Open this script from the extracted source folder, not a new text block.")
path = Path(bpy.path.abspath(script)).resolve().with_name("goalpost_inspection.py")
runpy.run_path(str(path))["run"](3)
