# Published test environment

Use a separate private Roblox experience with two published places in the same experience. Install the generated installer in both. Keep Config.Mode set to Lobby. Fill in LobbyPlaceId and MatchPlaceId in ReleaseConfig.lua, use an isolated QueueNamespace, and enable CrossServer in this test deployment. Studio uses the local queue. Never point an experimental test at production data.

## Casual transport

Start two public lobby jobs. Form a party inside one job, and queue it alongside parties or solo players in the other job. Verify users are assigned once and parties share a team. This version transports local parties across servers. Inviting friends directly from a different lobby job and parties spanning lobby jobs are outstanding.

Verify concurrent joins, cancel while waiting, cancel after assignment, expired entries, retry on TeleportInitFailed, an incomplete arrival after 90 seconds, and return to the lobby at completion. Confirm a reserved job accepts only a verified roster member, rejects the wrong PrivateServerId, and does not run a second copy when another job claims the reservation. Try Reconnect from the lobby before the arrival window closes. Mid-match slot restoration and persistence of a partially completed match remain outstanding.

The queue uses one MemoryStore hash-map entry with up to 48 party tickets. Benchmark quotas and payload limits before expanding. Lobby signs report local queued counts. Match quality, fair queue aging and cross-region behavior require live testing.

## Ranked

Leave Ranked.Enabled false outside the controlled test. In a private published test, configure SeasonStart as a UTC Unix timestamp, then enable the Ranked flag. Use eight solo testers and two lobby jobs. Verify five placements, wins and losses, rank thresholds, the ordered Top 100, 56-day rollover and previous-season Gold Prism claims for accounts with at least 20 matches. Verify both completed match scoring and a one-sided departure after two rounds. Earlier remakes and two-sided departures produce no RP. Current rating writes retry per user. Durable whole-match reconciliation and mid-match reconnect remain outstanding. Test failure between individual writes and leaderboard repair before enabling ranked.

## Purchases and settings

Leave ReleaseConfig.Purchases false until validation. Configure only actual developer product IDs and explicit cosmetic entitlement lists. Verify product pricing through Roblox before adding purchase prompts. This build contains a ProcessReceipt storage handler, with no client purchase prompt. Test duplicate receipts, disconnect between receipt and UI refresh, an invalid catalog entry and DataStore failures. Equip or reopen the Locker to refresh saved inventory. Test FOV and reduced motion across sessions and after failed profile reads.

Further verify all nine modes using STUDIO_TESTS.md, with special attention to spectator camera, bomb prompt range, payload overtime, death and return to lobby. This document records required tests. No Roblox Studio or published multiplayer run was performed in the development environment.

Second Chance remains unavailable. Before implementing/activating checkout, verify a legitimate product and actual price, durable idempotent fulfillment, stale-round policy, retries, shutdown/rejoin and no charging after round closure. Config.SecondChance.Enabled is not sufficient to enable payments. Confirm StudioPreview cannot grant respawns in a published server. Test capture ownership reconciliation, prompt holds and final credit under latency with twelve clients before considering these mechanics release-ready.

## Beta settings and asset gates

Use isolated test profiles to verify old two-field settings migrate to optional accessibility defaults and successful updates persist sensitivity, quality, touch scale and volumes. Rapid changes should coalesce into a debounced save; failed writes must report the existing storage error without clearing ownership. Test published audio/mesh/animation permissions under the actual experience owner, including unauthorized assets falling back safely. Registry review metadata does not replace license verification.

The new guide and local feedback do not award inventory, XP or RP. Do not infer completion of cross-server parties, live trading/gifting or ranked whole-match reconciliation from their helper tests; AUDIT.md enumerates those remaining integration blockers. Keep ReleaseConfig flags and Ranked.Enabled off.

In the private test experience, equip a cosmetic through a filtered Locker list, rejoin and confirm the equipped item persists. Verify the owned list refreshes after a crate grant and a delayed profile response.

For ranked and crate recovery, use isolated published test data. Interrupt delivery after the first recipient, stop the server, then start another server with the same test configuration. Check that the pending record drains, every recipient receives the original result or award once, and already granted recipients retain their original history. Repeat with a failed pending-record deletion and a failed leaderboard write. An outage before the initial journal write succeeds can still lose a result or award. Test overlapping ranked deliveries for leaderboard freshness.
