# Release checklist

| System | Status | Evidence or remaining work |
|---|---|---|
| Dash cooldown and distance rules | Implemented and automatically tested | End-based 0.999/1.000 second boundary, repeat knife dashes, release replay, reset, distance caps |
| Dash movement and controls | Implemented but requires Studio testing | Sweep against corners, floor and moving avatars. Check tap and full hold under latency and interrupted touch |
| Sliding, wall movement and camera | Implemented but requires Studio testing | Humanoid acceleration and air control, slide jump, wall jump, third-person corner visibility |
| First-person gun model and HUD | Implemented but requires Studio testing | Verify attachment alignment, recoil, ADS, FOV and touch layouts. Sensitivity and settings persistence are pending |
| Eight powers, stance, guard and feints | Partially implemented | Prior prototypes and manual stance modifiers retained. Test every ability, collision and effects. Unique stance clips remain pending |
| Six classes and Gunsmith rules | Implemented and automatically tested | Class handling, modifier caps, compatibility, ammo and reload simulations |
| Presets | Implemented but requires published-server testing | Mock migration and load failure tested. Verify shutdown, reconnect and write contention |
| Local lobby, nine modes and four maps | Implemented but requires Studio testing | Verify prompt range, queue cancellation, 2/4/8 clients, objective scoring, role swaps, cover, spawn balance, timers and rematches |
| Power and weapon selection | Partially implemented | Server reserves powers and validates loadouts. Avatar previews and safe respawn loadout window are pending |
| Training | Partially implemented | Drill modes and counters exist. Guided interactive tutorial and spectating are pending |
| Ranked rating rules | Implemented and automatically tested | Calculation, placement, overtime and replay checks. Live RP disabled |
| Ranked online flow and interface | Not implemented | Verified match records, reserved servers, cross-server parties, penalties, reconnection, leaderboards, seasons and results UI |
| Locker and shop | Partially implemented | Locker opens Gunsmith. Cosmetic catalog, preview, ownership, profiles and checkout remain pending |
| Real purchases | Blocked by external configuration | Legitimate IDs, receipt retry and ownership validation, secure data tests |
| Animation and sound | Blocked by missing assets | Procedural poses are present. Supply experience-owned R6 and R15 clips for equip, dash, melee, guard, reload and power moves. See Animations.lua and README. Supply licensed gunfire, impact, reload, round and UI audio |
| Published verification | Blocked by external configuration | Separate test experience, Studio API access, device and latency tests, storage budgets and telemetry |

Automated verification uses Luau compilation, StyLua, deterministic installer generation, server simulation and mock storage. Native Studio, network replication and published services require separate runs. The release candidate is for playtesting. Ranked progression and purchases stay disabled.


| Beta systems | Status | Evidence or remaining work |
|---|---|---|
| Cosmetic ownership validation | Implemented and automatically tested | Defaults, invalid category, stale ownership, failure and schema checks |
| Cosmetic appearance and effects | Implemented but requires Studio testing | 20 gun finishes, 10 blade finishes, 10 paired silhouettes, 16 elimination and 8 dash effects |
| Cosmetic DataStore | Implemented but requires published-server testing | Test concurrent writes, failure, rejoin and shutdown |
| Local parties | Implemented and automatically tested | Invite expiry, leader transfer, membership and intact team selection. UI and transport need Studio checks |
| Sovereign and matching bundles | Partially implemented | Concept previews. Final variants, animated banners, inspect and charm still missing |
| Cross-server queue and reconnect | Not implemented | Deployment configuration, leases, match reservations and failure handling remain pending |
| Professional animation and sound | Blocked by missing assets | See ASSETS.md |

## Stack integration

This draft targets the release-candidate branch at b961a98, the head of PR #4. When ready, merge PR #4 to main, then retarget the beta draft to main and verify its displayed diff and installer checks before merging. If PR #4 is squash merged, replay only beta-specific changes onto the resulting main and run the checks again to avoid showing already integrated changes. Keep production ranked and purchasing flags off during consolidation.

## Beta finalization

| Area | Evidence | Remaining verification or work |
|---|---|---|
| Cross-server queue and reserved admission | Automated state tests cover duplicate users, teams, atomic assignment and roster checks | Published MemoryStore, teleport retry and job claim tests. Remote party invites and live slot restoration remain outstanding |
| Ranked | Rating and placement regression, season boundary and replay checks | Published Top 100 projection, abandonment, interrupted write reconciliation, and rewards tests. Default disabled |
| Sovereign | Procedural collection previews for every listed category | Studio materials, animation polish, live profile rendering and real product setup |
| Purchases and settings | Receipt replay and settings validation tests | Published receipt retries, profile conflicts and reconnect tests. Default disabled |
| Presentation and modes | Existing regression suite and teammate spectating integration | Studio camera, all nine multiplayer modes, actual combat movement, device profiling, final animation and licensed audio |

## Visual overhaul on PR #6

| Area | Status | Required evidence |
|---|---|---|
| Blender generation and export | Implemented and automatically tested | 18 GLBs, 401 meshes, 34,640 triangles, anchors, bounds, editable Blender files and 96 inspection frames |
| Motion sampling and R15 sequence generator | Implemented and automatically tested | 51 sequences in a simulated hierarchy. Verify the actual bake in Studio |
| Mesh import, first-person rig and avatar motors | Implemented but requires Studio testing | Complete the visual checks in STUDIO_TESTS.md |
| Published assets | Blocked by external configuration | Owner-authorized uploads, correct mesh permissions and asset availability on other accounts |
| Final avatar and hand animation | Partially implemented | R15 sequence studies, R6 joint fallback and rigid gauntlets. Hand polish, avatar-specific fit and final tracks remain |

EXTINCTION has integrated server handlers, HUD and casual match results. Automated threshold and mode-gate checks pass. Studio tests for warning replication, disconnects, simultaneous victory and twelve-player presentation remain required. Licensed audio and the requested downing/revival/capture/aerial/Second Chance systems remain outstanding.

Cinematic automation passes compilation, existing regressions and single-resolution checks. Actual Roblox visual, mobile and multiplayer verification remains pending. Sound and the outstanding revival/capture/aerial/Second Chance mechanics are not complete.

## Connected combat mechanics milestone

See COMBAT_MECHANICS.md for exact behavior and limitations. Downing, revival, capture and aerial shooting are implemented and covered by headless runtime/action tests, but require Studio testing. Their animations are procedural prototypes. Capture remains disabled in ranked. Casual Second Chance is partially implemented: mode/UI and Studio-only respawn preview are connected, but live purchase/receipt fulfillment is unfinished. All actual payments remain disabled. No Studio or published test pass is claimed.
