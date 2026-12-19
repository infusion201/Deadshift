-- Runtime state belongs to the current round; no cooldown or dash state is restored.
return function(players, run, eligible, participant, credit, disable, captureAllowed)
	local down, reviving, used, held, capturedOnce = {}, {}, {}, {}, {}
	local service = {}
	local tryRevive
	local function body(p)
		local c = p.Character
		return c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
	end
	local function nearby(p, v)
		local h, r = body(p)
		local _, t = body(v)
		if
			not participant(p)
			or not h
			or h.Health <= 0
			or not r
			or not t
			or (r.Position - t.Position).Magnitude > 7
		then
			return false
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { p.Character, v.Character }
		return not workspace:Raycast(r.Position, t.Position - r.Position, params)
	end
	function service.cancel(p)
		local attempt = reviving[p]
		if attempt then
			attempt.target:SetAttribute("ReviveProgress", nil)
		end
		reviving[p] = nil
		p:SetAttribute("RevivingUntil", nil)
	end
	function service.release(p)
		local v = held[p]
		if not v then
			return
		end
		held[p] = nil
		p:SetAttribute("CarryingUntil", nil)
		v:SetAttribute("CapturedBy", nil)
		local _, r = body(v)
		if r and r:CanSetNetworkOwnership() then
			r:SetNetworkOwnershipAuto()
		end
	end
	local function detach(v)
		for p, target in held do
			if target == v then
				service.release(p)
			end
		end
	end
	local function clear(v)
		local e = down[v]
		if e then
			e.hum.JumpPower = e.jumpPower
			e.hum.JumpHeight = e.jumpHeight
			e.prompt:Destroy()
		end
		down[v] = nil
		v:SetAttribute("DownedUntil", nil)
		detach(v)
		for p, a in reviving do
			if a.target == v then
				service.cancel(p)
			end
		end
	end
	local function finish(v, attacker)
		local e = down[v]
		if not e then
			return
		end
		clear(v)
		credit(attacker or e.attacker, v, e.root.Position)
		e.hum.Health = 0
	end
	function service.hit(attacker, v, amount)
		if amount <= 0 then
			return false
		end
		service.cancel(v)
		service.release(v) -- shooting a captor rescues the captive
		if down[v] then
			finish(v, attacker)
			return true
		end
		if not eligible() or not participant(v) then
			return false
		end
		local h, r = body(v)
		if not h or not r or amount < h.Health then
			return false
		end
		disable(v)
		h.Health = 1
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Revive ally • hold 3s"
		prompt.ObjectText = v.DisplayName
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 3
		prompt.MaxActivationDistance = 7
		prompt.RequiresLineOfSight = true
		prompt.Parent = r
		local e = {
			hum = h,
			jumpPower = h.JumpPower,
			jumpHeight = h.JumpHeight,
			root = r,
			attacker = attacker,
			expires = workspace:GetServerTimeNow() + 15,
			prompt = prompt,
		}
		down[v] = e
		h.JumpPower = 0
		h.JumpHeight = 0
		v:SetAttribute("DownedUntil", e.expires)
		prompt.PromptButtonHoldBegan:Connect(function(p)
			if
				p ~= v
				and p.Team == v.Team
				and not down[p]
				and not held[p]
				and not v:GetAttribute("CapturedBy")
				and not used[v]
				and nearby(p, v)
			then
				service.cancel(p)
				disable(p)
				reviving[p] = { target = v, start = workspace:GetServerTimeNow() }
				p:SetAttribute("RevivingUntil", workspace:GetServerTimeNow() + 3)
			end
		end)
		prompt.PromptButtonHoldEnded:Connect(function(p)
			tryRevive(p)
			service.cancel(p)
		end)
		return true
	end
	function service.action(p, action)
		if action == "ReleaseCapture" then
			service.release(p)
			return
		end
		if action == "EscapeCapture" then
			local e = down[p]
			local now = workspace:GetServerTimeNow()
			if e and p:GetAttribute("CapturedBy") and now >= (e.escapeAt or 0) then
				e.escapeAt = now + 0.35
				e.escapes = (e.escapes or 0) + 1
				if e.escapes >= 3 then
					detach(p)
				end
			end
			return
		end
		if action ~= "Capture" or not captureAllowed() or not eligible() or down[p] or held[p] then
			return
		end
		for v, e in down do
			if p.Team ~= v.Team and not capturedOnce[v] and not v:GetAttribute("CapturedBy") and nearby(p, v) then
				disable(p)
				capturedOnce[v] = true
				held[p] = v
				e.captureEnd = workspace:GetServerTimeNow() + 4
				e.escapes = 0
				p:SetAttribute("CarryingUntil", e.captureEnd)
				v:SetAttribute("CapturedBy", p.UserId)
				if e.root:CanSetNetworkOwnership() then
					e.root:SetNetworkOwner(nil)
				end
				return
			end
		end
	end
	function service.finalize()
		local victims = {}
		for v in down do
			table.insert(victims, v)
		end
		for _, v in victims do
			finish(v)
		end
	end
	function service.reset(p, preserveRound)
		clear(p)
		service.release(p)
		service.cancel(p)
		if not preserveRound then
			used[p] = nil
			capturedOnce[p] = nil
			p:SetAttribute("RevivedThisRound", nil)
		end
	end
	tryRevive = function(p)
		local a = reviving[p]
		if not a then
			return
		end
		local now = workspace:GetServerTimeNow()
		local e = down[a.target]
		if
			not e
			or down[p]
			or held[p]
			or a.target:GetAttribute("CapturedBy")
			or p.Team ~= a.target.Team
			or not nearby(p, a.target)
		then
			service.cancel(p)
		else
			a.target:SetAttribute("ReviveProgress", math.clamp((now - a.start) / 3, 0, 1))
			if now - a.start >= 3 then
				used[a.target] = true
				a.target:SetAttribute("RevivedThisRound", true)
				clear(a.target)
				e.hum.Health = 40
				service.cancel(p)
			end
		end
	end
	run.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for v, e in down do
			if not eligible() then
				clear(v)
			elseif not v.Parent or e.hum.Health <= 0 or now >= e.expires then
				finish(v)
			else
				e.hum.Jump = false
			end
		end
		for p, v in held do
			local e = down[v]
			local _, r = body(p)
			if not e or not r or not eligible() or now >= e.captureEnd or not nearby(p, v) then
				service.release(p)
			else
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { p.Character, v.Character }
				local offset = r.CFrame.LookVector * 2
				params.RespectCanCollide = true
				if workspace:Blockcast(r.CFrame, Vector3.new(3, 4, 3), offset, params) then
					service.release(p)
				else
					e.root.CFrame = r.CFrame * CFrame.new(0, 0, -2)
					e.root.AssemblyLinearVelocity = Vector3.zero
				end
			end
		end
		for p in reviving do
			tryRevive(p)
		end
	end)
	players.PlayerRemoving:Connect(function(p)
		if down[p] then
			finish(p)
		end
		service.release(p)
		service.cancel(p)
		used[p] = nil
		capturedOnce[p] = nil
	end)
	return service
end
