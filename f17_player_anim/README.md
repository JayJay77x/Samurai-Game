# Playable R15 animation repair

In Gridiron (Place ID `113912396823399`), stop Play and make an Edit-mode checkpoint. Paste each complete file into the Studio Command Bar in this order:

1. [01_repair_player_rig.luau](01_repair_player_rig.luau) — Check the existing R15 body and repair its motor chain, including Neck, without replacing the template or changing HipHeight or movement settings. Healthy motors keep their original offsets; missing joints are rebuilt in place. If the chunk reports an unexpected rigid joint or missing non-neck rig attachment, stop and inspect that joint before installing the controller.
2. [02_install_player_locomotion.luau](02_install_player_locomotion.luau) — Install the local controller on StarterCharacter using Roblox R15 clips. The legacy player locomotion hook defers to it; football actions, NPCs, and native Core animations for other states remain available. Reapply after reinstalling an older MatchActionAnimator.

In Play, spawn from the menu, verify the head stays attached, and watch idle → run → sprint → run → jump → fall → land. Check respawn, jump from idle and from a run, and use a second client to check replication. Sprint animation follows actual ground speed (enters at 18 studs/s, exits below 17), not Shift itself; the chunk does not change sprint or jump mechanics. Check Output for failed asset loads or conflicting animation tracks. These are Play checks, not publishing steps.

Repository evidence: the legacy rig installer logs a missing Motor6D, then tries a nearest-part weld; for a disconnected named body part that search can select the part itself. The legacy `f2/rig` animation path also patches native ground clips with a blank before checking custom track playback. The alternative `anim/` installer does not own player locomotion. The live Studio joint graph, loaded clips, and playback were not verified.

Local check: `lune run f17_player_anim/verify.mock.luau` from the repo root.
