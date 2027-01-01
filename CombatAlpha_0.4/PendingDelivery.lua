-- Immutable delivery payloads. Consumers must tolerate replay after response loss.
return function(store, prefix, deliver)
	local queue = {}
	function queue.submit(id, payload)
		local key = prefix .. id
		local ok, saved = pcall(function()
			return store:UpdateAsync(key, function(old)
				return old or payload
			end)
		end)
		return ok and saved ~= nil
	end
	function queue.retry(key)
		local ok, payload = pcall(store.GetAsync, store, key)
		if not ok then
			return false
		end
		if not payload then
			return true
		end
		local delivered, complete = pcall(deliver, key:sub(#prefix + 1), payload)
		if not delivered or not complete then
			return false
		end
		return pcall(store.RemoveAsync, store, key)
	end
	function queue.start()
		task.spawn(function()
			while true do
				pcall(function()
					local pages = store:ListKeysAsync(prefix, 20, nil, true)
					while true do
						for _, entry in pages:GetCurrentPage() do
							queue.retry(entry.KeyName)
							task.wait(1)
						end
						if pages.IsFinished then
							break
						end
						pages:AdvanceToNextPageAsync()
					end
				end)
				task.wait(60)
			end
		end)
	end
	return queue
end
