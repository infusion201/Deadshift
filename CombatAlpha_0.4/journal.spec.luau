local function clone(v)
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = clone(x)
	end
	return t
end
for failure = 1, 30 do
	local data = {
		["inventory/1"] = { version = 2, items = { a = { tradable = true } }, applied = {} },
		["inventory/2"] = { version = 2, items = { b = { tradable = true } }, applied = {} },
	}
	local calls = 0
	local store = {}
	function store:UpdateAsync(key, fn)
		calls += 1
		local value = fn(clone(data[key]))
		if value then
			data[key] = clone(value)
		end
		if calls == failure then
			error("lost response after durable write")
		end
		return clone(value)
	end
	local service = Journal.new(store, function()
		return 1
	end)
	service.begin("tx", 1, 2, { { "a" }, { "b" } })
	service.begin("tx", 1, 2, { { "a" }, { "b" } })
	service.recover("tx")
	-- Simulate process loss and retry using only persisted records.
	service = Journal.new(store, function()
		return 2
	end)
	for _ = 1, 8 do
		service.recover("tx")
	end
	assert(data["transaction/tx"].phase == "Done", failure)
	assert(data["inventory/1"].items.b and not data["inventory/1"].items.a)
	assert(data["inventory/2"].items.a and not data["inventory/2"].items.b)
	assert(not data["inventory/1"].lock and not data["inventory/2"].lock)
end
print("Passed 30 durable-write response-loss and restart recovery scenarios")
