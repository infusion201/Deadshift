local game = {
	GetService = function()
		return {}
	end,
	BindToClose = function() end,
}
local Enum = { DataStoreRequestType = { GetAsync = 1, UpdateAsync = 2 } }
local task = { wait = function() end }
-- STORE
local counts = {}
for _, item in Cosmetics.Order do
	counts[item.Category] = (counts[item.Category] or 0) + 1
end
assert(counts.GunSkin == 26 and counts.KnifeStyle == 11 and counts.Elimination == 17 and counts.Dash == 9)
assert(not Cosmetics.selection({}, "Elimination", "ko16"))
assert(not Cosmetics.selection({ ko16 = true }, "GunSkin", "ko16"))
assert(Cosmetics.selection({ ko16 = true }, "Elimination", "ko16") == "ko16")
assert(not Cosmetics.selection({}, {}, "ko1"))
local data = { version = 1, owned = { ko16 = true, retired = true }, equipped = { Elimination = "ko16" } }
local outage = false
local calls = 0
local service = Store.new({
	GetAsync = function()
		if outage then
			error("outage")
		end
		return data
	end,
	UpdateAsync = function(_, key, apply)
		calls += 1
		local result = apply(data)
		if result then
			data = result
		end
		return result
	end,
}, function()
	return true
end)
local profile = service.load(17)
assert(profile.equipped.Elimination == "ko16")
assert(not service.equip(17, profile, "Dash", "shift8") and calls == 0)
assert(service.equip(17, profile, "Elimination", "ko1").equipped.Elimination == "ko1")
assert(data.owned.ko16 and data.owned.retired)
data.owned.ko16 = nil
assert(not service.equip(17, profile, "Elimination", "ko16"))
outage = true
assert(not service.load(17))
assert(not service.equip(17, nil, "Elimination", "ko1"))
assert(data.equipped.Elimination == "ko1")
assert(not Store.clean({ version = 2, owned = {}, equipped = {} }))
local killer, victim = {}, { streak = 7 }
assert(EliminationEffects.confirm(killer, victim))
assert(not EliminationEffects.confirm(killer, victim))
assert(victim.streak == 0 and killer.streak == 1)
local confirmed, message = EliminationEffects.confirm(killer, {})
assert(confirmed and message == "DOUBLE SHIFT")
for _, id in A.Order do
	local base = A.calculate(id, {})
	assert(base.Damage == A.calculate(id, {}).Damage)
end
print("Passed catalog, ownership, storage merge and elimination deduplication checks")

local party = Parties.new()
local function eligible()
	return true
end
assert(Parties.invite(party, 1, 2, 0))
assert(not Parties.accept(party, 2, 30, eligible))
assert(Parties.invite(party, 1, 2, 31))
assert(Parties.accept(party, 2, 32, eligible))
assert(not Parties.invite(party, 2, 3, 33))
assert(Parties.transfer(party, 1, 2))
assert(Parties.members(party, 1)[1] == 2)
local match = assert(Parties.pick(party, { 1, 2, 3, 4 }, 2))
local one, two = table.find(match, 1), table.find(match, 2)
assert((one <= 2) == (two <= 2))
assert(not Parties.pick(party, { 1, 3, 4, 5 }, 2))
Parties.leave(party, 2)
assert(#Parties.members(party, 1) == 1)
assert(Dash.distance(0.3) == 16)
assert(Dash.sweptDistance(8, 3) == 2.75)
assert(Dash.sweptDistance(8, 0.05) == 0)
assert(Dash.sweptDistance(8, nil) == 8)
print("Passed party expiry, leadership, intact teams and dash sweep distances")

local account = { owned = {} }
assert(Receipts.grant(account, "receipt-1", { "sovereignWasp", "sovereignPair" }))
assert(Receipts.grant(account, "receipt-1", { "sovereignFalcon" }))
assert(account.owned.sovereignWasp and not account.owned.sovereignFalcon)
assert(not Receipts.grant(account, "receipt-2", { "sovereignFalcon", "unknown" }))
assert(not account.owned.sovereignFalcon and not account.receipts["receipt-2"])
assert(Settings.clean({ fov = 85, reduced = true }).reduced)
assert(not Settings.clean({ fov = 250, reduced = true }))
print("Passed receipt replay protection, atomic entitlement validation and settings validation")
local oldSettings = assert(Settings.clean({ fov = 75, reduced = false }))
assert(oldSettings.sensitivity == 1 and oldSettings.adsSensitivity == 0.75 and oldSettings.volumes.Weapons == 0.65)
assert(not Settings.clean({ fov = 75, reduced = false, sensitivity = 0 / 0 }))
assert(not Settings.clean({ fov = 75, reduced = false, touchScale = 10 }))
assert(not Settings.clean({ fov = 75, reduced = false, volumes = { Weapons = 2 } }))
assert(
	Settings.clean({ fov = 95, reduced = true, flashes = true, quality = "Low", volumes = { Weapons = 0 } }).volumes.Weapons
		== 0
)
print("Passed backward-compatible accessibility defaults and invalid settings rejection")
-- JOURNAL
local records = {}
local function deep(v)
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = deep(x)
	end
	return t
end
local storage = {}
function storage:GetAsync(k)
	return deep(records[k])
end
function storage:UpdateAsync(k, fn)
	local changed = fn(deep(records[k]))
	if changed then
		records[k] = deep(changed)
	end
	return deep(changed)
end
local live = Store.new(storage, function()
	return true
end)
assert(live.receipt(1, "one", { "gun5" }))
assert(live.receipt(2, "two", { "blade2" }))
assert(live.equip(1, live.load(1), "GunSkin", "gun5"))
local adapter = {}
function adapter:UpdateAsync(k, fn)
	local uid = k:match("^inventory/(.+)$")
	if uid then
		return live.inventoryUpdate(uid, fn)
	end
	return storage:UpdateAsync(k, fn)
end
local journal = Journal.new(adapter, function()
	return 10
end)
local function transfer(id, a, b, phase)
	assert(journal.begin(id, 1, 2, { a, b }))
	assert(journal.recover(id))
	assert(journal.recover(id))
	assert(records["transaction/" .. id].phase == phase)
end
transfer("swap", { "gun5" }, { "blade2" }, "Done")
assert(live.load(1).owned.blade2 and not live.load(1).owned.gun5)
assert(live.load(1).equipped.GunSkin == Cosmetics.Defaults.GunSkin)
assert(live.load(2).owned.gun5 and live.load(2).transfer.history.swap.peer == 1)
transfer("forged", { "gun5" }, {}, "Aborted")
transfer("gift", { "blade2" }, {}, "Done")
assert(live.load(2).owned.blade2 and not live.load(1).owned.blade2)
assert(live.receipt(1, "later", { "blade2" }))
transfer("alreadyowned", { "blade2" }, {}, "Aborted")
assert(live.load(1).owned.blade2 and live.load(2).owned.blade2)
assert(live.receipt(1, "one", { "gun5" }) and not live.load(1).owned.gun5)
print("Passed profile-backed exchange, unequip, history, gift, replay and conflicting ownership checks")
local receiptProfile = { owned = {} }
assert(Receipts.grant(receiptProfile, "crate:a", { "gun2" }))
assert(Receipts.grant(receiptProfile, "crate:b", { "gun2" }))
assert(receiptProfile.duplicateCrates["crate:b"] and not receiptProfile.duplicateCrates["crate:a"])
assert(Receipts.grant(receiptProfile, "crate:a", { "gun2" }))
assert(not receiptProfile.duplicateCrates["crate:a"])
print("Passed durable duplicate reward classification on receipt replay")
