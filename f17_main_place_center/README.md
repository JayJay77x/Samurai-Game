# Main Place Center

Install after the `f15/` Park and named courts. In Studio edit mode, paste the
numbered chunks into the command bar in order:

1. `01_plaza_foundation.luau` — paved concourse, boulevard landing and warm bollards.
2. `02_storefronts.luau` — three open-front, walk-in storefront shells with identities,
   display windows and warm canopy lights.
3. `03_shop_interiors.luau` — jersey, helmet and cleat displays; three lit barber
   stations; lit football and VFX pedestals; three shop prompts.
4. `04_combine_tunnel.luau` — lit turf runway onto Sunset Boulevard, with signs
   and paved branches to the existing 1v1/2v2/3v3/4v4 court gates.
5. `05_shop_navigation.luau` — server prompt router and player-side navigation adapter.

Reapply all five in order to rebuild. The plaza is under
`Workspace.Map.MainPlaceCenter`; it does not replace the existing CityCenter,
alter global Lighting, or overwrite Park courts or queue prompts. No assets
need to be published.

## Navigation contract

The server validates that the triggered prompt belongs to the matching plaza
storefront, then sends **one string** to that player via the server-to-client
`ReplicatedStorage.GridironPlazaNavigation.OpenShop` RemoteEvent. The
`StarterPlayerScripts.GridironPlazaNavigation` LocalScript relays it through
the client-local signal `ReplicatedStorage.GridironPlazaNavigation.PlazaNavigate.Event`
(a BindableEvent). Destinations are case-sensitive:

| Prompt | Destination |
| --- | --- |
| GD Pro Shop | `Store` |
| Barber & Look Studio | `MyPlayerLook` |
| Gear & Ball Vault | `Locker` |

An Art Bot controller can connect to `PlazaNavigate.Event` and then set the
`HandledByGridironUI` attribute to `true` on that BindableEvent **from the
client** to take over from the fallback. The adapter never edits
`StarterGui.GridironUI` or `DataManager`. By default it changes visibility only
in the player's live UI. It opens a dedicated Look/Locker view if present; in
the current hub, Locker shares Store & Locker, and Look is a private Creator
step, so Barber opens MyPlayer Creator and the player selects Look there.
The adapter skips missing or disabled UI and does not invoke the controller's
private tab, step or camera state.

From the repo root, run `lune run f17_main_place_center/verify.luau` to compile
all chunks and embedded scripts, exercise installation against an f15 Park
DataModel, and check the navigation wiring with mocked engine events.
