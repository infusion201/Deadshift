# DEADSHIFT

The current playable development build is in [CombatAlpha_0.4](CombatAlpha_0.4/README.md). That directory includes all successive beta and visual updates. CombatAlpha_0.1 through CombatAlpha_0.3 are archived prototypes.

Run [CombatAlpha_Installer.lua](CombatAlpha_0.4/CombatAlpha_Installer.lua) in Roblox Studio's Edit-mode Command Bar. Follow the [installation and controls guide](CombatAlpha_0.4/README.md), then the [mesh import instructions](CombatAlpha_0.4/art/README.md).

[Studio tests](CombatAlpha_0.4/STUDIO_TESTS.md) · [Published tests](CombatAlpha_0.4/PUBLISHED_TESTS.md) · [Assets](CombatAlpha_0.4/ASSETS.md) · [Release status](CombatAlpha_0.4/RELEASE.md)

Live ranked, purchases, trading and crates remain disabled. Studio multiplayer and published-server verification remain outstanding.

## Exchange development

Exchange.lua contains isolated server rules for two-party review, revisions, locking, gifting and atomic ledger updates with transaction replay protection. Crates.lua contains free-only configurable reward distributions. These modules are not connected to live inventories or the Locker. They must not be enabled yet.

Remaining work includes inventory instance migration, scalable durable transaction storage, request privacy and blocking, trading UI, reconnect recovery workers, earned crate grants and atomic opening receipts. Existing cosmetic profiles use boolean entitlements and cannot safely represent transferable duplicate items. The isolated ledger prototype must not replace those profiles.

Run npm ci, python3 build.py, npm run lint and npm test from CombatAlpha_0.4. Tests simulate gameplay and storage. They do not establish production readiness.

TransferJournal.lua now provides per-profile escrow and a durable commit decision. Thirty simulated response-loss/restart scenarios pass. Inventory.lua supplies deterministic legacy instance migration and earned-crate receipt rules. These remain integration modules. They are not connected to live Locker profiles, request menus, background recovery discovery or match rewards. Live feature flags remain false.
