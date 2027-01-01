# DEADSHIFT changelog

## Studio presentation build

Added Blender handling and body studies, sampled runtime playback, new blade cross sections and receiver plates, finish maps and original sound cues. Connected the power lock to Gunsmith, added touch grid positioning, bounded power effects and differentiated empty reloads. Installer and automated presentation checks are synchronized. Studio and published validation remain open.

# Combat Alpha 0.3

## Functional beta systems

Added ranked surrender and conduct restrictions, leaderboard retry checks, durable seasonal eligibility, persistent trade blocking, cross-lobby recovery notices, UTC challenges, duplicate reward classification and gated direct shop offers. Added eight power exercises, local casual requeue, expired-job admission handling, manifest-driven animation imports and additional simulation coverage. Published-service flags remain disabled.


## Beta multiplayer and inventory integration

- Connected Locker exchanges, gifts, confirmation revisions, history and recovery to cosmetic profiles. Equipped items transferred away revert to the category default.
- Added cross-lobby friend rendezvous, intact ranked party matchmaking, rating-gap validation, balanced assignment, inactivity notices and reserved reconnect slots.
- Connected all four earned crate pools to completed matches, added reward reveal feedback, and separated crate and trade controls from the catalog category row.
- Added timed server checks for planting and defusing. Reserved rosters retain disconnected players’ power reservations during their grace period.
- Live services remain gated. Source, installer and test instructions are delivered together.


Based on draft #1 at 590f00a. Added shared move and equipment rules, server-timed actions, six classes, Gunsmith, procedural gear, Training drills, rematch opt-in, a deterministic installer build and headless regression checks.

Fixed feints shortening cooldowns, reloads completing across swaps, guard release overriding movement speed, client attack labels revealing the guard solution, unrestricted automatic fire input on semi-automatic classes and combat cooldown loss on character reset. Duos uses Warehouse. Team Elimination rounds last 60 seconds.

# Combat Alpha 0.4

Based on 60d8e1e. Added eight power prototypes, shared power definitions and runtime, unique team reservations, lock-in, persistent preset architecture and a disabled ranked foundation. Added mock persistence and ranked rule tests. Feint defaults to H to reserve E for future interactions. Remaining live services are documented in RANKED.md.

# Studio playtest candidate

Based on e81cb81. Added hold/release dash displacement (subsequently updated to an end-based cooldown). Added the local industrial lobby, nine selectable mode prototypes, objective scoring, Bunker, Dead City, a first-person gun model, and session FOV and reduced motion controls. Ranked and purchases remain disabled.

# Beta development

Based on b961a98. Added cosmetic presets and ownership checks, procedural finishes and knife silhouettes, isolated catalog previews, capped defeat and dash effects, streaks, dash status feedback, and server-local parties. Real purchases, online ranked and cross-server queue transport remain disabled or pending.

# Beta finalization

Based on 4c24458. Added opt-in MemoryStore queues, reserved match admission and return, ranked seasons and leaderboard projection, replay-safe cosmetic receipts, saved FOV and motion settings, teammate spectating, Sovereign collection previews and an asset-gated audio renderer. Published services, ranked and purchases default to disabled.

# Visual overhaul

Based on d37c06e. Added the Blender asset library and inspection reel, GLB exports, Studio import helper, local arm rig, avatar and gear animation, R15 bake script and geometry and pose tests. Existing Part models remain available as fallbacks. See CombatAlpha_0.4/art/README.md for the separate mesh import step.

# Main consolidation and exchange foundation

Preserved the complete development history through c52cb0c and backed up the previous main. Added disabled exchange rules and configurable free crate definitions. The exchange module is an isolated atomic-ledger prototype with revision confirmation, gifting and replay checks. Live inventory migration, UI, distributed recovery and earned crate integration remain unfinished.

# Durable transfer groundwork

Added per-profile escrow, commit decisions and restart recovery with 30 simulated lost-response cases. Added inventory migration and earned-crate receipt helpers. UI, production profile cutover, recovery discovery and match-reward wiring remain incomplete.

# Connected crate flow

Added the Locker Crates tab, reward pool and model previews, match-completion awards, persistent unopened inventory, server-selected rewards, replay-safe cosmetic receipts and delivery retry on load. Added a simulated award-to-Locker receipt flow test. Live crates stay disabled. Trading and gifting remain incomplete.

# Twelve-player variants

Added six 12-player mode configurations, lobby entries, six-person party capacity and six spawn markers per side. Added assignment and unique-power regression tests. Existing maps are reused pending twelve-client playtesting. Revival, capture, aerial action and paid second chance remain outstanding.

# EXTINCTION prototype

Connected server-confirmed streak progress, N/touch activation, five-second warning, a reduced-motion-aware sky effect and casual match victory. Added activation boundary and mode-gate tests. FFA score target changed to thirty. Downing, revival, capture, aerial action and paid respawn remain outstanding.

# EXTINCTION cinematic

Replaced the camera-relative sky spheres with a shared-origin timestamp-driven launch, charge, implosion and detonation sequence. Added rings, particles, atmospheric tint and title reveal with reduced-motion/mobile limits. Accepted activations now take precedence over score and roster completion and resolve once. Audio requires an authorized asset.

# Connected combat mechanics (base 8280e35)

Added combat-lethal downing, 15-second bleed-out, native E/touch hold revival, 40 HP recovery once per round, interruption/range/line-of-sight checks and final credit only on defeat. Added a four-second casual capture with gun accuracy/mobility penalties, explicit release, rate-limited three-press escape, damage-based teammate rescue and one-capture-per-victim-per-round protection. Existing in-progress dash, slide and weapon actions are stopped on incapacitation.

Added airborne S/touch manual shooting pose, once per jump, with increased server-calculated spread. Added procedural world poses, first-person gun positioning and a contextual HUD. Added separately labeled Casual Second Chance with disabled payments and opt-in Studio-only once-per-round respawn simulation. Live receipt fulfillment remains unfinished. No marketplace IDs or uploaded animation assets invented.

Added actual revival-runtime simulations and aerial server-action regressions. Existing regressions pass; installer regenerated. Studio feel, rig alignment, physical shield collisions, touch layout and published services remain unverified.

# One-second dash cooldown

Based on main dcc498b. Removed all gun-hold and equip-cycle eligibility logic. Dash remains immediate hold/release with an 8-stud tap, 24-stud maximum and 0.6-second maximum hold. A server-owned one-second cooldown begins at actual dash end (release, collision, timeout or interruption). Duplicate release requests and character reset cannot shorten it. Repeated dashes require no weapon swapping. Airborne dashes preserve vertical momentum/gravity instead of zeroing velocity. HUD and touch controls use the replicated cooldown deadline.

Replaced obsolete swap-recharge regressions with cooldown boundary, repeated-knife-dash, interruption, reset and swap-independence tests. Existing combat and visual systems are preserved. Studio latency, collision, aerial chains and touch feel still require manual verification.

# Beta integration polish (base cefe9d2)

Fixed B/Gunsmith/capture input collision; added J capture, K/touch teammate help, a body-sized capture sweep, server-confirmed pooled tracers/impacts/headshot feedback and duplicate-protected aerial-elimination recognition. Connected an optional Training guide and persistent accessibility controls with backwards-compatible settings validation. Ranked camera policy now disallows third-person switching. Preserved dash timing and all existing gameplay/stat definitions.

Refined knife geometry with thinner blades, contoured grips and finer bevels. Added UVs to all 18 GLBs and editable roughness texture source; rebuilt Blender assets, renders and the inspection reel. Added a disabled approved-asset registry and script-rejecting Edit-mode geometry importer. Expanded R15 baking to 57 procedural studies including downing, revival, capture, trick and landing. No third-party assets or audio/animation IDs invented.

Added settings/provenance/help/announcement regressions and UV verification. Updated current-main documentation to distinguish connected features, helper-only foundations and release blockers. Live services remain disabled; no Studio or published-server test pass is claimed.

Final movement review also flattened the dash's facing fallback, preventing a tilted avatar root from turning a vertical aim request into upward dash displacement. Added cardinal/diagonal and degenerate-facing regressions; the one-second end-based cooldown and vertical gravity preservation remain unchanged.

# Locker beta polish

Added owned-item filtering and literal name/rarity search to the existing Locker and Shop. Fixed empty-result preview and equip controls and refreshed filters from server profiles. Suppressed the unpublished Sovereign bundle price in the player-facing preview.

# Persistent reward delivery

Journaled completed ranked results and match-earned crate awards before distributing them. Added bounded retry workers and crate receipt recovery on player join. Existing profiles, season rules and feature gates remain in use.
