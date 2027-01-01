# DEADSHIFT • Studio playtest candidate

This current-main beta development build preserves the complete previous implementation. See [audit](AUDIT.md) and [release status](RELEASE.md) for remaining work. See [Blender assets and Studio import](art/README.md) for the model pack, renders and editable animation workflow. Start with solo Training to compare an Atlas and a Wasp using the same avatar. The physical lobby is the default. Walk to a pillar and press E or tap its prompt. Set Config.Mode to a named mode for direct Studio testing.

## Studio installation

1. Open a new Baseplate in Roblox Studio. Stay in Edit mode. Save a backup if upgrading a test place.
2. Open View → Command Bar and Output. Copy the full contents of [CombatAlpha_Installer.lua](CombatAlpha_Installer.lua) into the Command Bar and run it. Look for the release candidate install message.
3. In Explorer, open ReplicatedStorage → CombatAlpha → Config. Set Mode using the table. Save the place. Workspace → CombatAlphaPreview is for inspection. ServerStorage → CombatAlphaMaps holds the actual templates.
4. Use Play for Training. For multiplayer, open Test → Server & Clients, select the client count, then start. Stop testing before changing Mode.
5. Reinstall in Edit mode to update source. The installer checks existing names and replaces managed objects, including local template and Config edits. Back those up first. Resolve any unrelated name collision in a separate place.

| Mode | Clients | Map | Rules |
|---|---:|---|---|
| Training | 1 | Warehouse | Solo drills |
| Duel | 2 | Warehouse | First to five, 60 s |
| Duos | 4 | Warehouse | First to five, 75 s |
| TeamElimination | 8 | Industrial District | First to five, 60 s |

Elimination rounds allow 20 seconds of preparation for equipment changes. Ties replay. Use Join next match after a match to reenter the next available roster.

## Controls

- Move with WASD. Hold Shift to sprint. Jump with Space, hold alongside a marked wall to run and release during the run to jump away. Equip knives, press Q to dash and release Q to stop. A tap moves up to 8 studs and a full hold moves up to 24 over 0.6 seconds. The one-second cooldown begins when the dash ends. Keep knives equipped and dash again after it expires; weapon swapping is not required.
- Start with paired knives. Use 1 for the primary, 2 for knives, R for reload, G to inspect. Aim with the mouse. Left click fires, right click aims. Hold primary for automatic classes. Keep the trigger held through sprint recovery.
- Vector uses Z to launch, X to pull, C to toggle manual stance and V to repel. Aim each action. Hold F and choose A, D, W or S for left, right, high or low. H feints during the first 55% of melee startup. Change FeintKey in Config to rebind.
- B toggles [Gunsmith](GUNSMITH.md) during preparation or Training. T cycles stationary, moving and guard drills in Training. Approach within eight studs for the guard drill. The accuracy display counts shots with at least one hit.
- Touch uses the movement stick, camera drag, jump, action grid, four directional guards and explicit directional attacks. Kick/ADS follows the equipped item. Use landscape mode. Wall jump and inspection have explicit touch actions.

| Stance input | Primary | Secondary |
|---|---|---|
| Neutral | Punch | Kick |
| W | Heavy punch | Roundhouse |
| S | Retreating punch | Backflip kick |
| A / D | Left / right hook | Kick |
| Air | Uppercut | Spin kick |

Each strike has its own startup, a 90 ms active window and recovery. Repeated damage against the same opponent within 1.2 s scales down by eight percentage points per hit to a 55% floor. Guard requires a frontal matching direction. Perfect timing lasts 150 ms. Rapid guard changes within 250 ms defend without refreshing perfect timing.

## Verification

From this folder with Python 3 and Node 22+ run the following commands.

```sh
npm ci
python3 build.py
npm run lint
npm test
```

The tests check the installer against its template and sources, compile every Lua file and execute Luau rules and server handlers with a simulated clock, characters and events. Studio supplies physics, character replication, raycasts, UI and input.

### Studio checklist — pending

- [ ] Install twice. Check one copy of each managed object and preservation of unrelated objects. Check Output on server and clients.
- [ ] Verify hand alignment on R6 and R15, startup poses, touch placement, HUD and crosshair alignment at phone and desktop sizes.
- [ ] Try every stance move, knife attack, feint boundary, guard direction, rear hit, perfect block, guard break and recovery. Check Q release and rejection at 0.999 seconds / acceptance at 1.000 seconds after dash end. Test wall exits, air control and collision under latency.
- [ ] Compare all six defaults and presets. Measure ADS and sprint release, taps versus held fire, swap locks, recoil, falloff and finite reloads. Change builds in Training and verify competitive lockout.
- [ ] Test all three roster sizes. Check death, disconnects, ties, score updates, five wins and next-match opt-in. Check cooldown continuity through replacement characters.
- [ ] Verify Training target respawn, damage feedback, movement, guard warnings and accuracy reset on loadout change.

## Assets and next work

The installer includes the first-person rig, procedural avatar poses and original Part fallbacks. **Import the GLB pack separately** for the detailed meshes. [Follow the art guide](art/README.md) to load complete sets, preview the inspection reel and bake R15 sequences. The game uses no invented asset IDs. Final rig review and licensed sound remain pending.

All eight styles have prototype Z/X/V implementations and manual stance modifiers. Press P to select a power, then lock it before opening Gunsmith. Teams reserve one instance of each style. Preparation timeouts retain the assigned unique defaults. Training permits switching between actions. Cooldowns remain keyed to each power.

Preset slots use DataStore UpdateAsync with a versioned schema and bounded retries. The menu reports storage status. Enable Studio API services only in a separate published test experience to verify persistence. A failed load prevents saving. Session builds still work while storage is unavailable. Preset display names use the restricted ASCII alphabet.

Ranked remains disabled in development. See RANKED.md. No live RP, matchmaking or rewards are enabled. The lobby runs one local match or Training session at a time. Reserved-server and season/leaderboard adapters exist behind disabled flags; cross-server parties, durable match recovery and mid-match reconnection remain incomplete.

The new power runtime compiles, but its world physics and collision paths require Studio testing. CLI simulations exercise the server input gates with a substituted power dispatcher. They do not validate every ability in a Roblox world. Distinct stance timing and force modifiers reuse the manual moves and procedural poses. Full per-style animation sets, professional assets, a selection avatar preview and ranked UI remain pending.

## First-person movement update

Combat defaults to first person. Press M or tap View for third person. Both views use the existing server character-origin hit check. Power and Gunsmith menus release the cursor. Accepted shots apply decaying camera recoil and confirmed damage flashes the reticle.

Hold Shift and reach sprint speed, then press Left Control or Left Alt to slide. Touch users have a Slide button. Jump during the slide to carry a bounded amount of speed. Hold jump alongside a runnable wall and release Space to wall jump on keyboard. Dash, powers, stance, melee and gunfire each require their usual inputs. Sliding has its own cooldown and leaves dash availability intact. Standard acceleration, strafing and air input use Roblox Humanoid controls.

Studio checklist for this update

- Test the full movement chain with knives and light and heavy weapons. Check early and late slide jumping, walls, ledges, non-flat floors and network latency.
- Check first-person reticle alignment, corner shots, ADS, menu focus, third-person switching, hit confirmation and recoil across frame rates.
- Check slide and jump input on touch. Validate actual momentum, landing transitions, simultaneous movement inputs and dash distance and cooldown under replication.
- Verify lobby safe-zone behavior, queue toggles, player return, respawn and objective interactions with multiple clients. Ranked continues in development mode.


See [Game modes](MODES.md) for current rules and [Release checklist](RELEASE.md) for verification status and required assets. FOV, reduced motion and accessibility preferences use the existing profile settings save path. The Locker opens cosmetic equipment and Gunsmith. The Shop previews the catalog with purchases disabled. See [Cosmetics](COSMETICS.md), [Studio tests](STUDIO_TESTS.md) and [asset manifest](ASSETS.md).

### Published beta services

The default build uses local queues. For a private published test deployment, follow [Published tests](PUBLISHED_TESTS.md) to configure the two places and verify reservations, ranked storage, leaderboard, receipt retries and settings. Live ranked and purchases are disabled. The Sovereign collection is available to preview in the Shop.

## Downing, revival, capture and aerial controls

See [COMBAT_MECHANICS.md](COMBAT_MECHANICS.md). Hold E/touch on a downed ally to revive. J/touch captures a nearby downed enemy while holding a gun, releases a captive, or attempts escape when captured. Airborne S/touch requests the manual trick-shot pose. New poses are procedural and need Studio alignment checks. Casual Second Chance is separately labeled; actual payments are unavailable. Its opt-in Studio preview is free and never runs on published servers.

## Beta polish controls and accessibility

B remains Gunsmith. Capture/Release/Escape defaults to J (Config.CaptureKey); K/touch requests teammate help when downed (five-second rate limit). Open ACCESSIBILITY for mouse/ADS sensitivity, reduced flashes, quality, touch-button size and Music/Weapons/Combat/UI/Announcements volume. Changes are debounced before the existing server-validated settings save. Saving requires a successfully loaded profile; failure does not replace ownership data. Per-button saved positions and full key remapping are not implemented.

In Training, TRAINING GUIDE opens optional sequential practice steps. It observes gameplay state; skip/close never awards currency, equipment, ranks or achievements. Native E/touch revival is practiced with a teammate in elimination, not against the solo training dummy.

Gun tracers/impacts use server results; amber feedback identifies a confirmed head hit. AERIAL SHIFT recognizes only an eligible final elimination. This has no damage or cooldown bonus. AudioConfig is an empty owner-configured sound manifest, not a set of working uploaded sounds.

The Locker opens in Owned only mode. Search by item name or rarity and select an item for its rotating preview. Switch to All items to browse unowned cosmetics. The Shop opens in All items mode. Both use the same saved cosmetic profile.

### Exchange and team playtest controls

Open Locker → Trade / Gift, choose a player, and accept the invitation on the other client. Offer eligible owned items, inspect them, then review and confirm on both devices. An empty return offer is a gift. Open Crates to check odds and confirm an opening. The default installer leaves service writes disabled. Use the isolated setup in [published testing](PUBLISHED_TESTS.md) for durable exchanges, friend invitations across lobbies and reserved match reconnects.

**Presentation assets** · [Models, textures, animation previews, audio and Studio import steps](art/PRESENTATION.md)
