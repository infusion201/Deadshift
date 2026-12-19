# Beta integration audit — base cefe9d2

Scope: tracked repository inventory, current and archived release layout, current source entry points and remote handlers, installer generation, existing automated suites, Blender geometry pipeline, and targeted runtime/data-path review. This is not a claim that every Roblox engine path or external service has been exercised. Archived Alpha 0.1–0.3 remain unchanged; CombatAlpha_0.4 is the current build.

## Findings addressed

- B was bound to both Gunsmith and capture. Capture now defaults to J; downed assistance uses K. Both have touch controls, and Gunsmith retains B.
- Capture used a thin center ray, insufficient for avatar width. Carry placement now uses a 3×4×3 collision sweep, with the existing reach, LOS, timer, escape and rescue checks retained. Real corner/avatar physics still need Studio validation.
- Gun FX were a short forward flash without confirmed endpoints. The server now supplies bounded per-pellet hit positions; a client pool renders non-colliding tracers and impact marks with distance, lifetime, count and quality caps.
- Successful head hits now have distinct confirmed-hit color. AERIAL SHIFT is emitted only from a server-confirmed final elimination made by an eligible trick shot; duplicate elimination protection remains in force.
- Training had targets but no guided flow. The optional 14-step guide observes accepted gameplay state and provides instructions; skipping never grants a reward or unlock.
- Settings supported only FOV/reduced motion. Backward-compatible defaults now cover mouse/ADS sensitivity, reduced flashes, effect quality, touch-button scale and five audio volume channels. Existing settings persistence handles explicit saves without changing ownership schemas.
- Imported models lacked UV coordinates. All 18 exports now include validated UVs. Knife grips are tapered, blades thinner and bevels finer. The geometry/index/grip contract remains synchronized.
- Public asset replacement had no review gate. AssetRegistry and the Edit-mode importer require explicit source/license/reviewer configuration, named component preflight, reject script-bearing models, and copy geometry only. No public model or fake asset ID is supplied.
- BakeR15 now includes six additional interaction/landing studies. Imported full-body overrides for held states loop correctly; landing feedback is visual only.

## Significant unresolved integration risks

| Area | Evidence / remaining work |
|---|---|
| Trading/gifting | Exchange, Inventory and TransferJournal have isolated recovery tests. The live cosmetic profile still uses boolean entitlements. No safe production migration/Locker trade bridge or background transaction discovery has been completed. Keep Trading false. |
| Crates | The Locker tab and match-completion awards connect through CrateRuntime/CrateService. Rewards and duplicate receipts have simulations. Background discovery, shutdown-safe award retries, challenges/events and published failure tests remain. Keep Crates false. |
| Ranked | Rating rules, queue architecture, per-player idempotency, season/Top 100 adapters exist. Whole-match durable recovery, mid-match reconnection, cross-server parties, AFK/surrender/penalty policy and full UI remain incomplete. Keep Ranked.Enabled false. No new 6v6 ranked queue is claimed. |
| Transport | CrossServer has temporary queue/reservation/teleport adapters; local parties are functional prototypes. Published place configuration and interruption/reconnect verification remain prerequisites. |
| Modes/maps | Local mode runtimes, 4v4/6v6 spawns and four maps are preserved. Headless rules tests are not objective interaction or twelve-client playtests. Spawn trapping, boundaries and performance remain unverified. |
| Second Chance | Separate disabled experiment and Studio-only free respawn preview remain. No actual checkout/durable paid respawn fulfillment. |
| Assets/audio | New geometry is original and editable. Creator Store registry is empty/disabled pending owner review. AudioConfig contains no uploaded IDs. Professional R6/R15 and first-person animation refinement, permissions and IK review remain. |
| Mobile | Touch controls, cancellation and sizing are connected. Per-button saved positioning, full remapping and physical-device ergonomic verification remain incomplete. |

No existing player data store names, ownership formats, receipts or rank thresholds were replaced. Paid products, live ranked, public trading, cross-server transport and crates remain disabled by default. Keep the existing Iron division rather than silently migrating ratings. No competitive stats, cosmetics fairness rules, power cooldowns, dash timing, or EXTINCTION threshold were changed.

## Verification

Run npm run lint, npm test, native luau-compile, art/verify.py and build.py --check. The suite covers actual server handler simulations, the actual revival/capture runtime with mocked Roblox geometry, persistence/transaction failure simulations and visual math. It does not run full Roblox physics, touch input, DataStores or TeleportService. STUDIO_TESTS.md and PUBLISHED_TESTS.md remain release gates.
