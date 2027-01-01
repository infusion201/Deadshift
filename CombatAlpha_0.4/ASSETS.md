# Asset manifest

The [Blender pack](art/README.md) contains six modular primary models, eleven paired styles and both gauntlets. Models.lua retains the original Part fallbacks for places without imports. Asset IDs are intentionally absent. The renderer keeps cosmetic parts out of collision and queries. These models and poses require Studio review before release.

| Rig | Clips and starting timing | Priority |
|---|---|---|
| R15 and R6 avatar | Dash lean plus an exit pose for holds up to 0.6 s. Walk, sprint, heavy sprint, slide, slide jump, landing, wall-run and wall jump | Movement |
| R15 and R6 avatar | Four directional guards and hit reactions, feints, powers and attack variants. Match startup and recovery to Moves.lua and Powers.lua | Action |
| R15 and R6 avatar | Gun and knife equip, holster, ADS, reload and inspect. Match rig events to Arsenal and combat transitions | Action |
| First person | Both hands attached to local weapon anchors. Light and heavy sprint, aim, reload, knife grips and inspection variants | Action |

Publish owned animations to the experience owner or group. Add the IDs to clips.R15 or clips.R6 in Animations.lua, verify priorities and cancellation on both rigs, rebuild and reinstall. Keep server timings independent of cosmetic clip lengths.

Required licensed audio includes six weapon signatures, reloads, equips, strikes, blocks, guard breaks, dash and readiness, slide, wall-run, powers, cosmetic effects, streaks, round results, rank promotion and lobby ambience. Separate music, weapon, combat, UI and announcement buses are pending.

## Finalization assets

Sovereign previews include six class-specific black and gold gun finishes, paired blades, a knife finish, corona and dash effects, inspect loops, an animated title/banner presentation and a prism charm. They are procedural preview assets. The proposed 100,000 Robux price has not been validated. Profile presentation and collector inspect clips in live combat require final rig and UI integration.

AudioCues.lua maps owned sound IDs to each gun identifier, each power identifier, Dash, DashReady and Streak. Add authorized IDs and verify volume and duration in an isolated place. None are supplied. Other cues and positional playback remain asset and integration work. Existing attack, block and movement poses are procedural. Supply final R6/R15 and first-person clips before describing presentation as complete.

Combat interaction poses: BodyMotion.lua supplies procedural Downed (crawl cycle), Captive, Revive, Capture and Trick poses; Animations.lua selects them from server attributes. ViewRig.lua supplies a matching lowered first-person trick-shot weapon/arms transform. Final artist-authored R6/R15 crawl, kneeling revive, captive hold and acrobatic shooting clips remain missing. Use the existing animation integration/rig guide; do not invent IDs. First-person leg geometry and scaled-avatar clipping checks remain outstanding.

## Current beta visual refresh

`art/Deadshift.blend` contains the refreshed static library; `art/models/*.glb` contains 18 UV-mapped exports including ten ordinary knife pairs plus Sovereign, all six guns and gauntlets. `art/blades.png` and `art/arsenal.png` are regenerated previews. `art/Inspect.blend` and `art/inspections.mp4` contain the rebuilt butterfly/karambit inspection studies. `art/grip_roughness.png` is editable 128×128 tile source, packed in the Blender file; assigning it as an approved Studio roughness map is a manual material step, not an automatic live skin upgrade.

All 385 named meshes, 93,184 total triangles across the entire library, UV coordinates, bounds and anchors are verified. Only equipped geometry is instantiated; twelve-player GPU/VRAM performance remains unmeasured. Knife/gameplay hitboxes and timing do not use these mesh dimensions. No production-quality animation/skin claim is made.

BakeR15 now emits 57 editable sequences / 399 sampled keyframes, including Downed, Revive, Captive, Capture, Trick and Landing. Publish refined experience-owned tracks separately and populate Animations.lua. R6 adaptations, first-person leg geometry and contact IK remain artist tasks.

`AssetRegistry.lua` is empty/disabled by default. After owner review, `art/ApproveWeapon.luau` can install a Creator Store replacement matching the existing named-component/grip contract; it rejects every LuaSourceContainer and copies only required geometry. License metadata is a required owner record, not automated proof of permission. No asset downloads or asset-ID require calls occur during play.

`AudioConfig.lua` is the only new audio cue manifest. Populate authorized IDs with a channel (Music, Weapons, Combat, UI or Announcements) and bounded volume. Supported calls include weapon IDs, power IDs, accepted Pose names, Dash, DashReady and Streak. Voice count is capped at 24 and transient sounds expire after eight seconds. Long-loop lobby ambience and positional mix refinement remain outstanding. EXTINCTION retains its separate empty SoundId configuration.

Locker search uses the existing catalog and the existing rotating mesh previews. The current GLB and editable animation packs remain the import sources for this build.

The [presentation delivery](art/PRESENTATION.md) includes current editable rigs, FBXs, three additional preview films, ten material sets, per-cue WAVs and Studio import steps. Third-party gun approvals and experience-owned uploads remain external requirements.
