# Gridiron — R15 actions and park polish

Place: **113912396823399**. In Studio edit mode, paste each numbered file into the
command bar and execute it in order:

1. `01_r15_footwork.luau` — left/right juke, spin and stiff arm.
2. `02_r15_air_ball_score.luau` — reverse hurdle, one-hand catch, QB release and TD fist pump.
3. `03_install_r15_actions.luau` — wire the frames into the existing R15 builder,
   `ReplicatedStorage.GridironAnimations` and `MatchActionAnimator`.
4. `04_hide_play_debug_labels.luau` — disable animation debug displays in Workspace
   and install a Play-mode guard in `StarterPlayerScripts`.
5. `05_park_courts_and_got_next.luau` — repaint all eight f15 courts and ground,
   mark and identify the spots. Existing queue prompts stay on their original pads;
   additional slot markers expose metadata, not new queue logic.
6. `06_sunset_boulevard.luau` — warm the ambient light and boulevard lamps,
   disable global bloom and color correction.
7. `07_walkable_shops.luau` — open f15 boardwalk shells and ground
   `Workspace.Map.CityCenter.Shops` fittings when the f3 CityCenter is installed.

Requires the existing `anim/` or `f2/rig/` animation install and the f15 park.
The animation preview dummy is disabled; the existing Alt-key harness is still
available in Studio. Use existing MatchAction dispatch for `QBThrow` / `PassBall`
and `TDCelebration` / `Touchdown`. Studio previews use the new sequences, while
existing live asset overrides are preserved. Roblox temporary keyframe IDs are
Studio-only; live playback of the new keyframes requires owner-provided published
animation IDs. These chunks do not publish anything.

From the repo root, run `lune run f17_park_anim/verify.mock.luau`. This checks
the byte ceiling, outer and embedded compilation, both installed animation
variants, and repeat application of the chunks using Lune's Roblox model.
