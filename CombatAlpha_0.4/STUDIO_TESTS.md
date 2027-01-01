# Studio and published testing

| Players | Setup | Verify |
|---|---|---|
| 1 | Install twice in Edit mode. Run Play, then use Training or set Config.Mode directly. | Short, medium and full dash against level floors and walls. Interrupt Q and touch. Change camera and FOV. Check all powers and both rigs. Preview all effects, rotate knives and inspect optics. |
| 2 | Server & Clients. Queue Duel. Repeat with incoming replication lag and phone emulation. | Attempt another knife dash 0.999 s then 1.000 s after the previous dash ends. Check equip spam, stance, recoil, Rewind, respawn, slide and wall chains. Check one effect per kill, no phantom kill on previews, and reduced motion. |
| 4 | Queue Duos. Invite, decline, transfer, leave and expire invitations. | Keep parties on one side. Reject duplicate teammate powers and allow the same opposing power. Verify guarding, mode cleanup and return to lobby after disconnect. |
| 8 | Queue each 4v4 mode and Free-for-all. | Simultaneous powers and eliminations, kill tags, plant/defuse, escort contest and overtime, score and respawn, sustained frame rate, cleanup and mobile layouts. |

Use a separate published test experience with API access for persistence. Verify cosmetic entitlement validation against a controlled test profile, concurrent writes, temporary DataStore failure, shutdown and rejoin. User-visible pricing remains proposed. Verify real marketplace requirements and validate configured product IDs and receipt retries before enabling any purchase path. Verify reserved servers and ranked persistence after those integrations are implemented.

## Visual kit checks

- **Solo** — Install twice with and without the [mesh pack](art/README.md). Verify original avatar, no duplicate gear, correct handedness, original Part fallback and a clear sight picture on all six classes. Try each example build and magazine, compare Gunsmith and in-hand components, and inspect every knife pair. Check the butterfly hinge and karambit ring throughout G.
- **Two clients** — Compare one R6 and one R15 avatar, including extreme body scales. Verify the ten stance attacks, four blade actions, blocks, feints and Z/X/V on each style. Compare contact to damage on both clients. Look for stuck limbs, misplaced weapons and stray gear after death, respawn, loadout changes and spectating.
- **Four clients** — Cycle M, aim during movement, switch guns and knives, reload partially full and empty magazines, slide, jump and run both wall sides. Tap and hold dash. Check 24 studs and 0.6 seconds maximum. Reject dashes during the one-second end-based cooldown; allow another while still holding knives afterward. Try interrupted touch and reduced motion.
- **Eight clients** — Profile simultaneous casts, reloads and inspections with MicroProfiler and device emulation. Compare fallback and mesh memory, draw calls and frame times. Watch for arms obscuring the reticle, world gear rendered twice and animation leaks across rematches. Check narrow and wide screens and physical mobile hardware.
- **Private published place** — Verify every kit loads for non-owner accounts, both lobby and match places have matching indexes and assets, and cosmetic ownership and gameplay results are unchanged. Keep ranked and purchases off.

## Five combat mechanics (required; not yet executed)

- Run Duel, Duos, 4v4 and 6v6 elimination. Lethal hits should down, not award a kill. Check 15-second bleed-out and an aimed finishing shot. Verify final credit/effect exactly once, including multiple simultaneous pellets, disconnect and team wipe.
- With a standing ally, hold E/touch for 2.9s then cancel: no revive. Hold for 3s: 40 HP. Repeat after another down: no second revive. Interrupt by damage, obstruction, moving beyond 7 studs, attacking and disconnecting. Verify original power cooldowns and spent dash remain unchanged.
- Equip a gun, J near a downed enemy. Check four-second release, wall/corner collision, slow movement, spread penalty and disabled movement/powers. Test manual release, three paced escape presses, rescue by hitting the captor, captor death/disconnect and rejected recapture. Verify actual bullet interception without enlarged hitboxes or physics flinging.
- With each of six guns, jump then S and shoot manually downward. Check first/third-person poses, grip alignment, existing recoil, increased spread, normal S movement, F+S guard priority, no additional impulse and one pose per jump. Check ADS during the pose. Test R6, R15 and avatar scales.
- Test native mobile revive hold/cancel, Escape/Release, Aerial pose and button overlap with dash/guard/weapon buttons. Verify focus changes cannot leave a hold active.
- Select Casual Second Chance: published purchase requests must remain unavailable. In Studio only, explicitly opt into Config.SecondChance.StudioPreview, test one free preview respawn while a teammate keeps the round alive, reject repeats and ordinary/ranked modes. Disable preview afterward.
- Test 12-player simultaneous downs/captures, round cleanup, rematches, no lingering prompt or connection growth, and preservation of end-based dash cooldown.

## End-based dash cooldown

Test tap, medium hold, full hold, wall collision, downing and death during dash. Each starts exactly one cooldown on ending. Spam Q release and equip requests; verify no early readiness. Hold knives throughout several consecutive dashes. Test mobile release/cancel/focus loss. Airborne dashes must preserve gravity and cannot generate upward velocity; repeat above an open floor to confirm eventual landing. Chain slide-jump, wall-run and wall jump without resetting their existing limits. Verify latency cannot bypass server timing even if the local countdown reaches zero first.

## Beta polish acceptance — not yet performed

- **One client:** install twice; import updated GLBs; complete/skip/restart the Training guide. Check B Gunsmith vs J capture, all six guns, actual tracer endpoints on walls/targets, head/body feedback, UV/model fit, magazine movement, ADS and new landing pose. Review all 57 baked studies on R15; verify R6 procedural fallback.
- **Two clients:** down an ally and send K/touch assistance; confirm enemies receive no marker, five-second rate limit, three-second expiry and native revive progress. Carry a downed opponent around tight corners, doorways and other avatars. Verify body sweep release and no flinging/clipping.
- **Four clients:** confirm aerial elimination message appears once only on a final qualifying gun elimination, never on a down, assist, training target or duplicate shot. Exercise real server pellet endpoints with shotgun spread and latency. Check full movement chains and one-second dash boundary without swapping.
- **Eight clients:** measure simultaneous power/gun/effect load, collision, round objectives and cleanup. Confirm custom weapon registry fallback and installed approved kits preserve stats and sights.
- **Twelve clients:** test 6v6 and FFA, heavy fire with pooled effects (96 local-part cap), several captures/revives, low-quality/reduced-flash modes and mobile frame times. Verify no scene-wide opaque flashes.
- On physical touch devices, test larger/smaller controls, hold cancellation, inspect/wall-jump buttons and accessibility menu input suppression. Button positions are not individually remappable yet; check overlap at each size.
- Save each accessibility setting, reconnect, simulate failed profile loads/saves and confirm ownership is unchanged. Check audio category mute with real authorized test cues. No shipped sound IDs exist.

Open Locker and Shop on desktop and phone. Check default ownership filters, literal search, empty results, rotating previews and successful equip after a profile refresh. Verify a storage failure leaves the equipment unchanged and reports the failure. Inspect Sovereign bundle previews for unpublished pricing.

## Connected mode and interface checks

- One client: install twice in Edit mode, launch Training, test every input and the one-second knife dash cooldown. Open Locker and Shop at small phone and desktop resolutions. Check that all six cosmetic category buttons remain accessible alongside the Locker exchange and crate tabs.
- Two clients: run Duel to completion and rematch. With isolated testing profiles exercise the trade/gift checklist. Verify disabled service messages with default flags. Desktop clicks and touch taps must show the same final give/receive review.
- Four clients: play Duos through a bleed-out, revive, team wipe and between-round loadout change. Test local party cancellation.
- Eight and twelve clients: run each team mode at its configured roster size. In Kill Confirmed verify denied and collected tags. In Bomb Defusal interrupt holds by leaving range or breaking sight, then complete a valid plant and defuse on alternate sides. In Payload compare equal distance and full completions, contested escort and overtime. In FFA verify individual scoring. Disconnect during the EXTINCTION countdown and check that only one result is announced.
- Repeat with simulated latency and the device emulator. Record frame time, peak memory, inbound/outbound network rates and delayed prompt behavior. Recheck on a physical mobile device. Studio alone cannot verify cross-server or policy behavior.

## Functional milestone checks

Run each case in Server & Clients and repeat touch interactions in the device emulator. Record the client count, build commit, device, network delay, observed result and server errors.

- **One client:** complete Training Guide exercises for each power, toggle the moving dummy and block drill, compare combo damage after a pause longer than 1.2 seconds, and verify repeat dashes with knives equipped.
- **Two and four clients:** run Duel and Duos to completion. Return to the lobby and opt in individually to the previous mode. Check party members who decline remain in the lobby. Exercise revive, finish, guard, capture and spectating under latency.
- **Eight and twelve clients:** play both team sizes of Deathmatch, Elimination, Kill Confirmed, Bomb Defusal and Payload. Record a timer expiry, both objective victories, a contested checkpoint, a tag denial, simultaneous eliminations and a disconnect/rejoin during preparation. Test both FFA sizes and duplicate powers. Verify that only eligible casual modes accept EXTINCTION.
- **Physical mobile:** record frame time and memory with every power active. Check hold/release and interrupted touch, surrender voting, blocking/unblocking a trade partner, bundle previews and reward reveal. Record visual or input overlap separately from server correctness.

## Presentation pass acceptance

| Session | Exercise and record |
| --- | --- |
| Solo | Import the original mesh pack, color/roughness maps and reviewed cues. Inspect each paired blade, switch every magazine/optic, compare empty and tactical reloads, and test all eight power silhouettes. A scoped weapon must settle on the optic. Check every volume at zero. |
| Two players | Compare R15 and R6 uppercuts, feints, parries, guard breaks, downing, capture and revive from both cameras. Repeat under 150 ms simulated lag. Check that the visual contact neither grants nor delays damage. Disconnect and rejoin during preparation. |
| Four players | Use phone emulation in landscape and a physical touch device. Test Left, Right and Raised grids at every button size, interruptions and saved settings after rejoin. Select a power and confirm the weapon screen opens only after server acceptance. |
| Eight players | Run each 4v4 objective with overlapping casts. Review counterplay indicators, ADS transitions, mobile particle counts, reduced flash/motion and cleanup. Test score, rematch and allowed killstreaks. |
| Twelve players | Repeat objectives in 6v6, with spectators and a reconnect. Record client frame time, memory, network and impact on the server before and after a full match. Check separate device performance during simultaneous effects and the EXTINCTION sequence. |

Use two accounts under the private published experience to verify mesh, texture and audio permissions. Follow PUBLISHED_TESTS.md for transaction interruptions, DataStore failure, teleports, reconnection and receipt replay before any production flag changes.
