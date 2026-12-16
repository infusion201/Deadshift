# Asset manifest

The [Blender pack](art/README.md) contains six modular primary models, eleven paired styles and both gauntlets. Models.lua retains the original Part fallbacks for places without imports. Asset IDs are intentionally absent. The renderer keeps cosmetic parts out of collision and queries. These models and poses require Studio review before release.

| Rig | Clips and starting timing | Priority |
|---|---|---|
| R15 and R6 avatar | Dash lean plus an exit pose for holds up to 0.6 s. Walk, sprint, heavy sprint, slide, slide jump, landing, wall-run and wall jump | Movement |
| R15 and R6 avatar | Four directional guards and hit reactions, feints, powers and attack variants. Match startup and recovery to Moves.lua and Powers.lua | Action |
| R15 and R6 avatar | Gun and knife equip, holster, ADS, reload and inspect. Match rig events to Arsenal and combat transitions | Action |
| First person | Both hands attached to local weapon anchors. Light and heavy sprint, aim, reload, knife grips and inspection variants | Action |

Publish owned animations to the experience owner or group. Add the IDs to clips.R15 or clips.R6 in Animations.lua, verify priorities and cancellation on both rigs, rebuild and reinstall. Keep server timings independent of cosmetic clip lengths.

Required licensed audio includes six weapon signatures, reloads, equips, strikes, blocks, guard breaks, dash and recharge, slide, wall-run, powers, cosmetic effects, streaks, round results, rank promotion and lobby ambience. Separate music, weapon, combat, UI and announcement buses are pending.

## Finalization assets

Sovereign previews include six class-specific black and gold gun finishes, paired blades, a knife finish, corona and dash effects, inspect loops, an animated title/banner presentation and a prism charm. They are procedural preview assets. The proposed 100,000 Robux price has not been validated. Profile presentation and collector inspect clips in live combat require final rig and UI integration.

AudioCues.lua maps owned sound IDs to each gun identifier, each power identifier, Dash, DashRecharge and Streak. Add authorized IDs and verify volume and duration in an isolated place. None are supplied. Other cues and positional playback remain asset and integration work. Existing attack, block and movement poses are procedural. Supply final R6/R15 and first-person clips before describing presentation as complete.

Combat interaction poses: BodyMotion.lua supplies procedural Downed (crawl cycle), Captive, Revive, Capture and Trick poses; Animations.lua selects them from server attributes. ViewRig.lua supplies a matching lowered first-person trick-shot weapon/arms transform. Final artist-authored R6/R15 crawl, kneeling revive, captive hold and acrobatic shooting clips remain missing. Use the existing animation integration/rig guide; do not invent IDs. First-person leg geometry and scaled-avatar clipping checks remain outstanding.
