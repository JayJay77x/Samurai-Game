# Gridiron showcase stadium (Studio Edit mode)

This upgrades `Workspace.GridironShowcaseStage`, the showcase backdrop, not the
Park or match fields. Work on a local copy of the place, outside Play/Run mode.

- Existing showcase: run `09_editable_turf_and_paint.luau`,
  `10_stadium_rim_lights.luau`, and `11_padded_goalposts.luau` in order. They
  require the existing turf, stadium canopy, and goalpost, respectively.
- Fresh showcase: run the numbered chunks `01`–`08` in order, then `09`–`11`.
  Do not re-run the old rebuild chunks on an authored stage just to apply the
  upgrades. Chunk `01` now preserves existing stage children, including turf
  geometry, scene markers, and artwork.
- To tune the grass and paint, edit the attributes on
  `TurfField.TurfConfig` and rerun `09`. `StripeCount` (1–28) groups the
  existing bands; `LightGrass`, `DarkGrass`, `GrassVariation` (0–0.30),
  `PaintColor`, and `SidelineWidth` (0.20–1 stud) control the finish.
- The rim lamps supplement `Floodlights` without changing it. The sleeve
  follows the existing goalpost base, without moving the uprights.

Run `lune run f11/stage/check_chunks.luau` from the repository root to verify
LF sizes, outer and embedded Luau compilation, and reruns in Lune's Roblox
model. This does not render the place or replace a Studio visual check.
