# Deadshift development

Work in CombatAlpha_0.4 for the current alpha. Older release directories are reference snapshots. Run npm ci in the release folder. Edit the individual Luau files and Installer.template, then run python3 build.py, npm run lint and npm test. Commit the generated installer together with source changes.

Use server time and validated identifiers for combat. Keep cosmetic state separate from Arsenal calculations. Preserve the server-confirmed gun-to-knife dash recharge and manual inputs. Record simulated checks and Roblox Studio results separately. Follow the Studio checklist in README.md before claiming multiplayer readiness.

Cosmetic ownership is separate from weapon presets. Keep catalog rendering client-side where practical and trigger live effects only from confirmed server gameplay. Keep proposed shop pricing and live marketplace configuration separate.

EXTINCTION is a casual respawn-mode prototype. Preserve its server mode gates and prevent blast victims from feeding streaks. FFA targets thirty kills to allow manual activation after twenty. Verify Studio replication and match-ending races before release.
