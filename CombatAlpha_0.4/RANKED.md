# Ranked development foundation

Ranked.Enabled is false. Casual matches never invoke RankedStore. Enabling the flag alone does not create ranked matches or matchmaking.

Ranked.lua holds divisions, five placements, Elo expectations, RP, history, team balancing and overtime rules. New estimates start at 1000. Placement K is 120 and established K is 48. Results affect rating through team outcome and opponent strength. Public divisions begin after five results. Overtime requires a two-round advantage and ends at 24 rounds with a draw if tied.

RankedStore accepts a server-produced result and uses UpdateAsync. Processed identifiers remain in the profile to prevent replay. Production integration must provide durable match records, verified participants and queue membership, bounded storage growth and authoritative team-average opponent ratings. Cross-player atomic completion and recovery are outstanding.

The queue foundation balances eight solo ratings and defines a widening 100–400 point search window. MemoryStore leases, TeleportService reserved-server assignment, failures, parties and reconnection are outstanding. No current Roblox live-service integration is claimed.

Season dates remain unset under the development identifier. Leaderboards, reward eligibility, season migration, abandonment penalties, surrender and remake processing remain outstanding. Live ranked must stay disabled until combat, persistent results, matchmaking and published-server failure tests are complete.

Automated tests cover rank thresholds, placements, expected odds, wins, losses, duplicates, invalid results, overtime and team balance. Preset persistence uses a mock store to verify migration and failed-load protection. Studio and published storage, multiplayer and teleport tests remain pending.
