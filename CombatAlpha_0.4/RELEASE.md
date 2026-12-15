# Release checklist

| System | Status | Evidence or remaining work |
|---|---|---|
| Dash recharge and distance rules | Implemented and automatically tested | Equip completion, 0.49/0.5 second boundary, knife idle, reset, distance caps |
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
| Ranked online flow and interface | Not implemented | Verified match records, reserved servers, parties, penalties, reconnection, leaderboards, seasons and results UI |
| Locker and shop | Partially implemented | Locker opens Gunsmith. Cosmetic catalog, preview, ownership, profiles and checkout remain pending |
| Real purchases | Blocked by external configuration | Legitimate IDs, receipt retry and ownership validation, secure data tests |
| Animation and sound | Blocked by missing assets | Procedural poses are present. Supply experience-owned R6 and R15 clips for equip, dash, melee, guard, reload and power moves. See Animations.lua and README. Supply licensed gunfire, impact, reload, round and UI audio |
| Published verification | Blocked by external configuration | Separate test experience, Studio API access, device and latency tests, storage budgets and telemetry |

Automated verification uses Luau compilation, StyLua, deterministic installer generation, server simulation and mock storage. Native Studio, network replication and published services require separate runs. The release candidate is for playtesting. Ranked progression and purchases stay disabled.
