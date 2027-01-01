# Published test environment

Use a separate private Roblox experience with two published places in the same experience. Install the generated installer in both. Keep Config.Mode set to Lobby. Fill in LobbyPlaceId and MatchPlaceId in ReleaseConfig.lua, use an isolated QueueNamespace, and enable CrossServer in this test deployment. Studio uses the local queue. Never point an experimental test at production data.

## Casual transport

Start two public lobby jobs. Form a party inside one job, and queue it alongside parties or solo players in the other job. Verify users are assigned once and parties share a team. This version transports local parties across servers. Inviting friends directly from a different lobby job and parties spanning lobby jobs are outstanding.

Verify concurrent joins, cancel while waiting, cancel after assignment, expired entries, retry on TeleportInitFailed, an incomplete arrival after 90 seconds, and return to the lobby at completion. Confirm a reserved job accepts only a verified roster member, rejects the wrong PrivateServerId, and does not run a second copy when another job claims the reservation. Try Reconnect from the lobby before the arrival window closes. Mid-match slot restoration and persistence of a partially completed match remain outstanding.

The queue uses one MemoryStore hash-map entry with up to 48 party tickets. Benchmark quotas and payload limits before expanding. Lobby signs report local queued counts. Match quality, fair queue aging and cross-region behavior require live testing.

## Ranked

Leave Ranked.Enabled false outside the controlled test. In a private published test, configure SeasonStart as a UTC Unix timestamp, then enable the Ranked flag. Use eight solo testers and two lobby jobs. Verify five placements, wins and losses, rank thresholds, the ordered Top 100, 56-day rollover and previous-season Gold Prism claims for accounts with at least 20 matches. Verify both completed match scoring and a one-sided departure after a live round. Pre-combat remakes and two-sided departures produce no RP. Current rating writes retry per user. Exercise durable delivery and mid-match admission under failure. Test failure between individual writes and leaderboard repair before enabling ranked.

## Purchases and settings

Leave ReleaseConfig.Purchases false until validation. Configure only actual developer product IDs and explicit cosmetic entitlement lists. Verify product pricing through Roblox before adding purchase prompts. A configured eligible offer can open the native prompt. ProcessReceipt grants the server-mapped items. Test duplicate receipts, disconnect between receipt and UI refresh, an invalid catalog entry and DataStore failures. Equip or reopen the Locker to refresh saved inventory. Test FOV and reduced motion across sessions and after failed profile reads.

Further verify all nine modes using STUDIO_TESTS.md, with special attention to spectator camera, bomb prompt range, payload overtime, death and return to lobby. This document records required tests. No Roblox Studio or published multiplayer run was performed in the development environment.

Second Chance remains unavailable. Before implementing/activating checkout, verify a legitimate product and actual price, durable idempotent fulfillment, stale-round policy, retries, shutdown/rejoin and no charging after round closure. Config.SecondChance.Enabled is not sufficient to enable payments. Confirm StudioPreview cannot grant respawns in a published server. Test capture ownership reconciliation, prompt holds and final credit under latency with twelve clients before considering these mechanics release-ready.

## Beta settings and asset gates

Use isolated test profiles to verify old two-field settings migrate to optional accessibility defaults and successful updates persist sensitivity, quality, touch scale and volumes. Rapid changes should coalesce into a debounced save; failed writes must report the existing storage error without clearing ownership. Test published audio/mesh/animation permissions under the actual experience owner, including unauthorized assets falling back safely. Registry review metadata does not replace license verification.

The new guide and local feedback do not award inventory, XP or RP. Do not infer completion of cross-server parties, live trading/gifting or ranked whole-match reconciliation from their helper tests; AUDIT.md enumerates those remaining integration blockers. Keep ReleaseConfig flags and Ranked.Enabled off.

In the private test experience, equip a cosmetic through a filtered Locker list, rejoin and confirm the equipped item persists. Verify the owned list refreshes after a crate grant and a delayed profile response.

For ranked and crate recovery, use isolated published test data. Interrupt delivery after the first recipient, stop the server, then start another server with the same test configuration. Check that the pending record drains, every recipient receives the original result or award once, and already granted recipients retain their original history. Repeat with a failed pending-record deletion and a failed leaderboard write. An outage before the initial journal write succeeds can still lose a result or award. Test overlapping ranked deliveries for leaderboard freshness.

## Inventory and multiplayer integration acceptance

Use a separate, private **experience** with its own DataStores. Install the same build in both its public lobby place and match place. Set the two place IDs, a dedicated queue namespace and a test season start. Enable only the service being exercised in this test experience. Leave checkout disabled.

1. Seed two eligible test accounts with different allowed cosmetic entitlements using server-owned test data. Check each account's Roblox trading policy. In the Locker, request, decline, accept, offer two items, inspect an offer, edit it after one confirmation, and try the stale confirmation. Neither inventory should change until both confirm the current revision.
2. Complete a swap, then a one-way gift. Reopen both Lockers, rejoin, and compare ownership, equipped defaults and transaction history. Try gifting an item already owned by the recipient. Verify cancellation leaves both inventories intact.
3. In an instrumented private build stop the initiating server after job creation, after either profile locks, after the first ownership write, and after both writes before cleanup. Start a worker in another server. Compare the transaction ID, both profiles, escrow, history and terminal status. Repeat with failed writes and concurrent operations. Check real DataStore sizes and request budgets under load.
4. Complete a match, check the disclosed reward pool, open one earned crate, disconnect during delivery, and rejoin. The same crate must produce one durable reward. Cancel a match before completion and check that nobody receives a crate.
5. Put two Roblox friends in different public lobby servers. Invite by exact username. Test decline, accept, expiry, full destination and a leader leaving before arrival. Acceptance should teleport the invited friend into the leader’s lobby and join the party there. No party membership should be created from unverified teleport data.
6. Queue intact parties in ranked 4v4. Try parties larger than four and gaps above 600 hidden rating. Disconnect one roster member, use Reconnect in the lobby and verify team, power and loadout. Elimination players wait for the next round. Respawn modes use their normal spawn delay. Check a late return after the 120-second budget and an expired reservation. Whole-server loss requires separate recovery testing.
7. Stay still through 40 seconds of a live ranked round, then resume movement or fire. Check the inactivity notice and clearing of the flag. Spectating, preparation and downed time must not trigger it. Check the warned-time queue restriction in RANKED.md. RP follows the team result.

## Required checks for the functional milestone

Use the current [ranked rules](RANKED.md) for expected results.

1. Publish the installer to isolated lobby and match places under one test experience. Set real place IDs, a unique queue namespace and test season start. Enable one gated service at a time. Use account pairs eligible and ineligible under Roblox trading policy. Keep production configuration unchanged.
2. Block an inviter, reconnect and try another invitation. Unblock, trade and gift, then stop the originating server at every escrow phase. Verify eventual ownership, history, equipped defaults and notifications on another lobby. Simulate a missed notification and reopen the Locker. Test duplicate receipts after a later transfer.
3. Across UTC midnight and Monday rollover, complete three daily matches and earn twenty weekly confirmed eliminations. Interrupt award delivery and opening, rejoin and retry. Verify each period grants once, the displayed odds match its pool and duplicate reveals agree with durable ownership.
4. Configure a real test developer product only after creator approval. ReleaseConfig.Offers maps the item ID or exact bundle name to its product; ReleaseConfig.Products maps that ID to the exact ordered cosmetic IDs. Verify the displayed platform price per test account and the full contents in the native prompt. Test cancelling, a fully owned bundle, a partial bundle, UTC window boundaries and duplicate/interrupted receipts. Keep historical receipt mappings for sold products. No Sovereign checkout or quantity-limited stock is configured.
5. Run ranked placements in two lobbies, surrender with 3 then 4 votes, expire a ballot, exceed a reconnect budget, and terminate a reserved job. Verify no RP for remakes and no penalty for a server failure. Test a stationary defender, a warned inactive player, a downed player and a spectator. Replay the same result and compare RP, restrictions, history, seasonal eligibility and Top 100 after delayed writes in reverse order.
6. Observe a failed return teleport, a partial party departure, duplicate queue requests and expired arrivals. Check the lobby can queue each account again after lease cleanup. A terminated job cannot resume an arena. Inspect actual MessagingService, MemoryStore and DataStore limits at twelve players and across multiple jobs. Keep the flags off until these checks are recorded.

Install the reviewed audio references and finish templates in both lobby and match places. Join as a non-owner, teleport in a party, reconnect and return. Verify cue playback, channel mute, matching owned gun/knife surfaces and no errors from restricted assets at each destination. Record the place version, device and observed failures.
