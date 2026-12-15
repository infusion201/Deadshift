# DEADSHIFT • Combat Alpha 0.3

This release builds on 590f00a. Start with solo Training to compare an Atlas and a Wasp using the same avatar. Duel is the default for a new Studio install.

## Studio installation

1. Open a new Baseplate in Roblox Studio. Stay in Edit mode. Save a backup if upgrading a test place.
2. Open View → Command Bar and Output. Copy the full contents of [CombatAlpha_Installer.lua](CombatAlpha_Installer.lua) into the Command Bar and run it. Look for the 0.3 install message.
3. In Explorer, open ReplicatedStorage → CombatAlpha → Config. Set Mode using the table. Save the place. Workspace → CombatAlphaPreview is for inspection. ServerStorage → CombatAlphaMaps holds the actual templates.
4. Use Play for Training. For multiplayer, open Test → Server & Clients, select the client count, then start. Stop testing before changing Mode.
5. Reinstall in Edit mode to update source. The installer checks existing names and replaces managed objects, including local template and Config edits. Back those up first. Resolve any unrelated name collision in a separate place.

| Mode | Clients | Map | Rules |
|---|---:|---|---|
| Training | 1 | Warehouse | Solo drills |
| Duel | 2 | Warehouse | First to five, 60 s |
| Duos | 4 | Warehouse | First to five, 75 s |
| TeamElimination | 8 | Industrial District | First to five, 60 s |

Elimination rounds allow 12 seconds of preparation for equipment changes. Ties replay. Use Join next match after a match to reenter the next available roster.

## Controls

- Move with WASD. Hold Shift to sprint. Jump with Space, hold alongside a marked wall to run and release during the run to jump away. Q dashes with knives. The cooldown is two seconds.
- Start with paired knives. Use 1 for the primary, 2 for knives, R for reload, G to inspect. Aim with the mouse. Left click fires, right click aims. Hold primary for automatic classes. Keep the trigger held through sprint recovery.
- Vector uses Z to launch, X to pull, C to toggle manual stance and V to repel. Aim each action. Hold F and choose A, D, W or S for left, right, high or low. E feints during the first 55% of melee startup. Change FeintKey in Config to rebind.
- B toggles [Gunsmith](GUNSMITH.md) during preparation or Training. T cycles stationary, moving and guard drills in Training. Approach within eight studs for the guard drill. The accuracy display counts shots with at least one hit.
- Touch uses the movement stick, camera drag, jump, action grid, four directional guards and explicit directional attacks. Kick/ADS follows the equipped item. Use landscape mode. Wall jump and inspection currently use keyboard inputs.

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
- [ ] Try every stance move, knife attack, feint boundary, guard direction, rear hit, perfect block, guard break and recovery. Time Q at 1.99 and 2 seconds. Test wall exits, air control and collision under latency.
- [ ] Compare all six defaults and presets. Measure ADS and sprint release, taps versus held fire, swap locks, recoil, falloff and finite reloads. Change builds in Training and verify competitive lockout.
- [ ] Test all three roster sizes. Check death, disconnects, ties, score updates, five wins and next-match opt-in. Check cooldown continuity through replacement characters.
- [ ] Verify Training target respawn, damage feedback, movement, guard warnings and accuracy reset on loadout change.

## Assets and next work

[Animations.lua](Animations.lua) uses procedural joint poses. To replace a pose, publish an experience-authorized animation for the target rig and enter its numeric ID in the clips table under a Moves.List key or Equip, Reload or Inspect. Rebuild and reinstall. Verify priority, timing and cancellation on each rig. Final clips, sound design, detailed meshes and effects remain outstanding.

Vector is the playable style. The other seven names in Config are roadmap entries. Team uniqueness awaits additional styles. Further work includes a physical lobby, matchmaking, remaining modes and maps, persistent profiles, cosmetic ownership and locker. The shop is inactive. Prioritize Studio validation of movement correction, timing, camera, mobile layout and balance before expanding the roster. Horizontal movement checks allow network bursts. Vertical movement, occlusion and latency need further multiplayer testing.
