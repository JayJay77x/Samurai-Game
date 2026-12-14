# Gridiron — football VFX

In Roblox Studio **Edit mode**, run the numbered Luau chunks in order in the
command bar. They can be applied again without stacking scripts, remotes, or
laces. They do not publish assets or change the UI or data systems.

1. `01_football_material.luau` — pebbled brown finish and rigidly attached seam stitches
   on `Workspace.Football` and ball templates in ReplicatedStorage. Supports
   parts, tools, and models; mark custom-named templates with the boolean
   `GridironFootball` attribute. Existing laces named as such are preserved.
2. `02_particle_profiles.luau` — local rubber pellets, grass blades, grip dust,
   tackle shockwave, and warm spark/confetti effects.
3. `03_gameplay_bridge.luau` — server bridge for gameplay cues and runtime
   footballs.
4. `04_motion_fx.luau` — nearby sprint, cut, and spin contacts plus a two-strand
   pass vortex. Grass and LeafyGrass count as turf; custom playing surfaces
   can be marked with the boolean `GridironTurf` attribute.
5. `05_touchdown_fx.luau` — end-zone jets and distance-scaled camera shake.
   Custom end-zone parts can be marked with the boolean `GridironEndZone` attribute.
6. `06_client_vfx.luau` — subscribes to existing cues and starts presentation
   from StarterPlayerScripts.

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
cue:Fire({ Action = "HitStick", Position = impactPosition })
cue:Fire({ Action = "Touchdown", Position = scorePosition, Team = "Home" })
```

From the repository root, run `lune run f17_vfx/verify.mock.luau` to check LF,
byte size, outer and embedded compilation, repeat installation and mocked cue
routing. For a visual check in Studio Play mode, sprint and turn on turf,
throw a long pass, complete a special catch and hit-stick, then score near an
end zone. Verify carry and ordinary catches do not leave a trail or flash.
