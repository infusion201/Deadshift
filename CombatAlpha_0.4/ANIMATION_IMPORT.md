# Animation delivery contract

AnimationManifest.lua enumerates clip names, intended rigs, reference durations, contact times, playback priority and loop flags. Move and power timings are derived from the combat definitions. Equip, reload and ADS reference durations must be retimed to the equipped build. Capture, revive and wall loops must release immediately when the replicated state clears.

| Set | Authoring and event markers |
| --- | --- |
| Ten martial strikes and four paired-knife strikes | R15 and R6 full body, plus a first-person arm take. Mark Windup at frame zero, Contact at the move startup, ActiveEnd 0.09s later and Recover at the end. Read the direction from Moves.List. |
| Eight styles × Z/X/V | Style and slot form the clip ID. Mark Cast at the listed startup and Recover 0.22s later. C enters the manual stance. It uses individually triggered strike clips. |
| Guard and interaction states | Separate High, Low, Left and Right holds. Author PerfectBlock, GuardBreak, Downed, Revive, GetUp, Capture and Captive. Contact on entering the hold, Release on exit. Revive completion is server-timed at three seconds. |
| Weapon and inspect | Right hand at RightGrip, support hand at LeftGrip, Sight aligned to camera, support hand at MagazineGrip during reload. MeshIndex stores per-model coordinates and MeshLibrary applies attachment offsets. Mark Grip, MagOut (23%), MagIn (76%), Ready (100%). Butterfly and karambit inspections use their cosmetic hinge/ring pivots. |
| Movement and recoil | Mark Takeoff and Land for jumps, Release for dash, Contact for firing. Dash can end before the authored 0.6 seconds. Fire, recoil, ADS and reload variants follow the validated weapon. |

Import under the experience owner. Run the installer in Edit mode, then run art/BakeR15.luau to create editable R15 studies in ServerStorage/DeadshiftClips. In Animation Editor select the matching rig, import each authored take, set the markers and loop flag, then publish. Put its verified numeric ID under AnimationManifest.Assets.R15 or R6 and rebuild the installer. Test with scaled personal avatars. Never use animation markers to grant damage, ammunition, dash readiness or revival.

The first-person runtime uses procedural grip transforms in ViewRig. The Viewmodel list is an authoring target; a skinned first-person rig and track adapter are still required before uploaded first-person takes can replace those transforms. Named supplemental takes such as GetUp and GuardBreak also require presentation triggers when assets are supplied. No professional assets were produced in this milestone.

The presentation pass adds Blender-authored handling and body takes, FBXs and timestamped pose samples. First-person gameplay consumes grip and weapon transforms; individual digit weights are available in the editable custom rig. R15 uses the uppercut, feint, perfect block, guard break and revive joint studies. Other motions continue through the original manifest and fallbacks. See [clip files, installation and publishing](art/PRESENTATION.md).
