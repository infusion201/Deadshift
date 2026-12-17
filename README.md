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

The Locker now includes a connected Crates tab. With ReleaseConfig.Crates enabled in an isolated published test deployment, completed non-training matches award an Industrial crate. Players can inspect exact probabilities, confirm opening and receive a persisted cosmetic entitlement. Duplicate cosmetics preserve the existing entitlement without extra gameplay value. Other configured collections are previewable but currently have no automatic award source.

CrateService reserves the selected reward durably before granting through CosmeticStore receipts. Loading the Crates tab retries unfinished delivery. Test response loss, receipt failures, rejoin, mobile layout and all previews before enabling publicly. Automatic background discovery and shutdown-safe match-award retries remain outstanding. Trading and gifting interfaces and live inventory migration remain unfinished.

## Twelve-player variants

The lobby includes TeamElimination12, TeamDeathmatch12, KillConfirmed12, BombDefusal12, PayloadEscort12 and FreeForAll12. Existing four-player team variants remain available. Set Config.Mode to one of these identifiers for direct Studio tests. Team variants assign six unique powers from the eight-style roster. Party capacity is six; the queue still rejects parties larger than the selected mode permits. Maps have six spawn markers per side.

Configure the Roblox place's maximum player count to at least 12 before published testing. Existing maps are reused and have not yet been balanced or performance-tested with twelve clients. Test all objective scoring, spectator targets, mobile scoreboard layout and replication under load.

Downing, revival, capture and aerial shooting now have connected server handlers, controls, HUD and procedural poses. See [combat mechanics](CombatAlpha_0.4/COMBAT_MECHANICS.md) for controls, automated coverage and Studio requirements. Casual Second Chance is a separately labeled prototype; live purchase fulfillment remains unfinished and disabled.

## EXTINCTION prototype

Casual Deathmatch, Kill Confirmed and FFA variants expose a persistent streak indicator and N/touch activation at twenty consecutive confirmed eliminations. A five-second warning precedes opposing-player elimination and victory. The match permits one activation. The blast does not feed elimination streaks. Ranked and objective modes reject activation. Reduced motion suppresses the local sky effect. Audio remains unconfigured.

FFA's score target is now 30 so the twentieth elimination does not immediately end the match before activation. Normal score victory can still end a match during the warning. Test activation, disconnects, scoring races, twelve clients, mobile layout and visual comfort in Studio. See the combat mechanics status below for the subsequent update.

## EXTINCTION cinematic

The five-second warning now drives a shared-origin 3D ascent, trail, charged sphere, implosion, expanding shells, three segmented rings, energy particles and a title reveal. Client geometry is synchronized with workspace server time and cleaned up after 7.5 seconds. Touch devices use fewer ring segments and particles. Reduced motion suppresses bright point lighting and contrast. The camera is never forced or shaken.

An accepted activation takes precedence over score and roster checks until its single detonation decision. Studio must verify countdown replication, client joins, twelve-player frame times, visibility from every map position, cleanup and simultaneous score/disconnect outcomes.

ExtinctionCinema.SoundId is intentionally empty until an authorized deep explosion sound is supplied.

## Combat mechanics update

Based on main `8280e35`. [Feature status and controls](CombatAlpha_0.4/COMBAT_MECHANICS.md) distinguish simulated runtime verification from outstanding Studio playtests. Existing EXTINCTION, weapons, assets and signature dash rules are preserved.

## Current dash rules

Hold Q (or the mobile Dash button) to dash immediately; release to stop. Tap up to 8 studs, full hold up to 24 studs, maximum hold 0.6 seconds. A one-second cooldown starts when the dash ends. **Weapon swapping is no longer required**: keep dual knives equipped and dash again when the HUD says DASH READY. Swapping, powers, revival and resetting cannot shorten the cooldown.
