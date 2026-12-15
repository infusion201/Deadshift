# Studio and published testing

| Players | Setup | Verify |
|---|---|---|
| 1 | Install twice in Edit mode. Run Play, then use Training or set Config.Mode directly. | Short, medium and full dash against level floors and walls. Interrupt Q and touch. Change camera and FOV. Check all powers and both rigs. Preview all effects, rotate knives and inspect optics. |
| 2 | Server & Clients. Queue Duel. Repeat with incoming replication lag and phone emulation. | Attempt recharge at 0.49 s then at 0.5 s. Check equip spam, stance, recoil, Rewind, respawn, slide and wall chains. Check one effect per kill, no phantom kill on previews, and reduced motion. |
| 4 | Queue Duos. Invite, decline, transfer, leave and expire invitations. | Keep parties on one side. Reject duplicate teammate powers and allow the same opposing power. Verify guarding, mode cleanup and return to lobby after disconnect. |
| 8 | Queue each 4v4 mode and Free-for-all. | Simultaneous powers and eliminations, kill tags, plant/defuse, escort contest and overtime, score and respawn, sustained frame rate, cleanup and mobile layouts. |

Use a separate published test experience with API access for persistence. Verify cosmetic entitlement validation against a controlled test profile, concurrent writes, temporary DataStore failure, shutdown and rejoin. User-visible pricing remains proposed. Verify real marketplace requirements and validate configured product IDs and receipt retries before enabling any purchase path. Verify reserved servers and ranked persistence after those integrations are implemented.
