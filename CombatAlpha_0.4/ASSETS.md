# Asset manifest

Current weapons, paired knives and effects are procedural Roblox parts. Asset IDs are intentionally absent. The renderer keeps cosmetic parts out of collision and queries. These models and poses require Studio review before release.

| Rig | Clips and starting timing | Priority |
|---|---|---|
| R15 and R6 avatar | Dash lean plus an exit pose for holds up to 0.6 s. Walk, sprint, heavy sprint, slide, slide jump, landing, wall-run and wall jump | Movement |
| R15 and R6 avatar | Four directional guards and hit reactions, feints, powers and attack variants. Match startup and recovery to Moves.lua and Powers.lua | Action |
| R15 and R6 avatar | Gun and knife equip, holster, ADS, reload and inspect. Match rig events to Arsenal and combat transitions | Action |
| First person | Both hands attached to local weapon anchors. Light and heavy sprint, aim, reload, knife grips and inspection variants | Action |

Publish owned animations to the experience owner or group. Add the IDs to the clips map in Animations.lua, verify priorities and cancellation on both rigs, rebuild and reinstall. Keep server timings independent of cosmetic clip lengths.

Required licensed audio includes six weapon signatures, reloads, equips, strikes, blocks, guard breaks, dash and recharge, slide, wall-run, powers, cosmetic effects, streaks, round results, rank promotion and lobby ambience. Separate music, weapon, combat, UI and announcement buses are pending.
