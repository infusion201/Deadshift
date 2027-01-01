return function(api)
	local R = {}
	local function point(p, dir, range)
		local _, r, c = api.body(p)
		local hit = workspace:Raycast(r.Position, dir * range, api.params(c))
		return hit and hit.Position or r.Position + dir * range
	end
	local function move(p, destination)
		local _, r, c = api.body(p)
		if not r then
			return
		end
		local delta = destination - r.Position
		if delta.Magnitude < 0.1 then
			return
		end
		local hit = workspace:Blockcast(r.CFrame, Vector3.new(3, 5, 3), delta, api.params(c))
		local distance = hit and math.max(0, hit.Distance - 0.5) or delta.Magnitude
		if distance > 0.1 then
			c:PivotTo(c:GetPivot() + delta.Unit * distance)
			api.state(p).anchor = r.CFrame
		end
	end
	local function area(p, position, radius, damage, side, kind)
		for _, v in api.enemies(p) do
			local _, vr = api.body(v)
			if not vr then
				continue
			end
			local delta = position - vr.Position
			if delta.Magnitude > radius then
				continue
			end
			local hit = delta.Magnitude > 0.01 and workspace:Raycast(position, -delta, api.params(api.bodyCharacter(p)))
			if hit and not hit.Instance:IsDescendantOf(api.bodyCharacter(v)) then
				continue
			end
			local inward = delta.Magnitude > 0.01 and delta.Unit or Vector3.zero
			local impulse = kind == "Well" and inward * 12
				or kind == "Float" and Vector3.yAxis * 12
				or kind == "Collapse" and -Vector3.yAxis * 24
				or -inward * 18
			api.damage(p, v, damage, side, impulse)
		end
	end
	function R.cast(p, key, dir, ability)
		local s = api.state(p)
		local _, r, c = api.body(p)
		if not r then
			return
		end
		local power = s.power
		local function practiced()
			if p:GetAttribute("InTraining") then
				p:SetAttribute("PracticeCast", power .. key)
				p:SetAttribute("PracticeCount", (p:GetAttribute("PracticeCount") or 0) + 1)
			end
		end
		local kind = ability.Kind
		local function valid()
			return api.ready(p) and p.Character == c and s.power == power
		end
		local function fx(position, shape, duration)
			api.remote:FireAllClients("AbilityFX", position, {
				Power = power,
				Shape = shape,
				Duration = duration or 0.3,
				Direction = dir,
				Radius = (kind == "Well" or kind == "Float") and 8 or kind == "Echo" and 4 or 7,
			})
		end
		if kind == "Step" then
			move(p, point(p, dir, ability.Range))
			fx(r.Position, "Streak")
			return
		end
		if kind == "Rewind" then
			local sample = s.history and s.history[1]
			if
				sample
				and os.clock() - sample.time >= 1.7
				and os.clock() - sample.time <= 3
				and (sample.pos - r.Position).Magnitude <= 32
			then
				move(p, sample.pos)
				practiced()
				fx(r.Position, "Ring")
			end
			return
		end
		if kind == "Deflect" then
			s.deflectUntil = os.clock() + 0.32
			fx(r.Position, "Ring", 0.32)
			return
		end
		if kind == "Charge" then
			if s.charge and s.charge.expires > os.clock() then
				local pos = s.charge.pos
				s.charge = nil
				fx(pos, "Burst")
				area(p, pos, 7, 15, "Low", "Area")
				practiced()
			else
				s.charge = { pos = point(p, dir, ability.Range), expires = os.clock() + 6 }
				fx(s.charge.pos, "Warning", 6)
			end
			return
		end
		if kind == "Area" or kind == "Collapse" or kind == "Well" or kind == "Float" or kind == "Echo" then
			local pos
			if kind == "Echo" then
				if not s.echo or os.clock() - s.echo.time > 3 then
					return
				end
				pos = s.echo.pos
				s.echo = nil
			else
				pos = point(p, dir, ability.Range)
			end
			fx(pos, "Warning", 0.5)
			task.delay(0.5, function()
				if not valid() then
					return
				end
				if kind == "Well" or kind == "Float" then
					for _ = 1, 3 do
						if not valid() then
							break
						end
						area(p, pos, 8, 0, ability.Guard, kind)
						fx(pos, "Ring", 0.5)
						task.wait(0.8)
					end
				else
					area(p, pos, kind == "Echo" and 4 or 7, ability.Damage, ability.Guard, kind)
					fx(pos, "Burst")
					practiced()
				end
			end)
			return
		end
		local function strike()
			if not valid() then
				return
			end
			local v = api.target(p, dir, ability.Range)
			if not v then
				return
			end
			local _, vr = api.body(v)
			if not vr then
				return
			end
			local delta = vr.Position - r.Position
			local flat = Vector3.new(dir.X, 0, dir.Z)
			if flat.Magnitude < 0.01 then
				flat = r.CFrame.LookVector
			end
			local impulse = kind == "Launch" and flat.Unit * 23 + Vector3.yAxis * 39.84
				or kind == "Pull" and delta.Magnitude > 0.1 and -delta.Unit * 54 + Vector3.yAxis * 12
				or kind == "Push" and flat.Unit * 48 + Vector3.yAxis * 10
				or kind == "Side" and r.CFrame.RightVector * 18
				or nil
			local amount = ability.Damage
			if kind == "Heat" then
				amount += math.min(4, s.energy or 0)
				s.energy = 0
			end
			local hit = api.damage(p, v, amount, ability.Guard, impulse)
			if hit then
				practiced()
			end
			if hit and kind == "Interrupt" then
				local vs = api.state(v)
				vs.strike = nil
				vs.recoveryUntil = math.max(vs.recoveryUntil or 0, os.clock() + 0.18)
				v:SetAttribute("AttackDirection", "")
			end
			fx(vr.Position, kind == "Bolt" and "Streak" or "Burst")
		end
		if kind == "Bolt" then
			fx(r.Position, "Streak", 0.3)
			task.delay(ability.Range / 240, strike)
		else
			strike()
		end
	end
	return R
end
