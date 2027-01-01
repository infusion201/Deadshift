# Installing the presentation assets

Start in a backed-up, unpublished test place. In Edit mode run the complete installer in the Command Bar. Set ReplicatedStorage → CombatAlpha → Config.Mode to Training for a solo test. For local multiplayer select Lobby and use Studio's Server & Clients test. Save the place after imports. Running the installer again replaces managed game scripts, including local edits to configuration.

## Models and surfaces

1. Import all 18 GLBs from [models](models) as separate MeshParts. Preserve names, handedness and orientation. Select the imported model roots and run [InstallMeshes.luau](InstallMeshes.luau) in the Edit-mode Command Bar. The mesh kits are shared by world weapons, the first-person display and previews.
2. For each desired finish, upload its two PNGs from [finishes](finishes) under the experience owner. Each color image has a matching grayscale roughness image. Check the color/roughness pairing against [the swatches](finishes/swatches.jpg).
3. Create a Folder named **DeadshiftFinishes** under ReplicatedStorage. Create one SurfaceAppearance per pattern in it, named Carbon, Damascus, Crimson, Engraved, Iridescent, Obsidian, Galaxy, Frost, Molten or Sovereign. Set ColorMap and RoughnessMap to the corresponding approved uploads. Use opaque surfaces. MeshLibrary selects them using the existing catalog item IDs and clones them onto receiver shells and blades. Review tiling, especially on the smaller UV islands, in daylight and both cameras.
4. For third-party guns, use the [reviewed-model workflow](README.md). A specific authorized Creator Store model and its license are still required to enable a replacement.

## Animation assets

| Set | Editable source and exports | Runtime use |
| --- | --- | --- |
| Raptor handling | [Blender and nine FBXs](handling) · [empty reload MP4](handling/EmptyReload.mp4) | Finger-weighted reference arms, a receiver and separate magazine joint. ViewRig samples the authored weapon offsets for the six classes, retains per-build grip and sight positions, and retimes the reload to the server duration. |
| Crown Flourish | [Blender](CrownFlourish.blend) · [FBX](CrownFlourish.fbx) · [MP4](CrownFlourish.mp4) | Paired Sovereign blades. Separate forearm, hand, grip and digit controls. The owned knife inspection selects sampled grip transforms in first person. |
| Body studies | [Blender and five FBXs](body) · [uppercut MP4](body/Uppercut.mp4) | Uppercut, feint, guard break, perfect block and revive. Roblox clients sample the authored joint poses on personal R15 avatars. The offline reference figure is for editing. |
| Existing studies | [Butterfly and karambit preview](inspections.mp4) · [R15 bake script](BakeR15.luau) | Other actions retain their existing playback paths. Check their status in [the manifest guide](../ANIMATION_IMPORT.md). |

Playback of sampled transforms works with the installer. The editable Blender first-person rig contains individual finger bones. In-game fallback gauntlets use rigid grip transforms, so individual digit curves in the FBXs require an imported skinned viewmodel adapter. Camera feel, clipping, hand contact, R6/R15 differences and timing on scaled avatars require Studio review. These studies cover part of the requested final animation library.

To publish an avatar override, open a separate test place, insert an R15 rig using Rig Builder, open Animation Editor, select the rig, and import the matching FBX animation. Check the hierarchy, rest orientations and scale, retarget mismatched joints, then review the contact markers and loop settings listed in [ANIMATION_IMPORT.md](../ANIMATION_IMPORT.md). Publish under the experience owner. Set the verified ID in AnimationManifest.Assets.R15 under the matching clip name, rebuild the installer and rerun it in Edit mode. Use a separate R6 take for R6. The first-person FBXs target the supplied custom rig.

## Audio

1. In a private test experience, use Asset Manager to import the [individual original WAVs](sound). Select the owner that controls the experience, grant the experience permission to use them, and wait for processing.
2. Create a temporary Sound for each imported cue. Give it the exact filename stem and set SoundId to its verified rbxassetid URI. Select those Sound objects and run [InstallSounds.luau](InstallSounds.luau) in the Edit-mode Command Bar. It copies only validated references into **ReplicatedStorage/DeadshiftSounds**. Remove the temporary Sounds after installation.
3. Start a fresh session. Enter and leave the lobby to test the ventilation loop. Check weapon, combat, announcement, UI and ambience volume changes including zero. Trigger all six weapons, consecutive strikes, guard outcomes and the EXTINCTION detonation. Audit permission errors using a second account in the published test place.
4. AudioConfig defines channel and gain. The sound bank contains synthesized effects and an announcement stinger. Recorded voice announcements and a final mix remain outstanding.

## Rebuild

Run from CombatAlpha_0.4. Blender 4.3.2 produced the checked-in projects. The texture and audio generators use Python with NumPy and Pillow.

```sh
python3 art/sound/generate.py
python3 art/finishes/generate.py
blender -b --python-exit-code 1 -P art/build.py
blender -b art/Deadshift.blend --python-exit-code 1 -P art/inspect.py
blender -b art/Deadshift.blend --python-exit-code 1 -P art/crown.py
blender -b art/CrownFlourish.blend --python-exit-code 1 -P art/handling.py
blender -b art/handling/RaptorHandling.blend --python-exit-code 1 -P art/sample_handling.py
blender -b --python-exit-code 1 -P art/body/author.py
python3 build.py
npm run lint
npm test
```

Render the active timeline of each Blender file to PNGs and encode at its scene FPS. The supplied turn-in previews use 24 fps for Crown, 16 fps for the empty reload and 48 fps for Uppercut. The two downsampled previews preserve the source action duration.
