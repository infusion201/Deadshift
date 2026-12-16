# Connected combat mechanics

Base: main 8280e35. The installer includes Revival.lua and CombatMechanicsUI.lua automatically. Run the installer in Edit mode as described in README.md. Existing maps, combat statistics and the hold/release dash with 0.5-second gun-equipped recharge are unchanged.

| Feature | Status | Current behavior |
|---|---|---|
| Downed state | Implemented but requires Studio testing | Lethal combat damage in elimination modes leaves 1 internal HP and a 15-second server timer. Crawl at 4 studs/s; shooting, powers, melee, jumping and dashing blocked. Additional damaging hits finish the victim. Credit and cosmetic elimination effects occur only on final defeat. |
| Teammate revival | Implemented but requires Studio testing | Hold the native E/touch proximity prompt for 3 seconds within 7 studs and clear line of sight. Restore 40 HP once per victim per round. Releasing, taking damage, combat actions, capture, range/LOS loss, death or disconnect interrupts progress. Cooldowns and dash eligibility are not restored. |
| Capture | Implemented but requires Studio testing | Equip a gun, approach a downed enemy, press B/touch Capture. Carry for at most 4 seconds at 8 studs/s, with 1.6x spread; no powers, slide, wall-run, dash or weapon switching. B releases. Captive presses Escape/B three times, at least 0.35s apart. Damaging the captor rescues the victim. One capture per victim per round. Capture is disabled in ranked. |
| Aerial trick shot | Implemented but requires Studio testing | While airborne with a gun, press S or touch Aerial pose. S continues normal backward movement; guarding takes precedence. Pose lasts 0.85 seconds, once per jump, and applies 1.6x spread to the existing shooting path across all six classes. Aim and shoot manually; no extra damage, impulses, targeting or dash reset. |
| Casual Second Chance | Partially implemented | Separate lobby mode, unavailable-payment UI, server mode/ranked/death checks and once-per-round Studio preview respawn. Actual marketplace checkout and durable respawn receipt fulfillment are unfinished and disabled. |

A team with no standing members loses the round; remaining downed players are finalized once before round closure. Bleed-out is not paused by capture. Finishing uses the existing manually aimed damage path, not an automatic execution. Capture selects only an eligible downed enemy within reach and line of sight. The captive's ordinary avatar hit geometry can intercept enemy shots; no invisible expanded shield or invulnerability is added. Shield/body collision behavior requires Studio verification.

## Second Chance testing and external blocker

Use Config.Mode = "CasualSecondChance" for a direct test. Config.SecondChance.StudioPreview may be explicitly enabled **only for Studio testing**. It performs a free simulated respawn, not a purchase. The server also checks RunService:IsStudio(), active round, final elimination, membership, mode and unused allowance. The round must still be active with a standing teammate. The HUD accurately labels payments unavailable. Leave StudioPreview false normally.

The proposed 15 Robux price is not verified marketplace pricing. ProductId is zero. Enabled is false and is not an activation switch: no paid respawn receipt handler exists. Shipping this feature still requires a legitimately configured product, verified marketplace price, durable receipt-to-round entitlement handling, stale/closed-round fulfillment policy, retry/rejoin tests and published validation. The existing cosmetic receipt handler is untouched. Never charge a player for an unfulfillable round.

## Animation and input limits

New Downed, Captive, Revive, Capture and Trick poses are procedural R15/R6 joint targets, not uploaded professional animations. Crawling has alternating limb motion; captive and captor use different poses. First-person gun/hand transforms lower the trick-shot weapon and hide it while downed. Hands continue using existing grip alignment and recoil. Authored clips and first-person leg geometry are still needed for a polished between-the-legs silhouette. No camera inversion or forced targeting occurs.

Mobile uses native hold prompts plus contextual Capture/Release/Escape and Aerial pose buttons. Validate button overlap, input cancellation and camera alignment on real touch devices. Native prompt progress and the HUD show revival timing. This is implementation with headless tests, not a claim of polished movement or finished animation assets.

## Automated verification

`npm test` compiles Luau, checks installer synchronization and geometry, and runs all previous regression suites. mechanics.spec.luau executes the actual Revival runtime with mocked Roblox services, prompts, geometry and time: 2.99/3-second revive boundary, once-per-round revival, hold cancellation, obstruction, 15-second bleed-out, four-second capture, rate-limited escape, recapture rejection, damage rescue, finishing, duplicate finalization, disconnect and inactive-round cleanup. spec.luau exercises actual aerial action handling, repeated activation, grounded/guard/downed rejection and disabled Second Chance configuration. Existing twelve-player, weapon, dash, ranked and inventory tests remain in the suite.

No Studio or published-server playtest was performed in this environment. Collision, network ownership, ProximityPrompt ordering, procedural appearance, accessibility and touch usability require the manual tests below.
