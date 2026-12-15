# Gridiron pro R15 animations

In Roblox Studio **Edit mode**, install the existing animation builder and match animator from either `f2/rig/` (retargets to `StarterCharacter`) or `anim/`. If you also use `f17_park_anim/`, run its animation chunks first. Paste and run `01`–`07` from this directory in order in the Command Bar. The first five install pose libraries, `06` installs the Motor6D blender, and `07` builds or refreshes the 26 sequences in `ReplicatedStorage.GridironAnimations`. Rerunning preserves existing `AssetId` attributes and does not add duplicate definitions or preview entries.

| Set | Sequences |
| --- | --- |
| Catching | `StrideCatch`, `HighPointSnag`, `OneHandCatch`, `DivingCatch` |
| QB | `QBPocketIdle` ↻, `QBQuickSlant`, `QBDeepBomb`, `QBThrowOnRun` |
| Routes / carrier | `WRStance` ↻, `JukeLeft`, `JukeRight`, `SpinMove`, `StiffArm`, `Truck`, `BallSecurityTuck`, `ReverseHurdle`, `SprintLean` ↻ |
| Defense | `Backpedal` ↻, `PressJam`, `DiveTackle`, `HitStick`, `PassSwat` |
| Showcase | `ShowcaseIdle` ↻, `TDFistPump`, `TDGriddy`, `TDBackflip` |

↻ = seamless loop. In a local Studio Play test, call `require(game.ReplicatedStorage.MatchActionAnimator).Play(rig, "DivingCatch", {force = true})` with an R15 character or dummy. Each named sequence is selectable. `QBThrow` selects `QBQuickSlant` in Studio or when a published asset is configured for the slant; otherwise live games keep the existing `QBThrow` fallback. `Catch`, `Defense`, and `TDCelebration` pick a variant from their groups, preferring published assets in live games. Studio playtests use the authored pro sequences even if an older published asset ID is set. Markers are available on the AnimationTrack, and root movement is a pose offset, not gameplay displacement or hit detection. The existing action player previews a finite number of cycles; use the blender for continuous local playback.

### Motor6D preview and blending

`Truck` marks the shoulder-drive window with `TruckHitStart` and `TruckHitEnd`; `BallSecurityTuck` marks the two-hand clamp with `BallTuckStart` and `BallTuckEnd`. The generic `truck` alias keeps its previous `StiffArm` behavior in live games until `Truck` has a published asset configured. In Studio it plays the authored `Truck`.

For an R15 dummy that has no competing animation controller, use the installed module directly or through `MatchActionAnimator.Blender`:

```luau
local rs = game:GetService("ReplicatedStorage")
local sequences = rs.GridironAnimations
local controller = require(rs.GridironMotor6DBlender).New(rig)
controller:BlendTo(sequences.QBPocketIdle, .2)
-- Later: controller:BlendTo(sequences.QBQuickSlant, .14)
-- On exit: controller:Stop(.2); call Destroy() when the controller is no longer needed.
```

`SampleSequence(sequence, time, looped?)` returns transforms keyed by R15 part name. Automatic updates run after Animator evaluation in `PreSimulation` (`Stepped` fallback); use `New(rig, {autoStep = false})` and `Step(dt)` for manual playback. Pass `{mask = {UpperTorso = true, RightUpperArm = true, RightLowerArm = true, RightHand = true}}` to limit joints (part names or Motor6D names). `startTime`, `speed`, and `looped` optionally override target playback. `CrossFade(fromSeq, toSeq, duration, opts)` advances both sequences when starting from idle or when the named source is already playing; an interrupted fade starts from the currently displayed pose. Direct Motor6D transforms are local, do not dispatch track markers, and are separate from the replicated animation-track path.

### Local checks

From the repository root, run `lune run f17_pro_anim/verify.mock.luau` (Lune 0.10.4). This checks chunk budgets and compilation, both builder layouts, R15 hierarchy and markers, loop closure, mock animation-track playback, and continuous Motor6D fades. It does not replace visual inspection on a Roblox Studio rig.
