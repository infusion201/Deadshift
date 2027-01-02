# Current release checklist

This is a beta development/playtest candidate, not a production release. [Audit and remaining risks](AUDIT.md) records the verified scope. Main is the delivery branch; older draft-stack merge instructions are obsolete.

| System | Status | Evidence / next gate |
|---|---|---|
| One-second end-based knife dash | Implemented and automatically tested | Hold/release, 8–24 studs/0.6s, repeat without swapping, collision helper, reset/replay gates. Studio physics/latency still required. |
| Movement/cameras | Implemented but requires Studio testing | Sprint, slide-jump, wall-run/jump, weight, first/third person. Ranked uses first-person camera policy. Twelve-player traversal/latency unverified. |
| Six guns and Gunsmith | Implemented and automatically tested | Statistics, attachment caps, timing and validation. Actual viewmodel/optic alignment still requires Studio. |
| Gun feedback | Implemented but requires Studio testing | Server-confirmed pellet endpoints/headshot feedback, capped local tracer pool, impacts and audio integration. |
| Eight powers/manual combat/guard | Partially implemented | All 24 active power runtime paths execute in simulated geometry. Full engine effects, counterplay balance and final per-power clips need playtesting. |
| Downing/revival/capture | Implemented but requires Studio testing | Runtime simulations, teammate assistance, body sweep, progress, escape/rescue. Physical shield/corner behavior remains unverified. |
| Trick shots | Implemented but requires Studio testing | Manual pose, accuracy cost, once-per-jump, confirmed final-elimination announcement. First-person legs/final art still outstanding. |
| Local lobby/modes/maps/parties | Implemented but requires Studio testing | Existing 1v1/2v2/4v4/6v6 and FFA variants preserved; no full mode engine playtest claim. |
| Training guide | Partially implemented | Connected movement, combat and eight power-specific exercises with server-observed practice feedback. Teammate revival lesson requires team play; advanced tutorial scenarios remain. |
| Presets/settings/cosmetic ownership | Implemented but requires published-server testing | Existing safe load/write architecture, backward-compatible accessibility settings, mocked validation. |
| Locker/shop/cosmetic previews | Partially implemented | Existing equipment/catalog/preview flow preserved. Bundle contents and ownership counts are displayed. Real products, pricing and checkout tests remain. |
| Trading/gifting | Partially implemented | Locker, gift review, profile-backed ownership, replay and recovery worker connected. Published crash, policy and budget validation outstanding. Disabled. |
| Free earned crates | Implemented but requires published-server testing | Connected Locker rewards/opening/receipts. Daily completion and weekly elimination challenges award crates. Interrupted award/opening delivery uses persistent receipts and retry workers. Disabled. |
| Ranked/transport | Partially implemented | Rating/season/Top 100/queue/reservation adapters. Result delivery, cross-lobby friend invitations, party rating checks and reserved re-entry connected. Published verification outstanding. Disabled. |
| Blender visual pack | Implemented and automatically tested | 18 GLBs, UVs, geometry/index/grip validation, editable sources and rendered previews. Studio import and mobile GPU budget unverified. |
| Approved public assets | Blocked by external configuration | Registry/importer connected; no third-party assets authorized/configured. |
| Animation/audio | Blocked by missing assets | 57 editable R15 procedural studies; final R6/first-person clips, sound recordings and upload permissions required. |
| Paid purchases/Second Chance | Blocked by external configuration | Configured direct cosmetic offers use gated native checkout and receipts; paid respawn fulfillment remains unfinished. |
| Production release | Blocked by external configuration | Studio/device tests, private published experience, budgets/permissions, persistence/teleport failure verification. |

Never enable live services solely because mocks pass. Use one, two, four, eight and twelve clients as specified in STUDIO_TESTS.md; capture actual results separately.

Locker name and rarity search, ownership filtering and empty-selection handling are connected. Studio touch layout and published inventory refresh still require verification.

Ranked results and match crate awards now persist pending delivery and retry across servers. The automated suite covers replay and interrupted delivery against mock storage. Published budget, leaderboard ordering, service failures before the first write and reconnect into a live match remain release gates. Use the published transfer checks before enabling trading.

See [animation delivery contract](ANIMATION_IMPORT.md), [ranked conduct rules](RANKED.md), [Studio procedures](STUDIO_TESTS.md) and [published service procedures](PUBLISHED_TESTS.md). Real-device frame-time, asset permissions, actual platform checkout, storage quotas and transport behavior remain release gates.

## Presentation milestone

The repository now includes a finger-weighted reference rig, nine weapon handling actions, Crown Flourish, five body actions, revised six-gun and paired-blade meshes, ten finish map pairs, 32 original sound files and three new rendered previews. Source, GLB geometry checks, asset integrity checks and simulated actions are available. Studio rig retargeting, physical mobile profiling, final animation coverage, mix approval and private published tests are outstanding. Follow [presentation installation](art/PRESENTATION.md) and [test procedures](STUDIO_TESTS.md).

Gatehouse adds one original catalog weapon with 44 options. The PDF's remaining 998 entries are design data. Import and permission-test the optional meshes in a private place, check every option in both cameras, and verify cache limits, hybrid zoom, ADS-only laser visibility, touch navigation and persistent presets before beta sign-off.
