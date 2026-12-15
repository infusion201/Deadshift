# Studio and published testing

| Players | Setup | Verify |
|---|---|---|
| 1 | Install twice in Edit mode. Run Play, then use Training or set Config.Mode directly. | Short, medium and full dash against level floors and walls. Interrupt Q and touch. Change camera and FOV. Check all powers and both rigs. Preview all effects, rotate knives and inspect optics. |
| 2 | Server & Clients. Queue Duel. Repeat with incoming replication lag and phone emulation. | Attempt recharge at 0.49 s then at 0.5 s. Check equip spam, stance, recoil, Rewind, respawn, slide and wall chains. Check one effect per kill, no phantom kill on previews, and reduced motion. |
| 4 | Queue Duos. Invite, decline, transfer, leave and expire invitations. | Keep parties on one side. Reject duplicate teammate powers and allow the same opposing power. Verify guarding, mode cleanup and return to lobby after disconnect. |
| 8 | Queue each 4v4 mode and Free-for-all. | Simultaneous powers and eliminations, kill tags, plant/defuse, escort contest and overtime, score and respawn, sustained frame rate, cleanup and mobile layouts. |

Use a separate published test experience with API access for persistence. Verify cosmetic entitlement validation against a controlled test profile, concurrent writes, temporary DataStore failure, shutdown and rejoin. User-visible pricing remains proposed. Verify real marketplace requirements and validate configured product IDs and receipt retries before enabling any purchase path. Verify reserved servers and ranked persistence after those integrations are implemented.

## Visual kit checks

- **Solo** — Install twice with and without the [mesh pack](art/README.md). Verify original avatar, no duplicate gear, correct handedness, original Part fallback and a clear sight picture on all six classes. Try each example build and magazine, compare Gunsmith and in-hand components, and inspect every knife pair. Check the butterfly hinge and karambit ring throughout G.
- **Two clients** — Compare one R6 and one R15 avatar, including extreme body scales. Verify the ten stance attacks, four blade actions, blocks, feints and Z/X/V on each style. Compare contact to damage on both clients. Look for stuck limbs, misplaced weapons and stray gear after death, respawn, loadout changes and spectating.
- **Four clients** — Cycle M, aim during movement, switch guns and knives, reload partially full and empty magazines, slide, jump and run both wall sides. Tap and hold dash. Check 24 studs and 0.6 seconds maximum. Reject 0.49 seconds fully equipped with gun, accept 0.5 followed by knife equip. Try interrupted touch and reduced motion.
- **Eight clients** — Profile simultaneous casts, reloads and inspections with MicroProfiler and device emulation. Compare fallback and mesh memory, draw calls and frame times. Watch for arms obscuring the reticle, world gear rendered twice and animation leaks across rematches. Check narrow and wide screens and physical mobile hardware.
- **Private published place** — Verify every kit loads for non-owner accounts, both lobby and match places have matching indexes and assets, and cosmetic ownership and gameplay results are unchanged. Keep ranked and purchases off.
