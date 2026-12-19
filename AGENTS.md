# Deadshift development

Work in CombatAlpha_0.4 for the current alpha. Older release directories are reference snapshots. Run npm ci in the release folder. Edit the individual Luau files and Installer.template, then run python3 build.py, npm run lint and npm test. Commit the generated installer together with source changes.

Use server time and validated identifiers for combat. Keep cosmetic state separate from Arsenal calculations. Preserve the server-enforced one-second cooldown beginning when a dash ends and manual inputs. Weapon swapping must not affect dash readiness. Record simulated checks and Roblox Studio results separately. Follow the Studio checklist in README.md before claiming multiplayer readiness.

Cosmetic ownership is separate from weapon presets. Keep catalog rendering client-side where practical and trigger live effects only from confirmed server gameplay. Keep proposed shop pricing and live marketplace configuration separate.

EXTINCTION is a casual respawn-mode prototype. Preserve its server mode gates and prevent blast victims from feeding streaks. FFA targets thirty kills to allow manual activation after twenty. Verify Studio replication and match-ending races before release.

Downed combat is integrated through Revival.lua. Never award elimination effects or credit on the initial down. Finalize pending downs once at round closure before disabling combat. Revival must preserve cooldowns and dash state; round allowances must survive a Second Chance preview respawn. Keep Second Chance marketplace fulfillment disabled and do not route it through cosmetic receipt grants. Run mechanics.spec.luau through npm test after combat changes.

Capture defaults to J; B is reserved for Gunsmith. Cosmetic shot events must come from confirmed server raycasts. Keep FX pooled, non-query/non-colliding and bounded. Settings.clean must migrate missing optional fields without altering ownership. Public weapon replacements require AssetRegistry review metadata and Edit-mode geometry-only import; never require code from public models. Blender exports must include UVs and remain synchronized with MeshIndex.
