# DEADSHIFT

The current game is in [CombatAlpha_0.4](CombatAlpha_0.4/README.md). Main includes the successive combat, movement, cosmetic and visual milestones. Alpha 0.1–0.3 are archived prototypes.

This is a **beta development/playtest build**, not production-ready. Studio multiplayer, mobile devices, asset permissions and published services remain unverified. [Current release checklist](CombatAlpha_0.4/RELEASE.md) · [Audit and blockers](CombatAlpha_0.4/AUDIT.md).

## Launch in Roblox Studio

1. Open a separate test place in Edit mode and back it up.
2. Run the complete [Studio installer](CombatAlpha_0.4/CombatAlpha_Installer.lua) in the Command Bar. It installs the client/server/modules, lobby and procedural map/model fallbacks. Reinstall only in Edit mode; back up local Config/template edits first.
3. Keep Config.Mode = "Lobby", or use "Training" for a one-player baseline. Press Play; approach a mode pillar and interact. Use Server & Clients for multiplayer.
4. For detailed visual meshes, follow the [art import guide](CombatAlpha_0.4/art/README.md). GLBs are not automatically uploaded by the installer. Player avatars remain unchanged.
5. Complete the [Studio tests](CombatAlpha_0.4/STUDIO_TESTS.md), then the [private published tests](CombatAlpha_0.4/PUBLISHED_TESTS.md).

## Current movement and combat

Hold Q/touch Dash for an immediate movement burst; release to stop. Tap up to 8 studs, full hold up to 24, maximum hold 0.6 seconds. A **one-second cooldown starts when the dash ends**. Keep knives equipped and repeat; no weapon swapping is required. Sprint, slide-jump, wall-running, weapon weight, powers and manual directional combat remain in place.

[Controls and installation](CombatAlpha_0.4/README.md) · [Downing/revival/capture](CombatAlpha_0.4/COMBAT_MECHANICS.md) · [Gunsmith](CombatAlpha_0.4/GUNSMITH.md) · [Modes](CombatAlpha_0.4/MODES.md).

## Latest beta integration work

- Capture moved to configurable J to resolve the B/Gunsmith conflict; K/touch asks teammates for revival. Capture uses a body-sized wall sweep.
- Server-confirmed tracers, impacts, headshot markers and AERIAL SHIFT elimination feedback; bounded client effect pooling.
- Optional Training guide; persistent accessibility settings for sensitivity, ADS sensitivity, effects, touch sizing and five audio channels.
- Refined original knives, UV-mapped mesh exports, editable Blender/inspection files, new renders and six additional editable R15 animation studies.
- Owner-reviewed Creator Store asset registry and geometry-only importer. No unapproved assets or fabricated IDs.

The existing EXTINCTION cinematic, eight powers, six classes, 4v4/6v6 variants, twelve-player FFA, local parties, cosmetic inventory and crate adapters are preserved. Actual game feel and visual fit require Studio evaluation.

## Services remain gated

Live purchases, ranked, trading, cross-server transport and crates are disabled by default. The crate Locker flow is connected but requires published storage testing. Trading/gifting escrow and recovery helpers still lack a completed live inventory/UI migration bridge. Ranked/transport foundations still need whole-match recovery, cross-server party and mid-match reconnect work. Casual Second Chance remains a separate disabled payment experiment. No paid competitive advantages are added to standard modes.

Run `npm ci`, `python3 build.py`, `npm run lint`, and `npm test` from CombatAlpha_0.4. These are compilation, geometry, simulated gameplay and mocked persistence checks—not Studio or published-server tests.

The Locker now defaults to owned cosmetics and supports name and rarity search. Toggle All items for catalog previews.

Ranked results and match-earned crates now use persistent pending delivery records in gated test deployments. See the published testing guide for restart and duplicate-delivery checks.
