# Gridiron PBR gear catalogs

In the Gridiron place (113912396823399), run the numbered chunks in Studio
**Edit mode** after installing the existing cosmetics scripts and PR #4 UI.
No chunk edits `DataManager` or publishes the place.

1. `01_outfits_catalog.luau`: resolves live PBR assets as catalog entries.
2. `02_gear_geometry.luau`: sizes and binds isolated helmet, cleat and ball meshes.
3. `03_gear_preview.luau`: shares outfit, face and equipment application with previews.
4. `04_face_preferences.luau`: installs independent face-choice persistence.
5. `05_cosmetics_server.luau`: extends the existing catalog and equip routes.
6. `06_qa_match_ball.luau`: uses the selected ball in the installed QA match arena.
7. `07_gear_view.luau`: installs the shared catalog preview and equip UI.
8. `08_myplayer_look.luau`: adds an Outfits, Faces & Gear panel to MyPlayer Look.
9. `09_store_locker.luau`: adds live gear preview and a Locker mode inside the
   existing Store & Locker screen.
10. `10_store_preview_refresh.luau`: restores the selected preview during Store
    and Locker viewport refreshes.

Then run `f17_hair/01_build_athletic_hair.luau` and
`f17_hair/02_wire_athletic_hair.luau`. The latter puts the five cuts first in
the existing Look hair picker and registers them for the Store and Locker.

Clothing entries need both nonempty classic clothing templates. A complete
hook kit holds both templates under its named PBR asset. Faces use a Decal;
equipment uses MeshParts, with optional named attachment anchors. Cleat assets
can provide Left/Right subassemblies (also LeftFoot/RightFoot,
LeftCleat/RightCleat, or LeftShoe/RightShoe), or one shoe to use for both feet.
Missing assets are resolved as unavailable, not published as selectable rows.
Legacy non-PBR outfits and hair continue through their existing catalog.

`GetFreeCosmetics` returns `Outfits`, `Faces`, `Helmets`, `Cleats`, and
`Balls` alongside the legacy data. Use `EquipCosmetic` with category and ID.
For a local preview, call `GridironCosmetics.GearPreview.Apply(rig, category, id)`
or, for a viewport football, `GearPreview.CloneBall(id, frame)`. The reply and
equip attributes identify the server-confirmed choice. The face ID is stored separately
in `GridironFaceChoice_v1`; Studio does not read or write that live DataStore.

From the repo root run `lune run f17_gear_catalog/verify.mock.luau` for byte
and compile checks, including assembled source, and mocked catalog, equip,
persistence, size-clamp and preview checks. These are not visual checks.
