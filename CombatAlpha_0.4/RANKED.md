# Ranked 4v4

Ranked uses reserved Team Elimination matches, a verified roster and the shared combat engine. ReleaseConfig.CrossServer, both place IDs, the development season start and Ranked.Enabled must be configured in a private test experience. Production flags default off.

## Rules

Five placements use K=120; subsequent team results use K=48. The server considers opponent strength. The queue accepts parties of up to four within a 600 MMR gap and balances the selected tickets without splitting parties. First to seven with a two-round advantage wins; at 24 rounds the higher score wins or equal scores draw. A draw carries no rating result.

After two minutes, each teammate can select **Vote to surrender** in a live round. Four distinct votes on the same team within 30 seconds concede the match. An expired ballot can restart after 60 seconds. Ballots never include opponents’ votes.

The match server samples inactivity once per second while a living player is eligible. Movement, firing, a changed guard or an observed strike clears the idle warning. Preparation, spectating and downed time are excluded. After 40 idle seconds the player is warned. Accumulating 30 more sampled seconds under warning marks the rated result for a temporary queue restriction. An expired reconnect budget after play begins can also mark absence. A decided result applies at most one restriction per player and match. Restrictions start at five minutes and increase by five minutes per incident to a 30-minute cap. The clock starts at server-confirmed match end. Validate false positives with real defenders and impaired connections before enabling.

A full roster is required to start. During elimination play an admitted returner spectates until preparation. A one-sided expired roster after the first live round can forfeit to the intact team. Pre-combat failures, ambiguous losses on both sides and a terminated job do not produce a fabricated victory. The service does not restore an entire terminated match.

## Storage

Competitive.record journals the server outcome and participant snapshots. Workers retry each profile by match ID. After publishing RP the worker checks the profile revision (matches played) and retries a stale leaderboard write. Top 100 reads are cached. Profiles retain 20 history entries. Displayed seasonal peak begins at the first visible placement. The next 56-day season soft-seeds MMR. A durable eligibility record supports claiming the Gold Prism finish after a qualifying season with at least 20 results, including after a missed season. Cosmetic fulfillment uses the receipt ledger.

If all initial journal writes fail, an outcome can still be lost. Validate request budgets, key sizes, leaderboard convergence, season boundaries and reward recovery in private published servers before release.
