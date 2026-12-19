-- Joint targets in local degrees. Wind-up, contact and follow-through use the
-- same sample function in live play and when baking editable R15 sequences.
local Body = {}
local kicks = { Kick = true, Roundhouse = true, Spin = true, Backflip = true, InfernoZ = true }
-- Leading arm, pitch, spread, torso twist, crouch. Each cast uses a separate silhouette.
local casts = {
	VectorZ = { 1, 138, 12, 29, 18 },
	VectorX = { -1, 46, 28, -37, 12 },
	VectorV = { 1, 86, 0, 43, 12 },
	VoltageZ = { 0, -47, 24, 9, 25 },
	VoltageX = { -1, 108, 4, -34, 20 },
	VoltageV = { 1, 102, -12, 45, 8 },
	RuptureZ = { 1, 152, 8, 32, 34 },
	RuptureX = { -1, 38, 36, -21, 29 },
	RuptureV = { 0, 37, 4, 0, 57 },
	SingularityZ = { 0, 79, 48, -13, 21 },
	SingularityX = { 0, 156, 31, 12, 4 },
	SingularityV = { 0, 17, 32, 0, 46 },
	SeverZ = { -1, 81, -37, -47, 26 },
	SeverX = { 0, 99, -26, 0, 15 },
	SeverV = { 0, 74, 64, 26, 22 },
	InfernoZ = { -1, 128, 38, 26, 12 },
	InfernoX = { 0, -56, 37, 0, 21 },
	InfernoV = { 0, 94, -9, 9, 32 },
	GlitchZ = { 1, -24, 52, -38, 29 },
	GlitchX = { -1, 94, 58, 42, 23 },
	GlitchV = { 0, 122, 46, 0, 15 },
	ResonanceZ = { -1, 87, 8, -28, 15 },
	ResonanceX = { 1, 57, 40, 36, 19 },
	ResonanceV = { 0, 86, 13, 0, 31 },
}
Body.Casts = casts
function Body.pose(id, u, wind, hit, side, guard, weapon, wall)
	local out = {}
	local cast = casts[id]
	local kick = kicks[id]
	local active = cast or side ~= "" or kick
	local direction = side == "Left" and -1 or 1
	local turn = (cast and cast[4] or (kick and 35 or 23) * direction) * (hit - 0.65 * wind)
	local crouch = (cast and cast[5] or 16) * (wind + 0.42 * hit)
	local bend = (id == "Retreat" and 18 or kick and 14 or -9) * hit - 6 * wind
	local roll = 0
	if id == "Landing" then
		bend = 14 * hit
		crouch = 28 * hit
	elseif id == "Captive" then
		bend = 15
		crouch = 35
	elseif id == "Downed" then
		bend = 75
		crouch = 55
	elseif id == "Revive" then
		bend = 45
		crouch = 65
	elseif id == "Capture" then
		bend = -10
	elseif id == "Trick" then
		bend = 65
		crouch = 85
	elseif id == "Roundhouse" or id == "Spin" then
		turn += 51 * hit
		roll = -24 * hit
	elseif id == "Backflip" then
		bend = 61 * hit
	elseif id == "Dash" then
		bend = -32 * hit
		crouch = 27 * hit
	elseif id == "Slide" then
		bend = 31 * hit
		crouch = 69 * hit
	elseif id == "Wall" or id == "WallJump" then
		roll = wall * 27 * hit
		bend = -13 * hit
	elseif id == "SlideJump" then
		crouch = 38 * hit
	elseif id == "Feint" then
		turn = -19 * hit
	end
	if id ~= "" or guard ~= "" then
		out.Waist = { bend, turn, roll }
		out.Neck = { -0.55 * bend, -0.65 * turn, -0.5 * roll }
	end
	for sign = -1, 1, 2 do
		local arm = sign == 1 and "Right" or "Left"
		local gun = weapon == "Gun"
		local pitch = gun and (sign == 1 and 72 or 81) or weapon == "Hands" and 48 or 29
		local spread = gun and (sign == 1 and 1 or -32) or 11
		local elbow = gun and (sign == 1 and 15 or 6) or weapon == "Hands" and 48 or 12
		local yaw = 0
		if id == "Captive" then
			pitch = 30
			elbow = 80
		elseif id == "Downed" then
			pitch = 100 + math.sin(u * math.pi * 2 + sign) * 20
			elbow = 65
		elseif id == "Revive" then
			pitch = 65
			elbow = 40
		elseif id == "Capture" then
			pitch = sign == -1 and 110 or 72
			elbow = sign == -1 and 80 or 15
		elseif id == "Trick" then
			pitch = 20
			spread = 35
			elbow = 10
		elseif guard ~= "" then
			pitch = guard == "High" and 99 or guard == "Low" and 28 or guard == arm and 78 or 51
			spread = guard == arm and 25 or -13
			elbow = guard == "Low" and 19 or 52
		elseif id == "Dash" then
			pitch -= hit * 69
			spread += 17 * hit
		elseif id == "Slide" or id == "Wall" then
			spread += hit * (id == "Wall" and wall == sign and 59 or 22)
		elseif id == "Reload" or id == "Equip" then
			pitch -= hit * (sign == 1 and 22 or 37)
			yaw = sign * hit * 23
			elbow += hit * 28
		elseif id == "Inspect" then
			pitch += hit * (gun and 23 or 57)
			yaw = sign * math.sin(u * 2 * math.pi) * 32
			out[arm .. "Wrist"] = { hit * 13, yaw, sign * hit * 38 }
		elseif id == "Feint" then
			pitch -= 34 * hit
		elseif active then
			local both = id == "Cross" or id == "Sweep"
			local lead = cast and cast[1] or direction
			if (lead == 0 or lead == sign or both) and not kick then
				local target = cast and cast[2]
					or (id == "Uppercut" and 142 or id == "Sweep" and 33 or id == "Heavy" and 109 or 89)
				local hook = id == "LeftHook" or id == "RightHook"
				pitch += (target - pitch) * hit + wind * (side == "High" and 54 or -32)
				elbow += wind * 23 - hit * (elbow - (hook and 49 or 3))
				spread += (cast and cast[3] or both and -37 or hook and 34 or 3) * hit + wind * 31
				yaw = sign * hit * (hook and 54 or both and 19 or 9)
			else
				pitch += (kick and -39 or 17) * hit
				spread += hit * (kick and 49 or 12)
			end
		end
		out[arm .. "Shoulder"] = { pitch, yaw, spread * sign }
		out[arm .. "Elbow"] = { elbow, 0, 0 }
		if
			id == "Landing"
			or id == "Captive"
			or id == "Downed"
			or id == "Revive"
			or id == "Trick"
			or active
			or id == "Dash"
			or id == "Slide"
			or id == "Wall"
			or id == "WallJump"
			or id == "SlideJump"
		then
			local raised = kick and sign == 1 or id == "Slide" and sign == -1
			local step = sign
				* (id == "Downed" and math.sin(2 * math.pi * u) * 18 or id == "Dash" and 30 or id == "Wall" and math.sin(
					2 * math.pi * u
				) * 39 or 9)
				* hit
			local thigh = raised and (kick and 102 or 74) * hit + 42 * wind or crouch * 0.62 + step
			out[arm .. "Hip"] = { thigh, raised and turn * 0.63 or 0, raised and roll or sign * 5 * hit }
			out[arm .. "Knee"] = { raised and -63 * wind - 7 * hit or -crouch - math.max(0, step), 0, 0 }
			out[arm .. "Ankle"] = { raised and -21 * hit or crouch * 0.35, 0, 0 }
		end
	end
	return out
end

function Body.radians(angles)
	return math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3])
end
return Body
