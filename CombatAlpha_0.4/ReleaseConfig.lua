return {
	Trading = false,
	Crates = false,
	CrossServer = false,
	LobbyPlaceId = 0,
	MatchPlaceId = 0,
	QueueNamespace = "DeadshiftBeta1",
	SeasonStart = 0, -- UTC Unix seconds, set before enabling ranked.
	Purchases = false,
	Offers = {}, -- [cosmetic ID or bundle name] = {product = approved product ID, starts/ends = optional UTC timestamps}
	Products = {}, -- [developer product ID] = { "cosmeticId", ... }
}
