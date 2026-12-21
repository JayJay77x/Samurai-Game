# F17 athletic hair

In Roblox Studio **Edit** mode, run these chunks in order after installing the
existing cosmetics catalog, equipment utility, and CosmeticsServer:

1. `01_build_athletic_hair.luau` builds Low Taper Fade, Short Waves, Cornrow
   Braids, Sculpted Short Locs, and Curly Top from stock-head cross sections,
   without marketplace assets or uploading meshes.
2. `02_wire_athletic_hair.luau` registers them in `Hairs` and at the front of
   `CatalogMeta.HairOrder`, preserving old cuts and IDs. Run it **after** any
   other chunk that installs or replaces `CatalogMeta`, `HairEquipUtil`, or
   `CosmeticsServer`. The shared gear UI consumes these catalog entries for
   MyPlayer Look, Locker and Store; neither hair chunk edits
   `StarterGui.GridironUI` or DataManager.

From the repo root, run `lune run f17_hair/verify.mock.luau` to check chunk
limits, compilation, repeat installation, and the equip path. The Lune mock
does not render. To check fit in Studio, choose each style on the R15 rig with
`Head` using a `SpecialMesh(Head)` at `1.22` and inspect the front hairline,
temples, crown, and nape from multiple angles in the close-up viewport. Do not
save or publish the place to Roblox without owner approval.
