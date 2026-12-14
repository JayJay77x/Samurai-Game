# Gridiron — football VFX

In Roblox Studio **Edit mode**, run the numbered Luau chunks in order in the
command bar. They can be applied again without stacking scripts, remotes, or
laces. They do not publish assets or change the UI or data systems.

- `01_football_material.luau` — pebbled brown finish and rigidly attached seam stitches
   on `Workspace.Football` and ball templates in ReplicatedStorage. Supports
   parts, tools, and models; mark custom-named templates with the boolean
   `GridironFootball` attribute. Existing laces named as such are preserved.
- `01b_vfx_styles.luau` — shared style registry and default.
- `02_particle_profiles.luau` — local rubber pellets, grass blades, grip dust,
   tackle shockwave, and warm spark/confetti effects.
- `03_gameplay_bridge.luau` — server bridge for gameplay cues, runtime
   footballs, and validated style selection.
- `04_motion_fx.luau` — nearby sprint, cut, and spin contacts plus a two-strand
   pass vortex. Grass and LeafyGrass count as turf; custom playing surfaces
   can be marked with the boolean `GridironTurf` attribute.
- `05_touchdown_fx.luau` — end-zone jets and distance-scaled camera shake.
   Custom end-zone parts can be marked with the boolean `GridironEndZone` attribute.
- `06_client_vfx.luau` — subscribes to existing cues and starts presentation
   from StarterPlayerScripts.
- `07_style_picker.luau` — independent style picker shown on MyPlayer and
   Store & Locker (or the legacy MyPlayer and Locker screens).

## VFX styles

Open the **VFX** picker on Locker or MyPlayer. The server equips one of
`RealisticTurf` (default), `NightParkGold` (warm gold sparks and trails), or
`EmeraldVolt` (emerald trails and energy bursts) on the player's `EquippedVFX`
attribute. Missing or unknown styles use Realistic Turf; selection lasts for
the current session. The picker is a separate ScreenGui; it does not modify
GridironUI or DataManager. A custom Locker can invoke the same picker action:

```luau
local player = game:GetService("Players").LocalPlayer
local picker = player.PlayerGui:WaitForChild("GridironVFXPicker")
picker.SetEquippedVFX:Invoke("NightParkGold")
```

Spectators see the acting player's style when a cue identifies them. Passes
can use the latest confirmed thrower or previous ball carrier. With no
identified player, solo play uses the sole player's choice and multiplayer
falls back to Realistic Turf.

## Gameplay cues

The client listens to existing server-to-client MatchAction-family events and
the touchdown event or the solo match's `Workspace.MatchPhase`. The animation
relay can trigger local cleat effects only. The bridge also listens to
server-side MatchAction bindables and dedicated hit-stick/special-catch
bindables. It does not relay client requests for hits, catches, or scores.
Normal pass completions do not flash. If a gameplay controller only records a
result internally, fire the server-only `ServerStorage.GridironVFX.Cue`
bindable **after** the result is confirmed:

```luau
local cue = game:GetService("ServerStorage").GridironVFX.Cue
cue:Fire({ Action = "OneHandCatch", Player = receiver, Hand = "Left" })
cue:Fire({ Action = "ContestedCatch", Position = catchPosition })
cue:Fire({ Action = "HitStick", Player = tackler, Position = impactPosition })
cue:Fire({ Action = "Pass", Player = passer })
cue:Fire({ Action = "Touchdown", Player = scorer, Position = scorePosition, Team = "Home" })
```

From the repository root, run `lune run f17_vfx/verify.mock.luau` to check LF,
byte size, outer and embedded compilation, repeat installation, validated
style switching, and mocked cue routing. For a visual check in Studio Play
mode, equip each style, sprint and turn on turf,
throw a long pass, complete a special catch and hit-stick, then score near an
end zone. Verify carry and ordinary catches do not leave a trail or flash.
