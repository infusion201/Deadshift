# Gatehouse modular carbine

Gatehouse is the first original game weapon in the 30-weapon catalog, using the M4A1 page as its visual and balance reference. It has one factory kit and 44 optional exterior kits. The rest of the PDF is transcribed in [the design catalog](../../catalog/catalog.json). Only Gatehouse has been implemented from that catalog. The six legacy guns and their saved presets remain available.

[Factory render](Factory.png) · [Mobility build](Mobility.png) · [Precision build](Precision.png) · [Editable asset library](GatehouseCatalog.blend) · [Handling actions](GatehouseHandling.blend)

| Category | Kits | Render |
| --- | ---: | --- |
| Barrel / body | 5 | [Handguards](Barrel.png) |
| Stock / body | 5 | [Stocks](Stock.png) |
| Muzzle | 6 | [Muzzles](Muzzle.png) |
| Magazine | 6 | [Magazines](Magazine.png) |
| Underbarrel | 6 | [Forward grips](Underbarrel.png) |
| Rear grip | 4 | [Rear grips](Grip.png) |
| Optic | 8 | [Optics](Optic.png) |
| Laser | 4 | [Modules](Module.png) |

## Studio installation

1. Back up the place and stop Play. Run the full CombatAlpha_Installer.lua in Studio's Edit-mode Command Bar.
2. Use 3D Importer to import Gatehouse.glb and the 44 GLBs under options. Preserve names, keep meshes separate, and use the experience owner's account. Select imported roots and run ../InstallGatehouse.luau in Edit mode. Imports may be installed in smaller complete groups. The resulting ServerStorage/GatehouseArt folder survives a game reinstall. Remove temporary Workspace import copies after checking Output.
3. Install matching UV finish templates using the existing presentation guide. Without mesh imports, the runtime displays simplified component bounds. The detailed meshes require approved uploads. Without finish templates it uses the equipped finish color.
4. Open Training or enter match preparation, lock a power, then open Gunsmith. Select **AR • switch rifle** until the header reads **Gatehouse**. Browse a category, choose an option, rotate by dragging, and zoom with the wheel or the + and − buttons. Use Finish to select an owned compatible skin. Reset restores the factory attachment set. Save + equip commits the chosen slot through the server.
5. Test both cameras on R6 and R15. Compare factory, compact, extended and drum reloads. Check optical alignment, both hybrid zoom settings (Y or the touch control while aiming), cosmetic beam visibility, and the five-attachment limit. Repeat with two clients using different builds and finishes, then test twelve clients switching builds under latency. Check ServerStorage templates and the private PlayerGui preview cache after reopening the menu and after respawn.

## Authoring and balance

The editable Blender kit contains named exterior components with UVs and materials. All 44 [individual option files](options) have unique IDs. GateMeshIndex maps those IDs to slot, mesh name, center, extents and fallback tint. Only the active build is assembled. The server retains the art library and serves validated groups into a 12-group private preview cache. Original shell, grip and magazine anchors are in the factory GLB. Reuse the shared [finish textures](../finishes).

GateCatalog contains the PDF percentages and advantage/disadvantage text. The calculator sums a score before clamping it. Faster handling divides base time by the speed factor. Aim stability influences bloom recovery. Shot concealment shortens the cosmetic tracer; flash changes its muzzle effect. Neither alters the server raycast. The magazine capacity range for this first AR is 10–68 game rounds. A stock magazine has baseline stats. Damage, RPM and dash rules are independent of the options.

The handling project adapts the existing reference rig to this carbine's grip positions. The runtime samples its nine weapon-motion tracks, moves the selected magazine group, and uses a magazine-specific support-hand anchor. These outputs require precise contact and clipping review in Studio.

From CombatAlpha_0.4, regenerate the assets in this order:

```sh
python3 catalog/gatehouse.py
blender -b --python-exit-code 1 -P art/gatehouse/build.py
blender -b art/gatehouse/Gatehouse.blend --python-exit-code 1 -P art/gatehouse/variants.py
blender -b art/handling/RaptorHandling.blend --python-exit-code 1 -P art/gatehouse/handling.py
python3 build.py
npm run lint
npm test
```

For catalog revisions, use pdftotext -layout on the approved reference, then run catalog/extract.py with its text output path. Extraction validates page counts. The remaining 29 weapons need their own exterior designs, attachment models, mounts, handling takes, runtime integration and quality checks.
