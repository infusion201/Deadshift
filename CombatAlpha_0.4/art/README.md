# DEADSHIFT | Visual kit 01

[Editable library](Deadshift.blend) · [Inspection animation](Inspect.blend) · [3.2 second video](inspections.mp4) · [GLB exports](models)

![Wasp, Raptor, Breach, Atlas, Longshot and Falcon](arsenal.png)

![Ten paired styles, Sovereign and gauntlets](blades.png)

The plates show Blender materials, studio lighting and all component groups. The game selects attachments from the current build and applies catalog colors. For example, the base Wasp uses the selected gun finish and has no mounted optic. The inspection video is an offline Blender demonstration. In-game inspection uses the existing 0.85 second action.

## Install in a test place

1. Back up the place, exit Play and follow [the game installation instructions](../README.md). Run the complete generated installer. Try Training first to establish a baseline with the automatic Part fallbacks.
2. In Edit mode, open Studio's 3D Importer. Start with [Wasp.glb](models/Wasp.glb), [Butterfly.glb](models/Butterfly.glb) and [Gauntlet.glb](models/Gauntlet.glb). Import each as a model under the experience owner with separate MeshParts. Preserve names, disable merging, avoid baking rotations and leave glTF axes at their defaults. Keep both halves of a pair. The importer can discard empty anchor nodes because MeshIndex contains their coordinates. Allow Studio to finish creating the mesh assets.
3. Select the imported model roots together in Explorer. Paste [InstallMeshes.luau](InstallMeshes.luau) into the **Edit-mode Command Bar** and run. Look for the installed set names in Output. A missing component or duplicate name stops installation. Check names such as Wasp_Body_Ink and ButterflyL_Hinge_Graphite against MeshIndex. Reimport with merging disabled if needed.
4. Inspect ReplicatedStorage → DeadshiftArt. Remove only the temporary import copies from Workspace. Repeat for the remaining GLBs. A repeat import replaces only the selected complete kits in the marked art folder. Reinstalling the game preserves that folder. To test fallback behavior, rename the folder before Play.
5. Save the place and restart the test. Try Gunsmith and the Locker previews before combat. Only owned equipment can be used in play. To examine every style in an isolated, unpublished Studio copy, use the following Command Bar preview in Edit mode. Delete the generated preview folder after reviewing it.

```lua
local root = game.ReplicatedStorage.CombatAlpha
local models = require(root.Models)
assert(not workspace:FindFirstChild("BladeReview"))
local review = Instance.new("Folder", workspace)
review.Name = "BladeReview"
for i=1,11 do
    local style = i == 11 and "sovereignPair" or "style"..i
    for sign=-1,1,2 do
        models.knife(review, nil, CFrame.new(3*i+sign*.45, 6, 0),
            i == 11 and "sovereignBlade" or "blade1", style, sign == 1 and "R" or "L")
    end
end
```

This only creates display geometry. It does not write a profile or grant items. The server continues to validate every loadout. The game installer does not upload meshes or publish animations.

## Model and rig contract

| Export | Contents |
|---|---|
| Wasp, Raptor, Breach | SMG, assault rifle, shotgun |
| Atlas, Longshot, Falcon | LMG, sniper, DMR |
| Dagger, Butterfly, Karambit, Tanto, Reaper | Catalog styles 1–5, each with L and R |
| Phantom, Crystal, Kunai, Celestial, Obsidian | Catalog styles 6–10, each with L and R |
| Sovereign | Separate collector pair with gold edges and crown guards |
| Gauntlet | Left and right rigid palms, fingers, wrist markers and segmented sleeves |

Blender X is lateral, Y is forward and Z is up. The generated index converts to Roblox (X, Z, −Y) in studs. Each label has a local origin at the grip. Paired gallery spacing is removed from the runtime transforms. Named meshes group components by role and material. Maintain that naming when editing. The index stores bounds, pivots, hand targets and sight heights. The runtime reconstructs each component around its bounds centre. Fresh exports and the index must be deployed together.

MeshLibrary fits the eight Gunsmith groups around their mounts and applies finish colors. Variants reuse group geometry with size, offset or visibility changes. Sight windows are open geometry. Models builds the same pieces for avatars, menus and first person. World gear uses massless non-query parts with rigid clusters and presentation motors. Neither collision queries nor server attack definitions read mesh dimensions.

ViewRig renders local gauntlets in a transparent ViewportFrame behind the HUD. Its fixed 69° lens isolates the rig from scene geometry and world zoom. Hands follow the grip transforms. The support hand changes targets before magazine extraction and leaves after seating. Sleeves stretch between the wrist and an offscreen elbow. The rig uses rigid fingers. Check occlusion and fit manually, especially with the Atlas magazine, extreme optics, narrow screens and nonstandard avatars. Full finger articulation, contact IK on third-person avatars and production skinning are outstanding.

## Editable animation workflow

Run [BakeR15.luau](BakeR15.luau) in the Studio Command Bar in Edit mode after installation. ServerStorage → DeadshiftClips receives 57 editable KeyframeSequences. Rename the folder before rebaking to preserve edits. Each sequence has seven frames including a Contact marker. The template uses the standard HumanoidRootPart → LowerTorso → UpperTorso hierarchy, head, paired upper and lower limbs, hands and feet.

- The ten stance and four knife actions use Moves startup, active and recovery values. The 24 Z/X/V clips use Powers startup and 0.22 seconds of recovery. C selects manual stance. The four guard directions use held poses.
- The remaining fifteen studies cover dash, wall-run, slide, both jump transitions, feint, reload, inspect and equip. The baked reload uses the Raptor baseline. In play, server timestamps drive the actual transitions, including attachment-dependent timing and modified melee startup.
- Review on a standard R15 mannequin. For publishing, transfer a chosen sequence into the rig's animation editor workflow, refine contact poses, and publish under the experience owner. Enter numeric IDs under the matching motion key in clips.R15 in Animations.lua. Supply separately authored R6 tracks under clips.R6. Guards are procedural in play. The runtime uses Action priority and stops overrides on a change of motion. Check track length and loop settings for each rig. No ID is needed for the built-in procedural path.

## Rebuild

From CombatAlpha_0.4 with Blender 4.3.2, Python 3.10+, Node 22+ and FFmpeg on PATH, run the following. Save custom Blender edits separately because generation replaces the library and exports. Run the generator in a fresh background process.

```sh
blender -b --factory-startup --python-exit-code 1 -P art/build.py
sh art/reel.sh
python3 art/verify.py
python3 build.py
npm ci
npm run lint
npm test
```

Append `-- --skip-render` to the Blender command to skip plate rendering. The reel script regenerates Inspect.blend and uses temporary frames to encode inspections.mp4. To rebuild just its editable timeline, run `blender -b art/Deadshift.blend --python-exit-code 1 -P art/inspect.py`. The Blender hinge and ring controls are for presentation. Studio uses Motion.inspect, independent of gameplay state transitions.

The generator checks closed solids, normals, positive volume and triangle areas. The Python verifier parses GLB buffers, checks indices, normals, finite coordinates, names, bounds and anchors. The reel checks framing and separation across all 96 frames. Luau tests sample pose curves and simulate the Studio bake using a mock hierarchy. None of these verifies Studio import, rig fit, client replication or published asset permissions.

## Current UV/grip refresh and approved replacements

The generator now creates thinner blade sections, contoured elliptical grips, three-segment knife bevels and smart-projected UVs. `verify.py` also validates finite VEC2 UV coordinates for every mesh. `grip_roughness.png` is an editable tile source; it is not automatically applied by the runtime tint pipeline. The gallery uses 32 CPU samples; this Blender build has no OpenImageDenoise support. Source geometry, GLBs, MeshIndex, renders and the inspection reel were regenerated together.

The bake script now includes six additional studies (57 total): Downed 1s, Revive 3s, Captive 1s, Capture 1s, Trick 0.85s and Landing 0.18s. Held-state overrides loop while their server state remains active. Review and author final clips before publishing.

For an authorized Creator Store replacement, import in **Edit mode** into a separate inspection place with script execution stopped. Review ownership/licensing and remove/reject executable descendants before deployment. Configure AssetRegistry.Weapons for the matching weapon key with Enabled, SourceUrl, License and ReviewedBy. Prepare the model with the exact MeshIndex component names and add a WeaponKey attribute. Select that one model and run ApproveWeapon.luau. It preflights completeness and rejects script-bearing models before replacing the managed Approved_* kit. Runtime uses the same attachment mounts, stat calculator and cosmetic tint rules; validate all optics, magazines and grip poses. Invalid/unconfigured registry entries retain original assets. No Creator Store model is shipped or approved by this update.

[New animation projects, texture and sound installation](PRESENTATION.md)
