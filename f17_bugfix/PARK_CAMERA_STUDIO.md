# Park camera: Studio install, rollback, and Play diagnostics

Stop Play before installing or restoring chunks. These orders assume the Home
UI and the existing f11 stage and camera API are already installed.

| Source | Apply in Studio Edit mode |
| --- | --- |
| Home `37c4267` | `f17_hub/07_stage_and_viewport.luau` → `07b_responsive_and_hover.luau` → `08_hub_controller_patch.luau` |
| Rig 2 `ffbabc7` | `f11/stage/06_showcase_rig_and_camera_markers.luau` → `08_showcase_camera_client.luau` → `09_rig2_showcase_stance.luau` |
| PR #12 | `f17_bugfix/00_fix_floating_character_p0.luau` → `03_park_camera_handoff.luau` |

Run any older chunk that replaces or repositions `ShowcaseRig`, including
`f17_screens/17_disable_harness_and_tune_backdrop.luau`, before the Rig 2 row.

## Rollback

- **Remove `03`, keep P0:** Reapply Home `07`, then Rig 2 `06` → `08` → `09`, then PR #12 `00`. Do not apply `03`. Rig 2 `06` must follow Home `07`, which repositions the clone.
- **Remove P0 camera changes, keep `03`:** Reapply Rig 2 `08`, then PR #12 `03`. P0's Rig 2 guard itself made no instance changes to the raycast-grounded clone.
- **Remove both camera patches:** Reapply Home `07`, then Rig 2 `06` → `08` → `09`. Do not reapply `00` or `03`.

These orders restore script sources and the Rig 2 placement; they do not undo
older P0 spawn coordinates. Restore a pre-apply Studio save if those coordinates
also need to be reverted. Removing the handoff can reproduce the blank Park view.

## Play diagnostic

Start Play on the **client**. Paste `diag_home_rig2_camera.client.luau` into
the client Command Bar and enter Park, then return Home while it samples.
It prints 40 lines at about 4 Hz plus a completion line. It does not install
anything, write to game state, request streaming, or leave callbacks behind.

- **Home and return:** `Enabled=true Root.Visible=true`, `Scriptable`,
  `ownerHint=hub+rig2-orbit`, `Rig2=true`, `stanceEnabled=true` and chest
  movement across samples. Both sole gaps should be near zero; the rig root
  sits higher by design. The player-to-camera distance can be large on Home.
- **Park:** `Root.Visible=false`, `Custom`, the current player's Humanoid as
  the camera subject, `ownerHint=gameplay`, and a normal gameplay zoom
  distance. The local Park Courts count should become nonzero as courts load;
  it need not equal the server count when streaming is enabled.

The ownership hint uses the installed flags and observed camera state. Roblox
does not expose the identity of the last script to assign a camera property.
A missing turf hit or instance can be reported as `n/a` or `nil`.
