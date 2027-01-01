-- Run once in Roblox Studio Command Bar (Edit mode, not Play mode).
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local SSS=game:GetService("ServerScriptService")
local SPS=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
assert(not game:GetService("RunService"):IsRunning(), "Run the Deadshift installer in Studio Edit mode.")
local slots = {
    {RS, "CombatAlpha"}, {SS, "CombatAlphaMaps"}, {SSS, "CombatAlphaServer"},
    {SPS, "CombatAlphaClient"}, {workspace, "CombatAlphaPreview"},
}
for _, slot in slots do
    local existing = slot[1]:FindFirstChild(slot[2])
    assert(not existing or existing:GetAttribute("DeadshiftManaged") == true,
        "Deadshift installation stopped at existing object: " .. slot[1]:GetFullName() .. "." .. slot[2])
end
assert(not workspace:FindFirstChild("ActiveCombatArena"),
    "Deadshift installation stopped because ActiveCombatArena is already present.")
local root=Instance.new("Folder");root.Name="CombatAlpha"
local re=Instance.new("RemoteEvent");re.Name="Action";re.Parent=root
local maps=Instance.new("Folder");maps.Name="CombatAlphaMaps"
local palette={floor=Color3.fromRGB(68,72,76),wall=Color3.fromRGB(89,95,99),cover=Color3.fromRGB(46,51,56),trim=Color3.fromRGB(122,123,111),blue=Color3.fromRGB(65,107,140),red=Color3.fromRGB(143,76,69)}
local function part(parent,name,size,cf,color,mat)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=mat or Enum.Material.Concrete;p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function map(name,w,l,medium)
    local m=Instance.new("Model");m.Name=name;m.Parent=maps
    local function add(n,s,x,y,z,c,mat) return part(m,n,s,CFrame.new(x,y,z),c,mat) end
    add("Floor",Vector3.new(w,2,l),0,-1,0,palette.floor)
    for _,side in ipairs({-1,1}) do
        local wall=add("WallRunLane",Vector3.new(2,18,l-8),side*(w/2-1),9,0,palette.wall);wall:SetAttribute("WallRunnable",true)
        add("EndWall",Vector3.new(w,18,2),0,9,side*(l/2-1),palette.wall)
        add("SideTrim",Vector3.new(1,0.15,l-10),side*(w/2-3),.08,0,palette.trim,Enum.Material.Metal)
        add("SpawnStripe",Vector3.new(w-10,.12,4),0,.07,side*(l/2-8),side==1 and palette.blue or palette.red,Enum.Material.Metal)
        for _,side2 in ipairs({-1,1}) do
            add("Cover",Vector3.new(medium and 17 or 9,7,medium and 10 or 7),side2*w*.25,3.5,side*l*.23,palette.cover,Enum.Material.Metal)
        end
    end
    add("CenterDeck",Vector3.new(medium and 30 or 15,3,medium and 22 or 12),0,1.5,0,palette.wall,Enum.Material.Metal)
    for _,side in ipairs({-1,1}) do
        for i=1,3 do add("Stair",Vector3.new(12, i,3),0,i/2,side*((medium and 11 or 6)+(4-i)*3-1.5),palette.wall,Enum.Material.Metal) end
    end
    if medium then
        for _,x in ipairs({-32,32}) do
            local wall=add("InteriorRunWall",Vector3.new(2,11,25),x,5.5,0,palette.wall);wall:SetAttribute("WallRunnable",true)
            add("Cover",Vector3.new(11,5,9),x,2.5,25,palette.cover,Enum.Material.Metal)
            add("Cover",Vector3.new(11,5,9),x,2.5,-25,palette.cover,Enum.Material.Metal)
        end
    end
    -- Recessed hazard bands mark the upper limit of each runnable perimeter.
    for _,side in ipairs({-1,1}) do
        for _,station in ipairs({-.31,0,.31}) do
            local band=add("Lane marker",Vector3.new(.09,.24,medium and 12 or 6),side*(w/2-2.05),13,station*l,Color3.fromRGB(196,146,77),Enum.Material.Metal)
            band.CanCollide=false;band.CanQuery=false;band.CanTouch=false
        end
    end
    local sp=Instance.new("Folder");sp.Name="Spawns";sp.Parent=m
    for _,entry in ipairs({{"Blue",1},{"Red",-1}}) do
        for i=1,6 do
            local x=(i-3.5)*(medium and 12 or 6);if not medium and i==1 then x=0 end;local z=entry[2]*(l/2-8)
            local marker=part(sp,entry[1]..i,Vector3.new(3,.1,3),CFrame.lookAt(Vector3.new(x,.1,z),Vector3.new(x,.1,0)),entry[1]=="Blue" and palette.blue or palette.red)
            marker.Transparency=1;marker.CanCollide=false;marker.CanQuery=false
        end
    end
    return m
end
local duel=map("Warehouse",80,66,false);local medium=map("Industrial District",180,140,true)
local bunker=map("Bunker",200,160,true)
for _,x in ipairs({-68,68}) do
    part(bunker,"Objective cover",Vector3.new(8,6,26),CFrame.new(x,3,16),palette.cover,Enum.Material.Metal)
end
local city=map("Dead City",320,180,true)
for _,x in ipairs({-105,105}) do
    part(city,"Warehouse",Vector3.new(35,13,30),CFrame.new(x,6.5,0),palette.wall)
end
local preview=Instance.new("Folder");preview.Name="CombatAlphaPreview"
local a=medium:Clone();a.Parent=preview;local b=duel:Clone();b.Parent=preview;b:PivotTo(b:GetPivot()+Vector3.new(155,0,0))
local moduleAccessibilityMenu = Instance.new("ModuleScript")
moduleAccessibilityMenu.Name = "AccessibilityMenu"
moduleAccessibilityMenu.Source = [====[
return function(gui, get, save)
	local CAS = game:GetService("ContextActionService")
	local UIS = game:GetService("UserInputService")
	local open = Instance.new("TextButton", gui)
	open.Size = UDim2.fromOffset(125, 30)
	open.Position = UDim2.new(1, -137, 0, 116)
	open.Text = "ACCESSIBILITY"
	local panel = Instance.new("ScrollingFrame", gui)
	panel.Size = UDim2.new(0.55, 0, 0.65, 0)
	panel.Position = UDim2.fromScale(0.22, 0.18)
	panel.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
	panel.ScrollBarThickness = 6
	panel.Visible = false
	panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panel.CanvasSize = UDim2.new()
	local layout = Instance.new("UIListLayout", panel)
	layout.Padding = UDim.new(0, 6)
	local rows = {}
	local function row(label, read, change)
		local b = Instance.new("TextButton", panel)
		b.Size = UDim2.new(1, -10, 0, 38)
		b.BackgroundColor3 = Color3.fromRGB(39, 43, 52)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.Gotham
		b.TextSize = 15
		local function refresh()
			b.Text = label .. read(get())
		end
		b.Activated:Connect(function()
			change(get())
			save()
			for _, f in rows do
				f()
			end
		end)
		table.insert(rows, refresh)
		refresh()
	end
	local function cycle(key, list)
		return function(v)
			local i = table.find(list, v[key]) or 1
			v[key] = list[i % #list + 1]
		end
	end
	row("Mouse sensitivity: ", function(v)
		return tostring(v.sensitivity)
	end, cycle("sensitivity", { 0.5, 0.75, 1, 1.25, 1.5, 2 }))
	row("ADS multiplier: ", function(v)
		return tostring(v.adsSensitivity)
	end, cycle("adsSensitivity", { 0.25, 0.5, 0.75, 1, 1.25 }))
	row("Reduced flashing: ", function(v)
		return v.flashes and "ON" or "OFF"
	end, function(v)
		v.flashes = not v.flashes
	end)
	row("Effect quality: ", function(v)
		return v.quality
	end, cycle("quality", { "Low", "High" }))
	row("Touch button scale: ", function(v)
		return tostring(v.touchScale)
	end, cycle("touchScale", { 0.8, 1, 1.15, 1.3 }))
	for _, channel in { "Music", "Weapons", "Combat", "UI", "Announcements" } do
		row(channel .. " volume: ", function(v)
			return string.format("%d%%", math.floor(v.volumes[channel] * 100))
		end, function(v)
			local x = v.volumes[channel]
			v.volumes[channel] = x >= 1 and 0 or math.min(1, x + 0.25)
		end)
	end
	local close = Instance.new("TextButton", panel)
	close.Size = UDim2.new(1, -10, 0, 38)
	close.Text = "Close"
	open.Activated:Connect(function()
		panel.Visible = not panel.Visible
		for _, f in rows do
			f()
		end
	end)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	local original = setmetatable({}, { __mode = "k" })
	local elapsed = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 or not UIS.TouchEnabled then
			return
		end
		elapsed = 0
		local buttons = {}
		for _, child in gui:GetChildren() do
			if child:IsA("GuiButton") and child:GetAttribute("MobileControl") then
				table.insert(buttons, child)
			end
		end
		for name in CAS:GetAllBoundActionInfo() do
			local b = CAS:GetButton(name)
			if b then
				table.insert(buttons, b)
			end
		end
		for _, b in buttons do
			if b then
				original[b] = original[b] or b.Size
				local size = original[b]
				local scale = get().touchScale
				b.Size =
					UDim2.new(size.X.Scale * scale, size.X.Offset * scale, size.Y.Scale * scale, size.Y.Offset * scale)
			end
		end
	end)
	return panel
end
]====]
moduleAccessibilityMenu.Parent = root
local moduleAnimationManifest = Instance.new("ModuleScript")
moduleAnimationManifest.Name = "AnimationManifest"
moduleAnimationManifest.Source = [====[
-- Approved numeric upload IDs belong in Assets, separated by rig and clip name.
local moves = require(script.Parent.Moves)
local powers = require(script.Parent.Powers)
local manifest = { Assets = { R15 = {}, R6 = {}, Viewmodel = {} }, Clips = {} }
local function clip(name, duration, contact, loop, priority)
	manifest.Clips[name] = {
		Duration = duration,
		Contact = contact,
		Loop = loop or false,
		Priority = priority or "Action",
		Rigs = { "R6", "R15", "Viewmodel" },
	}
end
for name, move in moves.List do
	clip(name, move.Startup + move.Window + move.Recovery, move.Startup)
end
for style, def in powers.Definitions do
	for _, slot in { "Z", "X", "V" } do
		clip(style .. slot, def[slot].Startup + 0.22, def[slot].Startup)
	end
end
for _, side in { "High", "Low", "Left", "Right" } do
	clip("Guard" .. side, 0.5, 0.15, true)
end
for name, duration in
	{
		Dash = 0.6,
		Slide = 0.6,
		SlideJump = 0.34,
		WallJump = 0.32,
		Landing = 0.18,
		Feint = 0.22,
		Trick = 0.85,
		Inspect = 0.85,
		Equip = 0.35,
		Holster = 0.25,
		Reload = 1.9,
		EmptyReload = 2.2,
		Fire = 0.12,
		ADS = 0.25,
		PerfectBlock = 0.15,
		GuardBreak = 0.8,
		Hit = 0.18,
		GetUp = 0.4,
		ButterflyInspect = 0.85,
		KarambitInspect = 0.85,
	}
do
	clip(name, duration, nil)
end
for name, duration in
	{ Downed = 1, Revive = 3, Capture = 1, Captive = 1, Wall = 0.5, Sprint = 0.6, HeavySprint = 0.8, Idle = 1, KnifeIdle = 1 }
do
	clip(
		name,
		duration,
		nil,
		true,
		(name == "Sprint" or name == "HeavySprint" or name == "Wall") and "Movement" or "Action"
	)
end
return manifest
]====]
moduleAnimationManifest.Parent = root
local moduleAnimations = Instance.new("ModuleScript")
moduleAnimations.Name = "Animations"
moduleAnimations.Source = [====[
-- Optional published overrides keyed by rig, then motion ID. No asset IDs shipped.
local manifest = require(script.Parent.AnimationManifest)
local clips = manifest.Assets
local Moves = require(script.Parent.Moves)
local Body = require(script.Parent.BodyMotion)
local Motion = require(script.Parent.Motion)
local function bind(c)
	local joints = {}
	local r15 = c:FindFirstChild("UpperTorso") ~= nil
	for _, joint in c:GetDescendants() do
		if joint:IsA("Motor6D") then
			joints[(joint.Name:gsub(" ", ""))] = joint
		end
	end
	return { character = c, joints = joints, r15 = r15, previous = {} }
end
local function apply(rig, pose)
	-- Restore channels released by the previous pose, including hips after kicks.
	-- Avoid erasing a fresh transform written by the avatar's Animator.
	for joint, last in rig.previous do
		if joint.Transform == last then
			joint.Transform = CFrame.identity
		end
	end
	table.clear(rig.previous)
	for key, angles in pose do
		local joint = rig.joints[key]
		if not joint then
			continue
		end
		local target = CFrame.Angles(Body.radians(angles))
		if not rig.r15 then
			local axis = joint.C0.Rotation
			target = axis:Inverse() * target * axis
		end
		joint.Transform = target
		rig.previous[joint] = joint.Transform
	end
end
local function rotate(point, angle)
	return CFrame.new(point) * CFrame.Angles(angle, 0, 0) * CFrame.new(-point)
end
local function gearPose(rig, id, u, reduced)
	if id ~= "Inspect" and id ~= "Reload" and not rig.articulated then
		return
	end
	local gear = rig.character:FindFirstChild("DeadshiftGear")
	if not gear then
		return
	end
	rig.articulated = id == "Inspect" or id == "Reload"
	local mag = gear:FindFirstChild("RightMagazine")
	if mag then
		local _, lower = Motion.reload(id == "Reload" and u or 0)
		mag.Transform = CFrame.new(-0.176 * lower, -0.49 * lower, 0.18 * lower)
	end
	local shape = gear:GetAttribute("Shape")
	if not shape then
		return
	end
	for sign = -1, 1, 2 do
		local prefix = sign == 1 and "Right" or "Left"
		local main = gear:FindFirstChild(prefix .. "Main")
		local hinge = gear:FindFirstChild(prefix .. "Hinge")
		local pivot = gear:GetAttribute("Pivot") or Vector3.zero
		local flick, flip, spin = Motion.inspect(shape, sign, id == "Inspect" and u or 0, reduced)
		if main then
			main.Transform = rotate(pivot, flick) * rotate(Vector3.new(0, 0, 0.448), spin)
		end
		if hinge then
			hinge.Transform = rotate(pivot, flip)
		end
	end
end
return function(players, run, reducedMotion)
	local rigs = {}
	players.PlayerRemoving:Connect(function(p)
		rigs[p] = nil
	end)
	run.PreSimulation:Connect(function()
		local now = workspace:GetServerTimeNow()
		for _, p in players:GetPlayers() do
			local c = p.Character
			if not c or not c.Parent then
				rigs[p] = nil
				continue
			end
			local rig = rigs[p]
			if not rig or rig.character ~= c or not rig.joints.RightShoulder or not rig.joints.RightShoulder.Parent then
				rig = bind(c)
				rigs[p] = rig
			end
			local id, u, wind, hit = Motion.sample(p, now)
			gearPose(rig, id, u, reducedMotion())
			local wall = p:GetAttribute("WallSide") or 0
			local dash = Motion.dash(p, now)
			if dash > 0 and id == "" then
				id, hit = "Dash", dash
			elseif id == "" and p:GetAttribute("Sliding") then
				id, hit = "Slide", 1
			elseif id == "" and wall ~= 0 then
				id, hit, u = "Wall", 1, (now * 2) % 1
			end
			if p:GetAttribute("CapturedBy") then
				id, hit = "Captive", 1
			elseif p:GetAttribute("DownedUntil") then
				id, hit, u = "Downed", 1, (now * 1.4) % 1
			elseif p:GetAttribute("RevivingUntil") then
				id, hit = "Revive", 1
			elseif p:GetAttribute("CarryingUntil") then
				id, hit = "Capture", 1
			elseif (p:GetAttribute("TrickUntil") or 0) > now then
				id, hit = "Trick", 1
			end
			local hum = c:FindFirstChildOfClass("Humanoid")
			local air = hum and hum.FloorMaterial == Enum.Material.Air
			if rig.wasAir and not air then
				rig.landed = now
			end
			rig.wasAir = air
			if id == "" and rig.landed and now - rig.landed < 0.18 then
				id, hit = "Landing", 1 - (now - rig.landed) / 0.18
			end
			local guard = p:GetAttribute("Guard") or ""
			local clipId = id
			if id == "" and guard ~= "" then
				clipId = "Guard" .. guard
			end
			local override = clips[rig.r15 and "R15" or "R6"][clipId]
			local stamp = p:GetAttribute("MotionStart")
			if clipId ~= rig.id or (id ~= "" and stamp ~= rig.stamp) then
				rig.id, rig.stamp = clipId, stamp
				if rig.track then
					rig.track:Stop(0.06)
					rig.track = nil
				end
				local animator = c:FindFirstChildWhichIsA("Animator", true)
				if override and animator then
					local clip = Instance.new("Animation")
					clip.AnimationId = "rbxassetid://" .. override
					local track = animator:LoadAnimation(clip)
					local definition = manifest.Clips[clipId]
					track.Priority = Enum.AnimationPriority[definition and definition.Priority or "Action"]
					track.Looped = definition and definition.Loop or false
					track:Play(0.05)
					rig.track = track
					clip:Destroy()
				end
			end
			if rig.track and rig.track.IsPlaying then
				apply(rig, {})
				continue
			end
			local weapon = p:GetAttribute("Stance") and "Hands" or p:GetAttribute("Weapon")
			if not weapon or p:GetAttribute("InLobby") then
				apply(rig, {})
				continue
			end
			local move = Moves.List[id]
			local pose = Body.pose(id, u, wind, hit, move and move.Side or "", guard, weapon, wall)
			if id == "" and guard == "" then
				for _, arm in { "Left", "Right" } do
					local angles = pose[arm .. "Shoulder"]
					if p:GetAttribute("Aiming") then
						angles[1] += 9
					end
					if p:GetAttribute("Sprint") then
						angles[1] -= 23
					end
				end
			end
			apply(rig, pose)
		end
	end)
end
]====]
moduleAnimations.Parent = root
local moduleArsenal = Instance.new("ModuleScript")
moduleArsenal.Name = "Arsenal"
moduleArsenal.Source = [====[
-- Timings are seconds. Spread and camera kick are in degrees.
local A = { Limit = 5, Order = { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" } }
A.Knife = { Run = 22, Sprint = 30, Equip = 0.14, Holster = 0.1, Weight = 0 }
A.Guns = {
	Wasp = {
		Class = "SMG",
		Damage = 12,
		Magazine = 32,
		RPM = 900,
		ADS = 0.18,
		Ready = 0.14,
		Reload = 1.7,
		Run = 20,
		Sprint = 27,
		Strafe = 13,
		Weight = 1,
		Range = 46,
		Hip = 2,
		Aim = 0.45,
		Vertical = 0.6,
		Horizontal = 0.42,
		Auto = true,
	},
	Raptor = {
		Class = "AR",
		Damage = 18,
		Magazine = 30,
		RPM = 480,
		ADS = 0.25,
		Ready = 0.20,
		Reload = 1.9,
		Run = 18,
		Sprint = 24,
		Strafe = 10,
		Weight = 3,
		Range = 90,
		Hip = 2.5,
		Aim = 0.22,
		Vertical = 0.9,
		Horizontal = 0.34,
		Auto = true,
	},
	Breach = {
		Class = "Shotgun",
		Damage = 8,
		Pellets = 8,
		Magazine = 5,
		RPM = 75,
		ADS = 0.22,
		Ready = 0.18,
		Reload = 2.2,
		Run = 18,
		Sprint = 25,
		Strafe = 11,
		Weight = 2,
		Range = 18,
		Hip = 5,
		Aim = 3.5,
		Vertical = 3,
		Horizontal = 0.8,
	},
	Atlas = {
		Class = "LMG",
		Damage = 20,
		Magazine = 75,
		RPM = 420,
		ADS = 0.42,
		Ready = 0.35,
		Reload = 4.2,
		Run = 15,
		Sprint = 20,
		Strafe = 7,
		Weight = 6,
		Range = 105,
		Hip = 3,
		Aim = 0.32,
		Vertical = 1,
		Horizontal = 0.5,
		Auto = true,
	},
	Longshot = {
		Class = "Sniper",
		Damage = 75,
		Magazine = 5,
		RPM = 48,
		ADS = 0.45,
		Ready = 0.38,
		Reload = 3,
		Run = 15.5,
		Sprint = 21,
		Strafe = 7.5,
		Weight = 5,
		Range = 200,
		Hip = 6,
		Aim = 0.02,
		Vertical = 4,
		Horizontal = 0.7,
	},
	Falcon = {
		Class = "DMR",
		Damage = 35,
		Magazine = 15,
		RPM = 240,
		ADS = 0.32,
		Ready = 0.26,
		Reload = 2.3,
		Run = 16.5,
		Sprint = 22,
		Strafe = 9,
		Weight = 4,
		Range = 135,
		Hip = 3,
		Aim = 0.1,
		Vertical = 1.6,
		Horizontal = 0.35,
	},
}
A.Slots = { "Optic", "Muzzle", "Barrel", "Underbarrel", "Magazine", "Grip", "Stock", "Module" }
A.Parts = {}
local function add(slot, id, mods, allowed, zoom)
	A.Parts[id] = { Slot = slot, Mods = mods, Allowed = allowed, Zoom = zoom }
end
local precision = { Longshot = true, Falcon = true }
local compact = { Wasp = true, Raptor = true, Breach = true }
for i, id in ipairs({ "Mini", "Reflex", "Holo", "2x", "3x", "4x", "6x", "8x" }) do
	add("Optic", id, { ADS = i * 2, Weight = i }, i >= 7 and precision or nil, ({ 1.1, 1.2, 1.35, 2, 3, 4, 6, 8 })[i])
end
add("Muzzle", "Compensator", { Vertical = -15, ADS = 5, Weight = 2 })
add("Muzzle", "Brake", { Horizontal = -18, Ready = 5 })
add("Muzzle", "Light tip", { Ready = -5, Vertical = 8 })
add("Barrel", "Short", { ADS = -8, Ready = -8, Sprint = 3, Range = -15, Vertical = 8, Horizontal = 8 }, compact)
add("Barrel", "Long", { Range = 20, ADS = 10, Sprint = -5, Weight = 8 })
add("Barrel", "Heavy", { Vertical = -12, Horizontal = -12, Aim = -8, Sprint = -6, ADS = 10, Weight = 10 })
add("Barrel", "Light", { Sprint = 5, Equip = -7, Vertical = 10, Horizontal = 10, Aim = 8 })
add("Underbarrel", "Vertical", { Vertical = -18, ADS = 8 })
add("Underbarrel", "Angled", { Horizontal = -15, Strafe = -5 })
add("Underbarrel", "Handguard", { ADS = -6, Equip = -4, Vertical = 10 })
add("Underbarrel", "Tactical", { Aim = -10, Recovery = -10, Ready = 7 })
add("Magazine", "Extended", { Magazine = 35, Reload = 15, Sprint = -3, ADS = 5, Weight = 6 })
add("Magazine", "Fast", { Reload = -20, Magazine = -15 })
add("Magazine", "Slim", { Run = 3, Equip = -6, Magazine = -20, Weight = -5 })
add("Grip", "Quickdraw", { ADS = -15, Vertical = 10, Horizontal = 10 })
add("Grip", "Sprint", { Ready = -15, Equip = -4, Aim = 10 })
add("Grip", "Stability", { Vertical = -12, Horizontal = -12, ADS = 8 })
add("Grip", "Precision", { Recovery = -15, Aim = -8, Ready = 8 })
add("Stock", "Light stock", { Sprint = 5, Strafe = 8, Vertical = 12, Horizontal = 12, Aim = 6 })
add("Stock", "Heavy stock", { Vertical = -15, Horizontal = -15, Aim = -8, Sprint = -5, Strafe = -10, Weight = 8 })
add("Stock", "Mobile", { Strafe = 10, Horizontal = 10 })
add("Stock", "Collapsed", { Sprint = 8, Ready = -10, Vertical = 18, Horizontal = 18 }, compact)
add("Module", "Focus", { Hip = -20, Weight = 4 })
add("Module", "Align", { Aim = -12, ADS = -4, Strafe = -6 })
A.Examples = {
	Wasp = { "Mini", "Short", "Sprint", "Light stock", "Fast" },
	Raptor = { "Reflex", "Compensator", "Heavy", "Vertical", "Heavy stock" },
	Breach = { "Short", "Sprint", "Light stock", "Fast" },
	Atlas = { "Holo", "Compensator", "Heavy", "Extended", "Stability" },
	Longshot = { "6x", "Long", "Stability", "Heavy stock", "Fast" },
	Falcon = { "2x", "Light", "Quickdraw", "Light stock", "Brake" },
}
A.Min = { ADS = -35, Ready = -35, Vertical = -40, Horizontal = -40, Reload = -25 }
A.Max = { Sprint = 12, Range = 30 }
function A.calculate(id, parts)
	local base = A.Guns[id]
	if not base or type(parts) ~= "table" then
		return
	end
	local g = table.clone(base)
	g.Zoom = 1
	g.Equip = base.Equip or 0.12 + 0.05 * g.Weight
	g.Holster = base.Holster or 0.07 + 0.025 * g.Weight
	g.Recovery = base.Recovery or 0.24
	g.Reserve = base.Reserve or g.Magazine * 4
	local sums = {}
	local count = 0
	for slot, key in pairs(parts) do
		local item = A.Parts[key]
		count += 1
		if count > A.Limit or not item or item.Slot ~= slot or (item.Allowed and not item.Allowed[id]) then
			return
		end
		g.Zoom = item.Zoom or g.Zoom
		for stat, value in pairs(item.Mods) do
			sums[stat] = (sums[stat] or 0) + value
		end
	end
	for stat, value in pairs(sums) do
		g[stat] *= 1 + math.clamp(value, A.Min[stat] or -50, A.Max[stat] or 80) / 100
	end
	g.Magazine = math.round(g.Magazine)
	g.Sprint = math.min(29.5, g.Sprint)
	g.Empty = g.Reload * (base.EmptyFactor or 1.16)
	g.Count = count
	return g
end
function A.speed(g, sprint, aim)
	if aim then
		return g.Strafe
	end
	return sprint and g.Sprint or g.Run
end
function A.hit(g, distance, part)
	local falloff = math.clamp((distance - g.Range) / g.Range, 0, 1)
	local multiplier = part == "Head" and (g.Head or 1.25)
		or (string.find(part, "Torso") or part == "HumanoidRootPart") and 1
		or (g.Limb or 0.85)
	return g.Damage * multiplier * (1 - falloff * (g.Falloff or (g.Pellets and 0.9 or 0.65)))
end
return A
]====]
moduleArsenal.Parent = root
local moduleAssetRegistry = Instance.new("ModuleScript")
moduleAssetRegistry.Name = "AssetRegistry"
moduleAssetRegistry.Source = [====[
-- Owner-reviewed visual replacements only. No runtime downloads or asset requires.
-- Import using art/ApproveWeapon.luau after reviewing license and all descendants.
local Registry = { Weapons = {} }
for _, name in { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" } do
	Registry.Weapons[name] =
		{ Enabled = false, Kit = "Approved_" .. name, SourceUrl = "", License = "", ReviewedBy = "" }
end
function Registry.approved(name)
	local entry = Registry.Weapons[name]
	if not entry or entry.Enabled ~= true or entry.Kit ~= "Approved_" .. name then
		return nil
	end
	if
		type(entry.SourceUrl) ~= "string" or not entry.SourceUrl:match("^https://create%.roblox%.com/store/asset/%d+")
	then
		return nil
	end
	if
		type(entry.License) ~= "string"
		or #entry.License == 0
		or type(entry.ReviewedBy) ~= "string"
		or #entry.ReviewedBy == 0
	then
		return nil
	end
	return entry.Kit
end
return Registry
]====]
moduleAssetRegistry.Parent = root
local moduleAudioConfig = Instance.new("ModuleScript")
moduleAudioConfig.Name = "AudioConfig"
moduleAudioConfig.Source = [====[
-- Only add experience-authorized uploaded IDs after permission verification.
return {
	Assets = {
		LobbyVent = { Channel = "Music", Volume = 0.32 },
		RoundStart = { Channel = "Announcements", Volume = 0.48 },
		Atlas = { Channel = "Weapons", Volume = 0.55 },
		Block = { Channel = "Combat", Volume = 0.55 },
		Breach = { Channel = "Weapons", Volume = 0.55 },
		Dash = { Channel = "Combat", Volume = 0.55 },
		DashReady = { Channel = "UI", Volume = 0.55 },
		Elimination = { Channel = "Combat", Volume = 0.55 },
		Equip = { Channel = "Weapons", Volume = 0.55 },
		Extinction = { Channel = "Announcements", Volume = 0.55 },
		Falcon = { Channel = "Weapons", Volume = 0.55 },
		Glitch = { Channel = "Combat", Volume = 0.55 },
		GuardBreak = { Channel = "Combat", Volume = 0.55 },
		Inferno = { Channel = "Combat", Volume = 0.55 },
		Kick = { Channel = "Combat", Volume = 0.55 },
		Longshot = { Channel = "Weapons", Volume = 0.55 },
		Menu = { Channel = "UI", Volume = 0.55 },
		PerfectBlock = { Channel = "Combat", Volume = 0.55 },
		Punch = { Channel = "Combat", Volume = 0.55 },
		Raptor = { Channel = "Weapons", Volume = 0.55 },
		Reload = { Channel = "Weapons", Volume = 0.55 },
		Resonance = { Channel = "Combat", Volume = 0.55 },
		Rupture = { Channel = "Combat", Volume = 0.55 },
		Sever = { Channel = "Combat", Volume = 0.55 },
		Singularity = { Channel = "Combat", Volume = 0.55 },
		Slash = { Channel = "Combat", Volume = 0.55 },
		Slide = { Channel = "Combat", Volume = 0.55 },
		Streak = { Channel = "Announcements", Volume = 0.55 },
		Vector = { Channel = "Combat", Volume = 0.55 },
		Voltage = { Channel = "Combat", Volume = 0.55 },
		Wall = { Channel = "Combat", Volume = 0.55 },
		Wasp = { Channel = "Weapons", Volume = 0.55 },
	},
	Aliases = {
		Heavy = "Punch",
		Retreat = "Punch",
		Uppercut = "Punch",
		LeftHook = "Punch",
		RightHook = "Punch",
		Roundhouse = "Kick",
		Spin = "Kick",
		Backflip = "Kick",
		Reverse = "Slash",
		Sweep = "Slash",
		Cross = "Slash",
	},
	Channels = { Music = true, Weapons = true, Combat = true, UI = true, Announcements = true },
	MaxVoices = 24,
}
]====]
moduleAudioConfig.Parent = root
local moduleAudioCues = Instance.new("ModuleScript")
moduleAudioCues.Name = "AudioCues"
moduleAudioCues.Source = [====[
local config = require(script.Parent.AudioConfig)
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Audio = {}
local volumes = {}
local voices = {}
local ambient
function Audio.configure(value)
	for channel in config.Channels do
		volumes[channel] = math.clamp(value[channel] or 0.65, 0, 1)
	end
	if ambient then
		ambient.Volume = config.Assets.LobbyVent.Volume * volumes.Music
	end
end
function Audio.play(cue)
	local spec = config.Assets[config.Aliases[cue] or cue]
	if
		type(spec) ~= "table"
		or type(spec.Id) ~= "number"
		or spec.Id <= 0
		or spec.Id % 1 ~= 0
		or not config.Channels[spec.Channel]
	then
		return
	end
	for i = #voices, 1, -1 do
		if not voices[i].Parent then
			table.remove(voices, i)
		end
	end
	if #voices >= config.MaxVoices then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. spec.Id
	sound.Volume = math.clamp(spec.Volume or 0.5, 0, 1) * (volumes[spec.Channel] or 0.65)
	sound.Parent = SoundService
	table.insert(voices, sound)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	Debris:AddItem(sound, 8)
end
function Audio.lobby(active)
	if ambient then
		if not active then
			ambient:Destroy()
			ambient = nil
		end
		return
	end
	local spec = config.Assets.LobbyVent
	if not active or type(spec.Id) ~= "number" or spec.Id <= 0 or spec.Id % 1 ~= 0 then
		return
	end
	ambient = Instance.new("Sound")
	ambient.Looped = true
	ambient.SoundId = "rbxassetid://" .. spec.Id
	ambient.Volume = spec.Volume * (volumes.Music or 0.65)
	ambient.Parent = SoundService
	ambient:Play()
end
return Audio
]====]
moduleAudioCues.Parent = root
local moduleBodyMotion = Instance.new("ModuleScript")
moduleBodyMotion.Name = "BodyMotion"
moduleBodyMotion.Source = [====[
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
]====]
moduleBodyMotion.Parent = root
local client = Instance.new("LocalScript")
client.Name = "CombatAlphaClient"
client.Source = [====[
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Run = game:GetService("RunService")
local Debris = game:GetService("Debris")
local p = Players.LocalPlayer
local root = RS:WaitForChild("CombatAlpha")
local remote = root:WaitForChild("Action")
local gui = Instance.new("ScreenGui")
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Name = "CombatAlphaHUD"
gui.ResetOnSpawn = false
gui.Parent = p:WaitForChild("PlayerGui")
require(root:WaitForChild("CombatMechanicsUI"))(gui, remote, p)
local config = require(root:WaitForChild("Config"))
local A = require(root:WaitForChild("Arsenal"))
require(root:WaitForChild("PowerMenu"))(gui, remote, root, config.Mode == "Training")
local page = require(root:WaitForChild("Gunsmith"))(gui, remote, root, config.Mode == "Training")
require(root.TrainingGuide)(gui, p, page)
local cosmeticPage = require(root:WaitForChild("CosmeticMenu"))(gui, remote, root, p, page)
local cosmeticEffects = require(root:WaitForChild("CosmeticEffects"))
require(root:WaitForChild("PartyMenu"))(gui, remote, p)
local GunEffects = require(root.GunEffects)
local Audio = require(root:WaitForChild("AudioCues"))
local dashRules = require(root:WaitForChild("Dash"))
remote:FireServer("LoadPresets")
remote:FireServer("CosmeticProfile")
local function label(name, size, pos, text)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Size = size
	l.Position = pos
	l.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
	l.BackgroundTransparency = 0.2
	l.TextColor3 = Color3.fromRGB(240, 242, 247)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.Text = text
	l.Parent = gui
	return l
end
local status = label("Status", UDim2.new(0.6, 0, 0, 38), UDim2.new(0.2, 0, 0, 15), "Waiting")
local info = label("Info", UDim2.new(0.8, 0, 0, 32), UDim2.new(0.1, 0, 1, -40), "Vector")
local notice = label("Notice", UDim2.new(0.4, 0, 0, 30), UDim2.new(0.3, 0, 0.7, 0), "")
notice.Visible = false
local dot = label("Crosshair", UDim2.fromOffset(6, 6), UDim2.new(0.5, -3, 0.5, -3), "")
dot.BackgroundColor3 = Color3.new(1, 1, 1)
dot.BackgroundTransparency = 0
gui.IgnoreGuiInset = true
local guard = false
local firing = false
local jumping = false
local lastWall = 0
local function aim()
	local cam = workspace.CurrentCamera
	local c = p.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not cam or not r then
		return Vector3.new(0, 0, -1)
	end
	local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { c }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 250, rp)
	local dest = hit and hit.Position or ray.Origin + ray.Direction * 250
	local dir = dest - (r.Position + Vector3.new(0, 1.5, 0))
	return dir.Magnitude > 0.01 and dir.Unit or ray.Direction
end
local function send(action, a, b)
	remote:FireServer(action, a, b)
end
local function melee()
	return p:GetAttribute("Stance") or p:GetAttribute("Weapon") == "Knife"
end
local thirdPerson = false
local originalMinZoom = p.CameraMinZoomDistance
local recoilPitch, recoilYaw = 0, 0
local reducedMotion = false
local baseFov = 75
local preferences = require(root.Settings).clean({ fov = 75, reduced = false })
local settingsRevision = 0
local settingsTouched = false
local function savePreferences()
	settingsTouched = true
	preferences.fov = baseFov
	preferences.reduced = reducedMotion
	Audio.configure(preferences.volumes)
	settingsRevision += 1
	local revision = settingsRevision
	task.delay(2.1, function()
		if revision == settingsRevision then
			send("SaveSettings", preferences)
		end
	end)
end
local accessPage = require(root.AccessibilityMenu)(gui, function()
	return preferences
end, savePreferences)
require(root.ExtinctionHUD)(gui, remote, root, p, function()
	return reducedMotion or preferences.flashes
end)
local updateView = require(root:WaitForChild("ViewRig"))(gui, p)
local function transportButton(text, attribute, action, y)
	local button = Instance.new("TextButton")
	button.Text = text
	button.Size = UDim2.fromOffset(145, 28)
	button.Position = UDim2.new(1, -157, 0, y)
	button.Parent = gui
	local function refresh()
		button.Visible = root:GetAttribute(attribute) == true
			and (action == "Surrender" or p:GetAttribute("InLobby") == true)
	end
	root:GetAttributeChangedSignal(attribute):Connect(refresh)
	p:GetAttributeChangedSignal("InLobby"):Connect(refresh)
	button.Activated:Connect(function()
		send(action)
	end)
	refresh()
end
transportButton("Vote to surrender", "CompetitiveCamera", "Surrender", 216)
transportButton("Reconnect", "DistributedQueue", "ReconnectMatch", 120)
transportButton("Ranked 4v4", "RankedQueue", "RankedQueue", 152)
transportButton("Ranked standings", "RankedQueue", "RankedProfile", 184)
local standings = Instance.new("ScrollingFrame", gui)
standings.Size = UDim2.fromScale(0.5, 0.65)
standings.Position = UDim2.fromScale(0.25, 0.16)
standings.BackgroundColor3 = Color3.fromRGB(25, 31, 45)
standings.AutomaticCanvasSize = Enum.AutomaticSize.Y
standings.CanvasSize = UDim2.new()
standings.ZIndex = 30
standings.Visible = false
remote.OnClientEvent:Connect(function(kind, data)
	if kind ~= "RankedProfile" or not p:GetAttribute("InLobby") then
		return
	end
	standings:ClearAllChildren()
	Instance.new("UIListLayout", standings)
	local close = Instance.new("TextButton", standings)
	close.Text = "Close standings"
	close.Size = UDim2.new(1, 0, 0, 30)
	close.Activated:Connect(function()
		standings.Visible = false
	end)
	local function row(value)
		local label = Instance.new("TextLabel", standings)
		label.Text = value
		label.TextColor3 = Color3.new(1, 1, 1)
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 25)
	end
	row(data.season .. " • " .. data.label .. " • " .. data.rp .. " RP")
	row(string.format("%d wins • %d played", data.wins, data.played))
	if data.played < 5 then
		row(string.format("Placements %d / 5", data.played))
	end
	if (data.restrictedUntil or 0) > workspace:GetServerTimeNow() then
		row("Ranked queue reopens " .. os.date("!%H:%M UTC", data.restrictedUntil))
	end
	if data.played >= 5 then
		row("Season peak • " .. data.peak .. " RP")
	end
	for _, match in ipairs(data.history or {}) do
		row(
			string.format("Match • %+d RP • %d RP", match.delta, match.rp)
				.. (match.conduct and " • " .. match.conduct or "")
		)
	end
	row("Season leaderboard")
	for i, entry in ipairs(data.top) do
		row(string.format("%d. Player %s • %d RP", i, entry.key, entry.value))
	end
	standings.Visible = true
end)
Audio.lobby(p:GetAttribute("InLobby"))
root:GetAttributeChangedSignal("RoundActive"):Connect(function()
	if root:GetAttribute("RoundActive") and not p:GetAttribute("InLobby") then
		Audio.play("RoundStart")
	end
end)
p:GetAttributeChangedSignal("InLobby"):Connect(function()
	Audio.lobby(p:GetAttribute("InLobby"))
	if not p:GetAttribute("InLobby") then
		standings.Visible = false
	end
end)

p:GetAttributeChangedSignal("DashStatus"):Connect(function()
	local status = p:GetAttribute("DashStatus")
	if status == "DASHING" then
		Audio.play("Dash")
	elseif status == "DASH READY" then
		Audio.play("DashReady")
	end
end)
p:GetAttributeChangedSignal("MotionStart"):Connect(function()
	task.defer(function()
		Audio.play(p:GetAttribute("Pose") or "")
	end)
end)
p:GetAttributeChangedSignal("Sliding"):Connect(function()
	if p:GetAttribute("Sliding") then
		Audio.play("Slide")
	end
end)
p:GetAttributeChangedSignal("WallSide"):Connect(function()
	if (p:GetAttribute("WallSide") or 0) ~= 0 then
		Audio.play("Wall")
	end
end)
local hitUntil = 0
local hitHead = false
local cameraToggle = Instance.new("TextButton")
cameraToggle.Size = UDim2.fromOffset(125, 30)
cameraToggle.Position = UDim2.new(1, -137, 0, 14)
cameraToggle.Text = "VIEW [M]"
cameraToggle.Parent = gui
local function toggleView()
	if root:GetAttribute("CompetitiveCamera") then
		return
	end
	Audio.play("Menu")
	thirdPerson = not thirdPerson
	cameraToggle.Text = thirdPerson and "THIRD PERSON [M]" or "FIRST PERSON [M]"
end
cameraToggle.Activated:Connect(toggleView)
local settings = Instance.new("TextButton")
settings.Size = UDim2.fromOffset(125, 30)
settings.Position = UDim2.new(1, -137, 0, 48)
settings.Text = "FOV 75"
settings.Parent = gui
settings.Activated:Connect(function()
	baseFov = baseFov == 75 and 85 or baseFov == 85 and 95 or 75
	settings.Text = "FOV " .. baseFov
	savePreferences()
end)
local motion = Instance.new("TextButton")
motion.Size = UDim2.fromOffset(125, 30)
motion.Position = UDim2.new(1, -137, 0, 82)
motion.Text = "MOTION ON"
motion.Parent = gui
motion.Activated:Connect(function()
	reducedMotion = not reducedMotion
	savePreferences()
	motion.Text = reducedMotion and "REDUCED MOTION" or "MOTION ON"
end)
UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.M then
		toggleView()
	end
end)
local jumpConsumed = false
UIS.JumpRequest:Connect(function()
	if p:GetAttribute("Sliding") and not jumpConsumed then
		jumpConsumed = true
		send("SlideJump")
	end
end)
CAS:BindActionAtPriority("DeadshiftSlideJump", function(_, phase)
	if not p:GetAttribute("Sliding") then
		return Enum.ContextActionResult.Pass
	end
	if phase == Enum.UserInputState.Begin and not jumpConsumed then
		jumpConsumed = true
		send("SlideJump")
	end
	return Enum.ContextActionResult.Sink
end, false, 3000, Enum.KeyCode.Space)
p:GetAttributeChangedSignal("Sliding"):Connect(function()
	jumpConsumed = false
end)
local function attack(right, axis)
	if guard or accessPage.Visible or page.Visible or cosmeticPage.Visible or p:GetAttribute("MenuOpen") then
		return
	end
	if melee() then
		if not axis then
			for _, key in { "W", "S", "A", "D" } do
				if UIS:IsKeyDown(Enum.KeyCode[key]) then
					axis = key
					break
				end
			end
		end
		send("Melee", aim(), { axis = axis, secondary = right })
	elseif not right then
		send("Shoot", aim())
	end
end
local touchIndex = 0
local function bind(name, keys, fn, touch)
	if #keys > 0 then
		CAS:BindAction(name, function(_, phase)
			if
				accessPage.Visible
				or page.Visible
				or cosmeticPage.Visible
				or UIS:GetFocusedTextBox()
				or not root:GetAttribute("RoundActive")
				or p:GetAttribute("InLobby")
			then
				return Enum.ContextActionResult.Pass
			end
			fn(phase)
			return Enum.ContextActionResult.Sink
		end, false, table.unpack(keys))
	end
	if not touch or not UIS.TouchEnabled then
		return
	end
	local button = Instance.new("TextButton")
	button.Text = name
	button:SetAttribute("MobileControl", true)
	button.TextScaled = true
	button.BackgroundColor3 = Color3.fromRGB(32, 44, 56)
	button.TextColor3 = Color3.new(1, 1, 1)

	button.Size = UDim2.fromScale(0.081, 0.08)
	button.Position = UDim2.fromScale(0.47 + 0.086 * (touchIndex % 6), 0.60 - 0.09 * math.floor(touchIndex / 6))
	touchIndex += 1
	button.Parent = gui
	local function visibility()
		button.Visible = not accessPage.Visible
			and not page.Visible
			and not cosmeticPage.Visible
			and root:GetAttribute("RoundActive") == true
			and not p:GetAttribute("InLobby")
	end
	visibility()
	accessPage:GetPropertyChangedSignal("Visible"):Connect(visibility)
	page:GetPropertyChangedSignal("Visible"):Connect(visibility)
	cosmeticPage:GetPropertyChangedSignal("Visible"):Connect(visibility)
	root:GetAttributeChangedSignal("RoundActive"):Connect(visibility)
	p:GetAttributeChangedSignal("InLobby"):Connect(visibility)
	button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		fn(Enum.UserInputState.Begin)
		input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if
				input.UserInputState == Enum.UserInputState.End
				or input.UserInputState == Enum.UserInputState.Cancel
			then
				fn(Enum.UserInputState.End)
			end
		end)
	end)
end
local function once(fn)
	return function(phase)
		if phase == Enum.UserInputState.Begin then
			fn()
		end
	end
end
local nextFire = 0
local function fire()
	local g = A.Guns[p:GetAttribute("Gun")]
	if not g or melee() or guard or accessPage.Visible or page.Visible then
		firing = false
		return
	end
	attack(false)
	nextFire = os.clock() + 60 / g.RPM
	firing = g.Auto == true
end
bind("Attack", { Enum.UserInputType.MouseButton1 }, function(phase)
	if phase ~= Enum.UserInputState.Begin then
		firing = false
		return
	end
	if melee() then
		attack(false)
		return
	end
	if p:GetAttribute("Sprint") then
		send("Sprint", false)
	end
	firing = true
	nextFire = os.clock() + math.max(0, (p:GetAttribute("FireAt") or 0) - workspace:GetServerTimeNow())
	if p:GetAttribute("Sprint") then
		nextFire = os.clock() + (p:GetAttribute("Ready") or 0.4) + 0.02
	elseif nextFire <= os.clock() then
		fire()
	end
end, true)
bind("Kick/ADS", { Enum.UserInputType.MouseButton2 }, function(phase)
	local down = phase == Enum.UserInputState.Begin
	if down and melee() then
		attack(true)
	else
		send("ADS", down)
	end
end, true)
bind(
	"Inspect",
	{ Enum.KeyCode.G },
	once(function()
		send("Inspect")
	end),
	true
)
bind(
	"Slide",
	{ Enum.KeyCode.LeftControl, Enum.KeyCode.LeftAlt },
	once(function()
		send("Slide")
	end),
	true
)
bind("Sprint", { Enum.KeyCode.LeftShift }, function(phase)
	send("Sprint", phase == Enum.UserInputState.Begin)
end, true)
bind("Dash", { Enum.KeyCode.Q }, function(phase)
	if phase == Enum.UserInputState.Begin then
		local c = p.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local d = h and h.MoveDirection or Vector3.zero
		send("Dash", d.Magnitude > 0.1 and d or aim())
	elseif phase == Enum.UserInputState.End or phase == Enum.UserInputState.Cancel then
		send("DashRelease")
	end
end, true)
UIS.WindowFocusReleased:Connect(function()
	send("DashRelease")
end)
UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Q then
		send("DashRelease")
	end
end)
bind(
	"Stance",
	{ Enum.KeyCode.C },
	once(function()
		send("Stance")
	end),
	true,
	UDim2.new(1, -160, 1, -225)
)
bind(
	"Gun",
	{ Enum.KeyCode.One },
	once(function()
		send("Equip", "Gun")
	end),
	true,
	UDim2.new(1, -235, 1, -150)
)
bind(
	"Knife",
	{ Enum.KeyCode.Two },
	once(function()
		send("Equip", "Knife")
	end),
	true,
	UDim2.new(1, -235, 1, -225)
)
bind(
	"Reload",
	{ Enum.KeyCode.R },
	once(function()
		send("Reload")
	end),
	true,
	UDim2.new(1, -85, 1, -300)
)
for i, k in ipairs({ "Z", "X", "V" }) do
	bind(
		k,
		{ Enum.KeyCode[k] },
		once(function()
			send("Power", aim(), k)
		end),
		true,
		UDim2.new(1, -85 - (i - 1) * 75, 1, -375)
	)
end

bind(
	"Feint",
	{ Enum.KeyCode[config.FeintKey] },
	once(function()
		send("Feint")
	end),
	true,
	UDim2.new(1, -160, 1, -300)
)
local keys = { W = "High", A = "Left", S = "Low", D = "Right" }
local function heldDirection()
	for _, key in { "A", "S", "D", "W" } do
		if UIS:IsKeyDown(Enum.KeyCode[key]) then
			return keys[key]
		end
	end
	return "High"
end
local function clearGuard()
	guard = false
	send("Guard", "None")
end
bind("Guard", { Enum.KeyCode.F }, function(s)
	if s == Enum.UserInputState.Begin then
		guard = true
		send("Guard", heldDirection())
	elseif s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then
		clearGuard()
	end
end, false)
for k, d in pairs(keys) do
	CAS:BindActionAtPriority("Guard" .. k, function(_, s)
		if not guard then
			return Enum.ContextActionResult.Pass
		end
		if s == Enum.UserInputState.Begin then
			send("Guard", d)
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode[k])
end
if UIS.TouchEnabled then
	bind(
		"Wall jump",
		{},
		once(function()
			send("WallJump", aim())
		end),
		true
	)
	for _, axis in { "W", "S", "A", "D" } do
		bind(
			axis .. " hit",
			{},
			once(function()
				if melee() then
					attack(false, axis)
				end
			end),
			true
		)
	end
	bind(
		"W kick",
		{},
		once(function()
			if melee() then
				attack(true, "W")
			end
		end),
		true
	)
	bind(
		"S kick",
		{},
		once(function()
			if melee() then
				attack(true, "S")
			end
		end),
		true
	)
	for i, d in ipairs({ "Left", "High", "Low", "Right" }) do
		bind("Block " .. d, {}, function(s)
			if s == Enum.UserInputState.Begin then
				guard = true
				send("Guard", d)
			elseif s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then
				clearGuard()
			end
		end, true, UDim2.new(0.12, (i - 1) * 58, 1, -105))
	end
end
UIS.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.Space then
		jumping = true
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then
		jumping = false
		send("WallJump", aim())
	end
end)
local function stopMenuInput()
	firing = false
	if accessPage.Visible or page.Visible or cosmeticPage.Visible then
		send("DashRelease")
		clearGuard()
		send("ADS", false)
		send("Sprint", false)
	end
end
accessPage:GetPropertyChangedSignal("Visible"):Connect(stopMenuInput)
page:GetPropertyChangedSignal("Visible"):Connect(stopMenuInput)
cosmeticPage:GetPropertyChangedSignal("Visible"):Connect(stopMenuInput)
root:GetAttributeChangedSignal("RoundActive"):Connect(function()
	firing = false
	guard = false
	jumping = false
end)
local rematch = Instance.new("TextButton")
rematch.Size = UDim2.fromOffset(180, 42)
rematch.Position = UDim2.new(0.5, -90, 0.5, -21)
rematch.Text = "JOIN NEXT MATCH"
rematch.BackgroundColor3 = Color3.fromRGB(62, 220, 202)
rematch.Parent = gui
rematch.Activated:Connect(function()
	send("Rematch")
end)
local vitals = label("Vitals", UDim2.fromOffset(210, 28), UDim2.new(0, 12, 1, -76), "")
vitals.TextScaled = true
local drill = Instance.new("TextButton")
drill.Size = UDim2.fromOffset(170, 34)
drill.Position = UDim2.fromOffset(12, 148)
drill.BackgroundColor3 = Color3.fromRGB(35, 48, 60)
drill.TextColor3 = Color3.new(1, 1, 1)
drill.Parent = gui
drill.Activated:Connect(function()
	send("Drill")
end)
bind(
	"Drill",
	{ Enum.KeyCode.T },
	once(function()
		send("Drill")
	end),
	false
)
local leave = label("QueueStatus", UDim2.fromOffset(175, 34), UDim2.fromOffset(12, 190), "")
local leaveButton = Instance.new("TextButton")
leaveButton.Size = UDim2.fromScale(1, 1)
leaveButton.Parent = leave
leaveButton.Activated:Connect(function()
	send(p:GetAttribute("InTraining") and "ExitTraining" or "LeaveQueue")
end)
local cooldownBar = Instance.new("Frame")
cooldownBar.Size = UDim2.fromOffset(120, 4)
cooldownBar.Position = UDim2.new(0.5, -60, 1, -58)
cooldownBar.BackgroundColor3 = Color3.fromRGB(53, 65, 81)
cooldownBar.BorderSizePixel = 0
cooldownBar.Parent = gui
local cooldownFill = Instance.new("Frame")
cooldownFill.BackgroundColor3 = Color3.fromRGB(67, 220, 190)
cooldownFill.BorderSizePixel = 0
cooldownFill.Parent = cooldownBar
local trainingLocker = Instance.new("TextButton")
trainingLocker.Size = UDim2.fromOffset(170, 32)
trainingLocker.Position = UDim2.fromOffset(12, 231)
trainingLocker.Text = "Cosmetic previews"
trainingLocker.Parent = gui
trainingLocker.Activated:Connect(function()
	send("TrainingCosmetics")
end)
local function update()
	trainingLocker.Visible = p:GetAttribute("InTraining") == true
		and not cosmeticPage.Visible
		and not accessPage.Visible
		and not page.Visible
	local queued = p:GetAttribute("QueuedMode")
	local training = config.Mode == "Lobby" and p:GetAttribute("InTraining")
	leave.Visible = queued ~= nil or training == true
	leaveButton.Text = training and "Return to lobby" or "Leave " .. (queued or "") .. " queue"
	drill.Visible = p:GetAttribute("InTraining") and not accessPage.Visible and not page.Visible
	drill.Text =
		string.format("[T] %s   •   Hits %d%%", p:GetAttribute("Drill") or "Stand", p:GetAttribute("Accuracy") or 0)
	local character = p.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	vitals.Visible = humanoid ~= nil and not accessPage.Visible and not page.Visible
	if humanoid then
		vitals.Text = string.format(
			"%s   •   %d HP   •   %.1f studs/s",
			p:GetAttribute("Power") or "Vector",
			math.ceil(humanoid.Health),
			humanoid.WalkSpeed
		)
	end
	rematch.Visible = p:GetAttribute("AwaitRematch") == true and not accessPage.Visible and not page.Visible

	status.Text = string.format(
		"%s   |   BLUE %s : %s RED",
		root:GetAttribute("Status") or "Waiting",
		root:GetAttribute("BlueScore") or 0,
		root:GetAttribute("RedScore") or 0
	)
	local dash = p:GetAttribute("DashStatus") or "DASH READY"
	local remaining = math.max(0, (p:GetAttribute("DashReadyAt") or 0) - workspace:GetServerTimeNow())
	cooldownBar.Visible = dash == "DASH COOLDOWN" and remaining > 0
	if cooldownBar.Visible then
		cooldownFill.Size = UDim2.fromScale(1 - math.clamp(remaining / dashRules.Cooldown, 0, 1), 1)
		dash = string.format("DASH %.1fs", remaining)
	end
	local function cd(key)
		return math.ceil(math.max(0, (p:GetAttribute(key .. "Until") or 0) - workspace:GetServerTimeNow()))
	end
	info.TextScaled = true
	info.Text = string.format(
		"%s   %s   %d / %d   |   %s   |   %s Guard %d   |   Z %d   X %d   C Stance   V %d",
		p:GetAttribute("Stance") and "Hands" or melee() and "Knives" or p:GetAttribute("Gun") or "",
		p:GetAttribute("Action") or "",
		p:GetAttribute("Ammo") or 0,
		p:GetAttribute("Reserve") or 0,
		dash,
		p:GetAttribute("Guard") or "",
		p:GetAttribute("GuardStamina") or 100,
		cd("Z"),
		cd("X"),
		cd("V")
	)
end
local zoom = 0
local spectated
local function updateSpectator(cam, combat)
	if not cam then
		return false
	end
	local own = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	local active = combat and p:GetAttribute("SpectateAllowed") and (not own or own.Health <= 0)
	if active then
		for _, ally in Players:GetPlayers() do
			local hum = ally.Character and ally.Character:FindFirstChildOfClass("Humanoid")
			if
				ally ~= p
				and ally.Team == p.Team
				and ally:GetAttribute("SpectateAllowed")
				and hum
				and hum.Health > 0
			then
				spectated = hum
				cam.CameraSubject = hum
				return true
			end
		end
	end
	if spectated and own then
		cam.CameraSubject = own
	end
	spectated = nil
	return false
end
Run:BindToRenderStep("DeadshiftAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local combat = root:GetAttribute("RoundActive") and not p:GetAttribute("InLobby")
	local menu = accessPage.Visible
		or page.Visible
		or cosmeticPage.Visible
		or p:GetAttribute("MenuOpen")
		or UIS:GetFocusedTextBox()
	local spectating = updateSpectator(workspace.CurrentCamera, combat)
	if root:GetAttribute("CompetitiveCamera") then
		thirdPerson = false
		cameraToggle.Text = "COMPETITIVE FIRST PERSON"
	end
	local firstPerson = combat and not menu and not thirdPerson and not spectating
	p.CameraMode = firstPerson and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
	p.CameraMinZoomDistance = combat and thirdPerson and math.min(6, p.CameraMaxZoomDistance) or originalMinZoom
	local cam = workspace.CurrentCamera
	if cam and not reducedMotion then
		cam.CFrame *= CFrame.Angles(math.rad(recoilPitch), math.rad(recoilYaw), 0)
	end
	updateView(firstPerson, dt, zoom, recoilPitch, reducedMotion)
	local decay = math.exp(-dt * 19)
	recoilPitch *= decay
	recoilYaw *= decay
	if UIS.MouseEnabled then
		UIS.MouseDeltaSensitivity = preferences.sensitivity
			* (p:GetAttribute("Aiming") and preferences.adsSensitivity or 1)
		local lock = combat
			and not spectating
			and not accessPage.Visible
			and not page.Visible
			and not cosmeticPage.Visible
			and not p:GetAttribute("MenuOpen")
			and not UIS:GetFocusedTextBox()
		UIS.MouseBehavior = lock and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = not lock
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if h then
			h.AutoRotate = not lock
		end
		if lock and r and h and h.Health > 0 then
			local forward = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
			if forward.Magnitude > 0.01 then
				r.CFrame = CFrame.lookAt(r.Position, r.Position + forward)
			end
		end
	end
end)
local nextHudUpdate = 0
Run.RenderStepped:Connect(function(dt)
	if os.clock() >= nextHudUpdate then
		nextHudUpdate = os.clock() + 0.05
		update()
	end
	local hit = os.clock() < hitUntil
	dot.BackgroundColor3 = hit and (hitHead and Color3.fromRGB(255, 180, 80) or Color3.fromRGB(72, 255, 218))
		or Color3.new(1, 1, 1)
	dot.Size = hit and UDim2.fromOffset(10, 10) or UDim2.fromOffset(6, 6)
	dot.Position = hit and UDim2.new(0.5, -5, 0.5, -5) or UDim2.new(0.5, -3, 0.5, -3)
	local now = os.clock()
	if firing and now >= nextFire then
		fire()
	end
	local cam = workspace.CurrentCamera
	local target = p:GetAttribute("Aiming") and 1 or 0
	local step = dt / math.max(0.01, p:GetAttribute("ADS") or 0.25)
	zoom += math.clamp(target - zoom, -step, step)
	if cam then
		cam.FieldOfView = baseFov + ((baseFov - 15) / (p:GetAttribute("Zoom") or 1) - baseFov) * zoom
	end
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		local base = thirdPerson and Vector3.new(1.5, 0.45, 0) or Vector3.zero
		if p:GetAttribute("Sliding") and not reducedMotion then
			base -= Vector3.yAxis * 0.85
		end
		h.CameraOffset = h.CameraOffset:Lerp(base, 1 - math.exp(-dt * 20))
	end
	if (jumping or (UIS.TouchEnabled and h and h.Jump)) and now - lastWall > 0.15 then
		lastWall = now
		send("Wall", aim())
	end
end)
local function fx(pos, color, size)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * size
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.35
	part.CanCollide = false
	part.CanQuery = false
	part.Anchored = true
	part.Position = pos
	part.Parent = workspace
	Debris:AddItem(part, 0.18)
end
remote.OnClientEvent:Connect(function(kind, a, b)
	if kind == "CosmeticProfile" and a.settings then
		if not settingsTouched then
			preferences = require(root.Settings).clean(a.settings) or preferences
			baseFov = preferences.fov
			reducedMotion = preferences.reduced
		end
		Audio.configure(preferences.volumes)
		settings.Text = "FOV " .. baseFov
		motion.Text = reducedMotion and "REDUCED MOTION" or "MOTION ON"
	elseif kind == "CosmeticFX" then
		local cam = workspace.CurrentCamera
		local item = require(root.Cosmetics).Items[b]
		if cam and item and item.Category == "Elimination" and (cam.CFrame.Position - a).Magnitude <= 60 then
			Audio.play("Elimination")
		end
		if
			cam
			and not reducedMotion
			and not preferences.flashes
			and (cam.CFrame.Position - a).Magnitude <= (preferences.quality == "Low" and 45 or 95)
		then
			cosmeticEffects.play(workspace, a, b, false)
		end
	elseif kind == "Streak" then
		Audio.play("Streak")
		notice.Text = a
		notice.Visible = true
		task.delay(1, function()
			if notice.Text == a then
				notice.Visible = false
			end
		end)
	elseif kind == "Kick" then
		Audio.play(p:GetAttribute("Gun") or "Gun")
		recoilPitch = math.min(6, recoilPitch + a)
		recoilYaw = math.clamp(recoilYaw + (math.random() - 0.5) * 2 * b, -3, 3)
	elseif kind == "HitConfirm" then
		hitUntil = os.clock() + 0.13
		hitHead = a == true
	elseif kind == "AbilityFX" then
		local camera = workspace.CurrentCamera
		if camera and (camera.CFrame.Position - a).Magnitude <= 80 then
			Audio.play(b.Power)
		end
		if (reducedMotion or preferences.flashes or preferences.quality == "Low") and b.Shape ~= "Warning" then
			return
		end
		local definition = require(root.Powers).Definitions[b.Power]
		local cam = workspace.CurrentCamera
		if not cam or (cam.CFrame.Position - a).Magnitude > 210 then
			return
		end
		local part = Instance.new("Part")
		part.CanTouch = false
		part.CastShadow = false
		part.Shape = b.Shape == "Streak" and Enum.PartType.Block or Enum.PartType.Ball
		part.Size = b.Shape == "Warning" and Vector3.new(12, 0.12, 12)
			or b.Shape == "Streak" and Vector3.new(0.3, 0.3, 9)
			or Vector3.one * 4
		part.Position = a
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Color = Color3.fromRGB(table.unpack(definition.Color))
		part.Material = Enum.Material.Neon
		part.Transparency = 0.65
		part.Parent = workspace
		game:GetService("TweenService")
			:Create(part, TweenInfo.new(b.Duration), { Transparency = 1, Size = part.Size * 1.4 })
			:Play()
		Debris:AddItem(part, b.Duration)
	elseif kind == "Impact" then
		fx(a, Color3.fromRGB(120, 255, 245), 1.2)
	elseif kind == "Notice" then
		local cue = ({ ["GUARD BROKEN"] = "GuardBreak", ["PERFECT BLOCK"] = "PerfectBlock", BLOCKED = "Block" })[a]
		if cue then
			Audio.play(cue)
		end
		notice.Text = a
		notice.Visible = true
		task.delay(0.65, function()
			notice.Visible = false
		end)
	elseif kind == "PowerFX" then
		fx(a, Color3.fromRGB(65, 165, 255), 5)
	elseif kind == "Shot" then
		GunEffects.shot(a, b, reducedMotion or preferences.flashes, UIS.TouchEnabled or preferences.quality == "Low")
	end
end)
require(root:WaitForChild("Animations"))(Players, Run, function()
	return reducedMotion
end)
]====]
local server = Instance.new("Script")
server.Name = "CombatAlphaServer"
server.Source = [====[
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Teams = game:GetService("Teams")
local Run = game:GetService("RunService")
local root = RS:WaitForChild("CombatAlpha")
local Config = require(root.Config)
local Extinction = require(root.Extinction)
local remote = root.Action
local A = require(root.Arsenal)
local Moves = require(root.Moves)
local Models = require(root.Models)
local Powers = require(root.Powers)
local Revival = require(root.Revival)
local profiles = require(root.Profiles).new()
local Movement = require(root.Movement)
local Dash = require(root.Dash)
local powerRuntime
local Cross = require(root.CrossServer)
local Competitive = require(root.Competitive)
local RankedRules = require(root.Ranked)
local transportRole = Cross.role()
local transport = transportRole and Cross.new(function(p, message)
	remote:FireClient(p, "Notice", message)
end)
local reservedMatch, reservedId
local lobbyEnabled = Config.Mode == "Lobby" and transportRole ~= "Match"
local mode = assert(Config.Modes[lobbyEnabled and "Duel" or Config.Mode], "Invalid combat mode")
local Lobby = require(root.Lobby)
local Rules = require(root.MatchRules)
local maps = SS:WaitForChild("CombatAlphaMaps")
local preview = workspace:FindFirstChild("CombatAlphaPreview")
if preview and preview:GetAttribute("DeadshiftManaged") then
	preview:Destroy()
end
local old = workspace:FindFirstChild("ActiveCombatArena")
if old and old:GetAttribute("DeadshiftManaged") then
	old:Destroy()
end
local arena = maps[mode.Map]:Clone()
arena:SetAttribute("DeadshiftManaged", true)
arena.Name = "ActiveCombatArena"
arena.Parent = workspace
local function team(name, color)
	local t = Teams:FindFirstChild(name) or Instance.new("Team")
	t.Name = name
	t.TeamColor = BrickColor.new(color)
	t.AutoAssignable = false
	t.Parent = Teams
	return t
end
local blue = team("Blue", "Bright blue")
local red = team("Red", "Bright red")
Players.CharacterAutoLoads = false
local Catalog = require(root.Cosmetics)
local cosmetics = require(root.CosmeticStore).new()
local awardCrates
local releaseConfig = require(root.ReleaseConfig)
local shopOffers = require(root.ShopOffers)
if releaseConfig.Purchases then
	game:GetService("MarketplaceService").ProcessReceipt = function(receipt)
		local items = releaseConfig.Products[receipt.ProductId]
		if items and cosmetics.receipt(receipt.PlayerId, receipt.PurchaseId, items) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end
local Elimination = require(root.EliminationEffects)
local Parties = require(root.Parties)
local partyState = Parties.new()
local states = {}
local participants = {}
local active = false
local matchRunning = false
local scores = { Blue = 0, Red = 0 }
local trainingDummy
local extinction = {}
local revival
local recordKill
local tagModels = {}
local freeScores = {}
local matchKills = {}
local ballots, conduct = {}, {}
local surrenderWinner, rankedStarted
local queue = {}
local signs, lobbySpawn
local function cancelQueue(p)
	if transportRole == "Lobby" and not transport.cancel(p) then
		return false
	end
	for _, member in Parties.members(partyState, p) do
		queue[member] = nil
		member:SetAttribute("QueuedMode", nil)
	end
	return true
end
local function partyStatus(p)
	local members = Parties.members(partyState, p)
	for _, member in members do
		member:SetAttribute("PartyLeader", members[1].UserId)
		member:SetAttribute("PartySize", #members)
	end
end
local function partyEligible(p)
	return p.Parent == Players and p:GetAttribute("InLobby") and not participants[p] and not queue[p]
end
local function loadArena(nextMode)
	arena:Destroy()
	mode = nextMode
	arena = maps[mode.Map]:Clone()
	arena:SetAttribute("DeadshiftManaged", true)
	arena.Name = "ActiveCombatArena"
	arena.Parent = workspace
end
local function sendToLobby(p)
	p:SetAttribute("InTraining", false)
	p:SetAttribute("InLobby", true)
	p:SetAttribute("SpectateAllowed", false)
	p:SetAttribute("Locked", true)
	p.Neutral = true
	p.Team = nil
	local c = p.Character
	if c then
		c:PivotTo(CFrame.new(lobbySpawn))
	end
end
local function status(msg)
	root:SetAttribute("SoloMode", mode.Solo == true)
	root:SetAttribute("RoundActive", active)
	root:SetAttribute("Status", msg)
	root:SetAttribute("BlueScore", scores.Blue)
	root:SetAttribute("RedScore", scores.Red)
end
local function state(p)
	if not states[p] then
		states[p] =
			{ power = "Vector", gun = "Raptor", parts = {}, builds = {}, cd = {}, stats = A.calculate("Raptor", {}) }
	end
	return states[p]
end
local function body(p)
	local c = p:IsA("Model") and p or p.Character
	if not c then
		return
	end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then
		return h, r, c
	end
	return nil
end
local function ready(p)
	return active and participants[p] and not p:GetAttribute("DownedUntil") and body(p) ~= nil
end
local function cooldown(s, key, seconds)
	local n = os.clock()
	if (s.cd[key] or 0) > n then
		return false
	end
	s.cd[key] = n + seconds
	return true
end
local function vector(v)
	return typeof(v) == "Vector3"
		and v.Magnitude > 0.001
		and v.Magnitude < 100000
		and v.X == v.X
		and v.Y == v.Y
		and v.Z == v.Z
end
local function params(c)
	local r = RaycastParams.new()
	r.FilterType = Enum.RaycastFilterType.Exclude
	r.FilterDescendantsInstances = { c }
	return r
end
local function target(p, dir, range)
	local h, r, c = body(p)
	if not h then
		return
	end
	local hit = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), dir.Unit * range, params(c))
	if not hit then
		return
	end
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	local victim = model and Players:GetPlayerFromCharacter(model)
	if model and model == trainingDummy then
		return model, hit
	end
	if victim and (mode.Solo or victim.Team ~= p.Team) and victim ~= p and participants[victim] then
		return victim, hit
	end
	return nil, hit
end
local function setGuard(p, s, direction)
	s.guard = direction
	s.guardTime = os.clock()
	p:SetAttribute("Guard", direction or "")
end

local function guardMeter(p, s, value)
	s.guardMeter = math.clamp(value, 0, 100)
	p:SetAttribute("GuardStamina", math.floor(s.guardMeter))
end

local function damage(p, v, amount, direction, impulse)
	local vh, vr = body(v)
	local _, ar = body(p)
	if not vh or not ar then
		return
	end
	local attackerState = state(p)
	local time = os.clock()
	if direction and amount > 0 then
		if attackerState.lastVictim ~= v or time - attackerState.lastHit > 1.2 then
			attackerState.chain = 0
		end
		amount *= Moves.scale(attackerState.chain)
	end
	local function landed()
		if direction and amount > 0 then
			attackerState.lastVictim = v
			attackerState.lastHit = time
			attackerState.chain += 1
		end
		if mode.Training and p ~= trainingDummy then
			local continuing = attackerState.practiceTarget == v and time - (attackerState.practiceAt or 0) <= 1.2
			attackerState.practiceTotal = (continuing and attackerState.practiceTotal or 0) + amount
			attackerState.practiceAt = time
			attackerState.practiceTarget = v
			remote:FireClient(
				p,
				"Notice",
				string.format("%.1f damage • %.1f combo", amount, attackerState.practiceTotal)
			)
		end
	end
	if v == trainingDummy then
		landed()
		if amount > 0 then
			vh:TakeDamage(amount)
		end
		if impulse and vh.Health > 0 then
			vr.AssemblyLinearVelocity = impulse
		end
		return true
	end
	local vs = state(v)
	local now = os.clock()
	if not direction and now < (vs.deflectUntil or 0) then
		local delta = ar.Position - vr.Position
		if delta.Magnitude > 0.01 and vr.CFrame.LookVector:Dot(delta.Unit) > 0.65 then
			return false
		end
	end
	local toAttacker = ar.Position - vr.Position
	local reduction = Moves.block(vs.guard, direction, vr.CFrame.LookVector:Dot(toAttacker.Unit), now - vs.guardTime)
	if reduction < 1 then
		local perfect = reduction == 0
		vs.lastBlock = now
		guardMeter(v, vs, vs.guardMeter - (perfect and 8 or 14 + amount))
		if perfect then
			state(p).recoveryUntil = now + 0.45
		end
		if not perfect then
			if revival and revival.hit(p, v, amount * reduction) then
				return true
			end
			vh:TakeDamage(amount * reduction)
			if vh.Health <= 0 then
				recordKill(p, v, vr.Position)
			end
		end
		if vs.guardMeter == 0 then
			setGuard(v, vs, nil)
			vs.brokenUntil = now + 0.8
			-- Restore enough stamina after the break to defend again.
			remote:FireClient(v, "Notice", "GUARD BROKEN")
		elseif perfect then
			remote:FireClient(v, "Notice", "PERFECT BLOCK")
		else
			remote:FireClient(v, "Notice", "BLOCKED")
		end
		return
	end
	landed()
	if amount > 0 then
		if revival and revival.hit(p, v, amount) then
			return true
		end
		vh:TakeDamage(amount)
		if vh.Health <= 0 then
			recordKill(p, v, vr.Position)
		end
	end
	if impulse and vh.Health > 0 and now > vs.ccUntil then
		vs.ccUntil = now + 0.65
		vs.impulseUntil = now + 0.35
		if vr:CanSetNetworkOwnership() then
			vr:SetNetworkOwner(nil)
		end
		vr.AssemblyLinearVelocity = impulse
	end
	return true
end

local function beginStrike(p, s, character, direction, startup, feintable, resolve)
	local strike = { feintUntil = feintable and os.clock() + startup * 0.55 or 0 }
	s.strike = strike
	p:SetAttribute("AttackDirection", direction)
	task.delay(startup, function()
		if s.strike ~= strike then
			return
		end
		s.strike = nil
		if p.Character ~= character or not ready(p) then
			return
		end
		p:SetAttribute("AttackDirection", "")
		resolve()
	end)
end

local function publish(p, s)
	p:SetAttribute("Ammo", s.ammo)
	p:SetAttribute("Reserve", s.reserve)
	p:SetAttribute("Gun", s.gun)
	for _, slot in A.Slots do
		p:SetAttribute("Part_" .. slot, s.parts[slot])
	end
	p:SetAttribute("Zoom", s.stats.Zoom)
	p:SetAttribute("Ready", s.stats.Ready)
	p:SetAttribute("ADS", s.stats.ADS)
	p:SetAttribute("Weapon", s.weapon)
	p:SetAttribute("Stance", s.stance)
	local selected = s.cosmetics and s.cosmetics.equipped or Catalog.Defaults
	for category, id in selected do
		p:SetAttribute("Cosmetic_" .. category, id)
	end
	Models.equip(p.Character, s.stance and "Hands" or s.weapon, s.stats, s.parts, selected)
end
local function refreshCosmetics(p, profile)
	profile = profile or cosmetics.load(p.UserId)
	if profile and states[p] then
		states[p].cosmetics = profile
		if p.Character and states[p].weapon then
			publish(p, states[p])
		end
		remote:FireClient(p, "CosmeticProfile", cosmetics.view(profile), true)
	end
end
require(root.TradeRuntime)(remote, cosmetics, refreshCosmetics)
awardCrates = require(root.CrateRuntime)(remote, cosmetics, refreshCosmetics)
local function stop(p, s, now)
	if s.sprint then
		s.readyAt = now + s.stats.Ready
		p:SetAttribute("FireAt", workspace:GetServerTimeNow() + s.stats.Ready)
	end
	s.sprint = false
	s.aim = nil
	p:SetAttribute("Aiming", false)
	p:SetAttribute("Sprint", false)
end
-- Cosmetic telemetry only. Gameplay timers and validated state stay independent.
local function pose(p, id, startup, duration)
	p:SetAttribute("PoseStartup", startup)
	p:SetAttribute("PoseDuration", duration)
	p:SetAttribute("MotionStart", workspace:GetServerTimeNow())
	p:SetAttribute("Pose", id)
end
local function reset(p)
	p:SetAttribute("SecondChanceMode", mode.SecondChance == true)
	if revival then
		revival.reset(p, state(p).secondChanceUsed)
	end
	p:SetAttribute("TrickUntil", nil)
	state(p).trickUsed = nil
	local s = state(p)
	s.eliminated = false
	s.streak = 0
	p:SetAttribute("Killstreak", 0)
	s.weapon = "Knife"
	s.stance = false
	s.ammo = s.stats.Magazine
	s.reserve = s.stats.Reserve
	s.guard = nil
	s.guardTime = 0
	s.strike = nil
	s.lastVictim = nil
	s.bloom = 0
	s.anchor = nil
	s.pending = nil
	s.wallStart = nil
	s.visualWall = 0
	p:SetAttribute("WallSide", 0)
	p:SetAttribute("Pose", "")
	s.wallNormal = nil
	s.jumped = false
	s.lastBlock = 0
	s.ccUntil = 0
	s.wallUntil = 0
	s.dash = s.dash or Dash.state()
	Dash.finish(s.dash, os.clock())
	p:SetAttribute("DashReadyAt", workspace:GetServerTimeNow() + Dash.remaining(s.dash, os.clock()))
	s.dashRoot = nil
	p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
	s.slide = nil
	s.carryUntil = 0
	p:SetAttribute("Sliding", false)
	s.brokenUntil = 0
	s.recoveryUntil = 0
	s.impulseUntil = 0
	stop(p, s, os.clock())
	s.readyAt = 0
	guardMeter(p, s, 100)
	p:SetAttribute("Guard", "")
	p:SetAttribute("AttackDirection", "")
	p:SetAttribute("Action", "")
	p:SetAttribute("Power", s.power)
	s.history = {}
	s.energy = 0
	s.charge = nil
	s.deflectUntil = 0
end
local function endDash(p, s)
	local r = s.dashRoot
	if r and r.Parent then
		r.AssemblyLinearVelocity = Vector3.yAxis * r.AssemblyLinearVelocity.Y
		if r:CanSetNetworkOwnership() and os.clock() > s.impulseUntil then
			r:SetNetworkOwnershipAuto()
		end
	end
	s.dashRoot = nil
	Dash.finish(s.dash, os.clock())
	p:SetAttribute("DashReadyAt", workspace:GetServerTimeNow() + Dash.remaining(s.dash, os.clock()))
	p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
end
local function moveDash(p, s, r, c, distance)
	local delta = s.dashDirection * distance
	local ray = params(c)
	ray.RespectCanCollide = true
	local hit = workspace:Blockcast(r.CFrame, Vector3.new(3, 4, 3), delta, ray)
	local amount = Dash.sweptDistance(distance, hit and hit.Distance)
	-- Preserve gravity and existing vertical momentum; repeated dashes cannot hover.
	r.AssemblyLinearVelocity = Vector3.yAxis * r.AssemblyLinearVelocity.Y
	if amount > 0 then
		c:PivotTo(c:GetPivot() + s.dashDirection * amount)
	end
	s.anchor = r.CFrame
	s.distanceBudget = 12
	s.dashDistance += amount
	if hit then
		endDash(p, s)
	end
end
local function spawn(p, side, i, spawnSide)
	reset(p)
	p.Team = side
	p.Neutral = false
	local ok, err = pcall(function()
		p:LoadCharacterAsync()
	end)
	if not ok then
		warn("Deadshift could not spawn " .. p.Name .. ": " .. tostring(err))
		return
	end
	local c = p.Character
	if not c then
		return
	end
	local h = c:WaitForChild("Humanoid", 5)
	local marker = arena.Spawns:FindFirstChild((spawnSide or side).Name .. i)
	if c and marker then
		c:PivotTo(marker.CFrame * CFrame.new(0, 3, 0))
	end
	publish(p, state(p))
	if h then
		local shield = c:FindFirstChildOfClass("ForceField")
		if shield then
			shield:Destroy()
		end
		h.WalkSpeed = 0
		h.MaxHealth = 100
		h.Health = 100
	end
end
local function alive(t)
	local n = 0
	for p in pairs(participants) do
		if p.Parent and p.Team == t and not p:GetAttribute("DownedUntil") and body(p) then
			n += 1
		end
	end
	return n
end
local function roster()
	local a = {}
	for _, player in Players:GetPlayers() do
		if not lobbyEnabled and not player:GetAttribute("AwaitRematch") then
			table.insert(a, player)
		end
	end
	table.sort(a, function(x, y)
		return x.UserId < y.UserId
	end)
	return a
end
local function rosterPresent(required)
	local count = 0
	for p in pairs(participants) do
		if p.Parent == Players then
			count += 1
		end
	end
	return count == required
end

local reconnectSlots = {}
local reservedRoster
local function selectionRoster()
	local list = {}
	for p in participants do
		table.insert(list, { Player = p, Team = p.Team, Power = state(p).power })
	end
	for _, slot in reconnectSlots do
		if slot.expires > os.clock() then
			table.insert(list, { Team = slot.team, Power = slot.state.power })
		end
	end
	return list
end
local function selectPower(p, id)
	local list = selectionRoster()
	local record
	for _, entry in list do
		if entry.Player == p then
			record = entry
		end
	end
	if not record then
		return false
	end
	if not Powers.Definitions[id] or (not mode.Solo and not Powers.choose(list, record, id, true)) then
		return false
	end
	state(p).power = id
	p:SetAttribute("Power", id)
	state(p).locked = false
	p:SetAttribute("Locked", false)
	return true
end
powerRuntime = require(root.PowerRuntime)({
	body = body,
	state = state,
	params = params,
	ready = ready,
	damage = damage,
	target = target,
	remote = remote,
	bodyCharacter = function(p)
		local _, _, c = body(p)
		return c
	end,
	enemies = function(p)
		local list = {}
		for other in participants do
			if other ~= p and (mode.Solo or other.Team ~= p.Team) then
				table.insert(list, other)
			end
		end
		if trainingDummy then
			table.insert(list, trainingDummy)
		end
		return list
	end,
})
recordKill = function(p, v, position)
	if not active or not participants[p] or not participants[v] or p == v or (not mode.Solo and p.Team == v.Team) then
		return
	end
	local attacker = state(p)
	local confirmed, announcement = Elimination.confirm(attacker, state(v))
	if not confirmed then
		return
	end
	local userKey = tostring(p.UserId)
	matchKills[userKey] = (matchKills[userKey] or 0) + 1
	if attacker.trickShot then
		remote:FireClient(p, "Streak", "AERIAL SHIFT")
	end
	p:SetAttribute("Killstreak", attacker.streak)
	v:SetAttribute("Killstreak", 0)
	local selected = attacker.cosmetics and attacker.cosmetics.equipped or Catalog.Defaults
	remote:FireAllClients("CosmeticFX", position, selected.Elimination)
	if announcement then
		remote:FireClient(p, "Streak", announcement)
	end
	if not mode.Target then
		return
	end
	if mode.Tags then
		local tag = { team = v.Team.Name, consumed = false }
		local token = Instance.new("Part")
		token.Name = "Confirmation tag"
		token.Size = Vector3.new(1.25, 0.35, 1.25)
		token.Position = position
		token.Anchored = true
		token.CanCollide = false
		token.CanQuery = false
		token.Material = Enum.Material.Neon
		token.Color = v.Team.TeamColor.Color
		token.Parent = arena
		tagModels[token] = true
		token.Touched:Connect(function(part)
			local model = part:FindFirstAncestorOfClass("Model")
			local collector = model and Players:GetPlayerFromCharacter(model)
			if not active or not collector or not ready(collector) then
				return
			end
			local _, r = body(collector)
			if not r or (r.Position - token.Position).Magnitude > 5 then
				return
			end
			if Rules.collect(tag, collector.Team.Name) then
				scores[collector.Team.Name] += 1
			end
			if tag.consumed then
				tagModels[token] = nil
				token:Destroy()
			end
		end)
		task.delay(18, function()
			if tagModels[token] then
				tagModels[token] = nil
				token:Destroy()
			end
		end)
	elseif mode.Solo then
		local key = tostring(p.UserId)
		freeScores[key] = (freeScores[key] or 0) + 1
		p:SetAttribute("Eliminations", freeScores[key])
	else
		scores[p.Team.Name] += 1
	end
end

local function objectivePart(name, position, size, color)
	local marker = Instance.new("Part")
	marker.Name = name
	marker.Position = position
	marker.Size = size
	marker.Color = color
	marker.Material = Enum.Material.Neon
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.Parent = arena
	return marker
end

local function waitForRoundRoster(required)
	if rosterPresent(required) then
		return true
	end
	if not reservedRoster then
		return false
	end
	local deadline = os.clock() + 120
	while not rosterPresent(required) and os.clock() < deadline do
		for _, slot in reconnectSlots do
			if os.clock() >= slot.expires then
				return false
			end
		end
		status("Waiting for reserved players • " .. math.ceil(deadline - os.clock()) .. "s")
		task.wait(1)
	end
	return rosterPresent(required)
end
-- Respawn modes keep their clock running while a roster member reconnects.
local function rosterAvailable(required)
	if rosterPresent(required) then
		return true
	end
	if not reservedRoster then
		return false
	end
	local accounted = 0
	for p in participants do
		if p.Parent == Players then
			accounted += 1
		end
	end
	if accounted == 0 then
		return false
	end
	for _, slot in reconnectSlots do
		if os.clock() < slot.expires then
			accounted += 1
		end
	end
	return accounted == required
end

local function bombRound(attack, defense, required)
	local planted, detonation, defused
	local sites = {}
	local holds = {}
	local deadline = os.clock() + mode.RoundSeconds
	for index, x in { -58, 58 } do
		local site = objectivePart(
			index == 1 and "Site A" or "Site B",
			Vector3.new(x, 0.3, 0),
			Vector3.new(12, 0.25, 12),
			Color3.fromRGB(239, 187, 77)
		)
		table.insert(sites, site)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Plant objective"
		prompt.ObjectText = site.Name
		prompt.HoldDuration = 2
		prompt.MaxActivationDistance = 7
		prompt.Parent = site
		local function eligible(p)
			if
				not ready(p)
				or not prompt.Enabled
				or (planted and (planted ~= site or p.Team ~= defense))
				or (not planted and p.Team ~= attack)
			then
				return false
			end
			local _, r, c = body(p)
			local delta = site.Position - r.Position
			return delta.Magnitude <= 8 and not workspace:Raycast(r.Position, delta * 0.85, params(c))
		end
		prompt.PromptButtonHoldBegan:Connect(function(p)
			if eligible(p) then
				holds[p] = { site = site, start = os.clock(), duration = prompt.HoldDuration, valid = eligible }
			end
		end)
		prompt.PromptButtonHoldEnded:Connect(function(p)
			local hold = holds[p]
			if hold and hold.site == site then
				if os.clock() - hold.start + 0.1 < hold.duration then
					holds[p] = nil
				else
					hold.ended = os.clock()
				end
			end
		end)
		prompt.Triggered:Connect(function(p)
			local hold = holds[p]
			holds[p] = nil
			if not hold or hold.site ~= site or os.clock() - hold.start + 0.1 < hold.duration or not eligible(p) then
				return
			end
			local _, r, c = body(p)
			local delta = site.Position - r.Position
			if delta.Magnitude > 8 or workspace:Raycast(r.Position, delta * 0.85, params(c)) then
				return
			end
			local now = os.clock()
			if not planted and p.Team == attack and now < deadline then
				planted = site
				detonation = now + 40
				prompt.ActionText = "Defuse objective"
				prompt.HoldDuration = 4
				for _, other in sites do
					if other ~= site then
						other.ProximityPrompt.Enabled = false
					end
				end
			elseif planted == site and p.Team == defense and now < detonation then
				defused = true
				prompt.Enabled = false
			end
		end)
	end
	local winner
	while rosterAvailable(required) do
		local now = os.clock()
		for player, hold in holds do
			if
				not hold.valid(player)
				or (hold.ended and now - hold.ended > 0.3)
				or now - hold.start > hold.duration + 2
			then
				holds[player] = nil
			end
		end
		local outcome = Rules.bombResult(alive(attack), alive(defense), now, deadline, detonation, defused)
		if outcome then
			winner = outcome == "Attack" and attack or defense
			break
		end
		status(
			attack.Name
				.. " attacks • "
				.. (planted and "Defuse " or "Plant ")
				.. math.ceil((detonation or deadline) - now)
				.. "s"
		)
		task.wait(0.2)
	end
	for _, site in sites do
		site:Destroy()
	end
	return winner
end

local function payloadLeg(players, attack, required)
	local routeStart = Vector3.new(64, 3, -65)
	local routeEnd = Vector3.new(64, 3, 65)
	local vehicle = objectivePart("Escort vehicle", routeStart, Vector3.new(10, 5, 14), Color3.fromRGB(80, 104, 110))
	vehicle.Material = Enum.Material.Metal
	local checkpoint = {}
	for i = 1, 3 do
		checkpoint[i] = objectivePart(
			"Checkpoint " .. i,
			routeStart:Lerp(routeEnd, i / 3) - Vector3.yAxis * 2.5,
			Vector3.new(16, 0.2, 3),
			Color3.fromRGB(69, 205, 199)
		)
	end
	local start = os.clock()
	local progress = 0
	local last = start
	local deadAt = {}
	while rosterAvailable(required) do
		local now = os.clock()
		local push, contest = false, false
		for i, p in ipairs(players) do
			if not participants[p] then
				continue
			end
			local _, r = body(p)
			if r then
				deadAt[p] = nil
				if (r.Position - vehicle.Position).Magnitude <= 13 then
					if p.Team == attack then
						push = true
					else
						contest = true
					end
				end
			else
				deadAt[p] = deadAt[p] or now
				if now - deadAt[p] >= 3 then
					deadAt[p] = nil
					spawn(p, p.Team, (i - 1) % mode.PerTeam + 1, p.Team == attack and red or blue)
				end
			end
		end
		local elapsed = now - start
		local advanced, ended = Rules.payloadStep(progress, now - last, push, contest, elapsed, mode.RoundSeconds)
		if advanced ~= progress then
			progress = advanced
			vehicle.Position = routeStart:Lerp(routeEnd, progress)
		end
		last = now
		if ended then
			break
		end
		status(
			string.format(
				"%s escorts • %d%% • checkpoint %d/3 • %s",
				attack.Name,
				math.floor(progress * 100),
				math.floor(progress * 3),
				elapsed >= mode.RoundSeconds and "OVERTIME" or tostring(math.ceil(mode.RoundSeconds - elapsed)) .. "s"
			)
		)
		task.wait(0.15)
	end
	vehicle:Destroy()
	for _, marker in checkpoint do
		marker:Destroy()
	end
	return progress, os.clock() - start
end

local function payloadMatch(players, required)
	local results = {}
	for _, side in { blue, red } do
		if not rosterAvailable(required) then
			return "Match cancelled"
		end
		active = false
		for i, p in ipairs(players) do
			if participants[p] then
				spawn(p, p.Team, (i - 1) % mode.PerTeam + 1, p.Team == side and red or blue)
			end
		end
		for t = 20, 1, -1 do
			if not rosterAvailable(required) then
				return "Match cancelled"
			end
			status(side.Name .. " escorts • Prepare " .. t)
			task.wait(1)
		end
		active = true
		local distance, time = payloadLeg(players, side, required)
		results[side.Name] = { distance = distance, time = time }
	end
	if not rosterAvailable(required) then
		return "Match cancelled"
	end
	local winner = Rules.escort(results.Blue, results.Red)
	return winner == "Draw" and winner or winner .. " wins escort"
end

local function respawnMatch(players, required)
	extinction = {}
	root:SetAttribute("ExtinctionEnabled", Extinction.eligible(mode, reservedMatch and reservedMatch.mode == "Ranked"))
	root:SetAttribute("ExtinctionUntil", nil)

	local deadAt = {}
	freeScores = {}
	for i, p in ipairs(players) do
		if not participants[p] then
			continue
		end
		local side = p.Team
		local index = (i - 1) % mode.PerTeam + 1

		spawn(p, side, index)
		p:SetAttribute("Eliminations", 0)
		freeScores[tostring(p.UserId)] = 0
	end
	for i = 20, 1, -1 do
		if not rosterAvailable(required) then
			return "Match cancelled"
		end
		status("Prepare • " .. i)
		task.wait(1)
	end
	local deadline = os.clock() + mode.RoundSeconds
	local winner
	active = true
	while rosterAvailable(required) or (extinction.used and not extinction.resolved) do
		local now = os.clock()
		if Extinction.resolve(extinction, now) then
			winner = extinction.winner
			for target in participants do
				if target.UserId ~= extinction.owner and (mode.Solo or target.Team.Name ~= winner) then
					local hum = body(target)
					if hum then
						state(target).eliminated = true
						state(target).streak = 0
						target:SetAttribute("Killstreak", 0)
						hum.Health = 0
					end
				end
			end
			remote:FireAllClients("ExtinctionBlast")
			break
		end
		winner = not extinction.used and Rules.winner(mode.Solo and freeScores or scores, mode.Target, now >= deadline)
			or nil
		if winner then
			break
		end
		for i, p in ipairs(players) do
			if not participants[p] or not p.Parent or body(p) then
				deadAt[p] = nil
				continue
			end
			deadAt[p] = deadAt[p] or now
			if now - deadAt[p] >= 3 then
				deadAt[p] = nil
				spawn(p, p.Team, (i - 1) % mode.PerTeam + 1)
			end
		end
		status(
			(mode.Solo and "Free-for-all" or mode.Tags and "Kill Confirmed" or "Deathmatch")
				.. " • "
				.. math.max(0, math.ceil(deadline - now))
				.. "s"
		)
		task.wait(0.25)
	end
	active = false
	root:SetAttribute("ExtinctionEnabled", false)
	root:SetAttribute("ExtinctionUntil", nil)
	for player in participants do
		state(player).streak = 0
		player:SetAttribute("Killstreak", 0)
	end
	for token in pairs(tagModels) do
		token:Destroy()
	end
	table.clear(tagModels)
	if winner == "Draw" then
		return "Draw"
	end
	if not winner then
		return "Match cancelled"
	end
	local player = mode.Solo and Players:GetPlayerByUserId(tonumber(winner))
	return (player and player.DisplayName or winner) .. " wins"
end

local function runMatch(selected)
	if matchRunning then
		return
	end
	matchRunning = true
	table.clear(matchKills)
	scores = { Blue = 0, Red = 0 }
	participants = {}
	local a = selected or roster()
	local n = mode.PerTeam
	reservedRoster = reservedMatch and a or nil
	for i = 1, n * 2 do
		local p = a[i]
		if p then
			participants[p] = true
			p.Team = i <= n and blue or red
			p:SetAttribute("InLobby", false)
			p:SetAttribute("SpectateAllowed", not mode.Target and not mode.Payload and not mode.Training)
			queue[p] = nil
			p:SetAttribute("QueuedMode", nil)
			state(p).power = Powers.Order[(i - 1) % n + 1]
			state(p).locked = false
			p:SetAttribute("Locked", false)
		end
	end
	for _, p in ipairs(a) do
		if not participants[p] then
			p.Neutral = true
		end
	end
	local result
	if mode.Target then
		result = respawnMatch(a, n * 2)
	elseif mode.Payload then
		result = payloadMatch(a, n * 2)
	end
	local round = 0
	local rankedResult
	local infrastructureFailure = false
	local ranked = reservedMatch and reservedMatch.mode == "Ranked"
	rankedStarted = ranked and os.clock() or nil
	surrenderWinner = nil
	table.clear(ballots)
	table.clear(conduct)
	root:SetAttribute("CompetitiveCamera", ranked == true)
	while
		not mode.Target
		and not mode.Payload
		and (ranked and not rankedResult or not ranked and scores.Blue < mode.Wins and scores.Red < mode.Wins)
	do
		if not waitForRoundRoster(n * 2) then
			break
		end
		active = false
		local bi, ri = 0, 0
		for _, p in ipairs(a) do
			if p.Parent and participants[p] then
				state(p).secondChanceUsed = false
				if p.Team == blue then
					bi += 1
					spawn(p, blue, bi)
				else
					ri += 1
					spawn(p, red, ri)
				end
			end
		end
		for p in participants do
			state(p).locked = false
			p:SetAttribute("Locked", false)
		end
		for i = 20, 1, -1 do
			status("Round starts in " .. i)
			task.wait(1)
		end
		if not waitForRoundRoster(n * 2) then
			break
		end
		-- Admission during preparation can replace a Player after the initial spawn loop.
		-- Deploy missing characters only before combat opens.
		local deployed = true
		for i, p in ipairs(a) do
			if participants[p] and not body(p) then
				spawn(p, p.Team, (i - 1) % n + 1)
				if not body(p) then
					deployed = false
				end
			end
		end
		if not deployed then
			infrastructureFailure = true
			break
		end
		if not rosterPresent(n * 2) then
			continue
		end
		for p in participants do
			state(p).locked = true
			p:SetAttribute("Locked", true)
		end
		active = true
		round += 1
		local blueLeft, redLeft
		if mode.Bomb then
			local attack = round % 2 == 1 and blue or red
			local defense = attack == blue and red or blue
			local winner = bombRound(attack, defense, n * 2)
			blueLeft = winner == blue and 1 or 0
			redLeft = winner == red and 1 or 0
		else
			local deadline = os.clock() + mode.RoundSeconds
			while
				alive(blue) > 0
				and alive(red) > 0
				and not surrenderWinner
				and os.clock() < deadline
				and (reservedRoster or rosterPresent(n * 2))
			do
				status("FIGHT  |  " .. math.max(0, math.ceil(deadline - os.clock())) .. "s")
				task.wait(0.25)
			end
			blueLeft, redLeft = alive(blue), alive(red)
		end
		if revival then
			revival.finalize()
		end
		active = false
		if surrenderWinner then
			rankedResult = surrenderWinner
			break
		end
		if not waitForRoundRoster(n * 2) then
			break
		end
		if blueLeft > redLeft then
			scores.Blue += 1
			status("Blue wins round")
		elseif redLeft > blueLeft then
			scores.Red += 1
			status("Red wins round")
		else
			status("Draw — replay round")
		end
		if ranked then
			rankedResult = RankedRules.finish(scores.Blue, scores.Red, round)
		end
		task.wait(3)
	end
	reservedRoster = nil
	if ranked and round >= 1 then
		for user, slot in reconnectSlots do
			if os.clock() >= slot.expires then
				conduct[tostring(user)] = "Absent"
			end
		end
	end
	table.clear(reconnectSlots)
	rankedStarted = nil
	if ranked and not infrastructureFailure and not rankedResult and round >= 1 then
		local counts = { Blue = 0, Red = 0 }
		for p in participants do
			if p.Parent == Players then
				counts[p.Team.Name] += 1
			end
		end
		if counts.Blue == 4 and counts.Red < 4 then
			rankedResult = "Blue"
		elseif counts.Red == 4 and counts.Blue < 4 then
			rankedResult = "Red"
		end
	end
	if rankedResult then
		result = rankedResult == "Draw" and "Draw" or rankedResult .. " wins ranked"
		Competitive.record(reservedId, reservedMatch, rankedResult, table.clone(conduct))
	end
	status(
		result
			or (
				scores.Blue >= mode.Wins and "BLUE WINS MATCH"
				or scores.Red >= mode.Wins and "RED WINS MATCH"
				or "Match ended"
			)
	)
	active = false
	if
		not mode.Training
		and ((result and result ~= "Match cancelled") or (mode.Wins and math.max(scores.Blue, scores.Red) >= mode.Wins))
	then
		awardCrates(participants, table.clone(matchKills))
	end
	if reservedMatch then
		participants = {}
		transport.finish(reservedId)
		for _ = 1, 3 do
			local players = Players:GetPlayers()
			if #players == 0 then
				break
			end
			transport.returnLobby(players)
			task.wait(5)
		end
		status("Return to lobby unavailable • rejoin the experience")
		return
	end
	for player in participants do
		local previous
		if lobbyEnabled then
			for id, definition in Config.Modes do
				if definition == mode then
					previous = id
					break
				end
			end
		end
		state(player).rematchMode = previous
		player:SetAttribute("AwaitRematch", not lobbyEnabled or previous ~= nil)
		if lobbyEnabled then
			sendToLobby(player)
			if player.Character then
				local hum = player.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					hum.WalkSpeed = 16
				else
					task.spawn(function()
						pcall(function()
							player:LoadCharacterAsync()
						end)
						sendToLobby(player)
					end)
				end
			end
		elseif player.Character then
			player.Character:Destroy()
		end
	end
	participants = {}
	task.wait(5)
	matchRunning = false
	root:SetAttribute("CompetitiveCamera", false)
end
remote.OnServerEvent:Connect(function(p, action, a, b)
	local s = state(p)
	if typeof(action) ~= "string" then
		return
	end
	local time = os.clock()
	if time - (s.inputWindow or 0) >= 1 then
		s.inputWindow = time
		s.inputCount = 0
	end
	s.inputCount = (s.inputCount or 0) + 1
	if action == "DashRelease" then
		if s.dash and s.dash.started then
			endDash(p, s)
		end
		return
	end
	if s.inputCount > 45 then
		return
	end
	if action == "Surrender" then
		if not participants[p] or not cooldown(s, "Surrender", 2) then
			return
		end
		if
			rankedStarted
			and active
			and participants[p]
			and not surrenderWinner
			and os.clock() - rankedStarted >= 120
		then
			local count = RankedRules.vote(ballots, p.Team.Name, p.UserId, os.clock())
			if count then
				for member in participants do
					if member.Team == p.Team then
						remote:FireClient(member, "Notice", string.format("Surrender • %d/4 votes within 30s", count))
					end
				end
				if count == 4 then
					surrenderWinner = p.Team == blue and "Red" or "Blue"
				end
			end
		elseif participants[p] then
			remote:FireClient(p, "Notice", "Vote during a live ranked round after two minutes")
		end
		return
	end
	if action == "Extinction" then
		if
			active
			and participants[p]
			and ready(p)
			and Extinction.eligible(mode, reservedMatch and reservedMatch.mode == "Ranked")
		then
			if Extinction.activate(extinction, p.UserId, state(p).streak or 0, os.clock()) then
				extinction.winner = mode.Solo and tostring(p.UserId) or p.Team.Name
				local _, launchRoot = body(p)
				root:SetAttribute("ExtinctionOrigin", launchRoot.Position)
				root:SetAttribute("ExtinctionUntil", workspace:GetServerTimeNow() + Extinction.Warning)
			end
		end
		return
	end
	if action == "RequestHelp" then
		if active and participants[p] and p:GetAttribute("DownedUntil") and cooldown(s, "HelpPing", 5) then
			for ally in participants do
				if ally ~= p and ally.Team == p.Team then
					remote:FireClient(ally, "ReviveHelp", p)
				end
			end
		end
		return
	end
	if action == "SecondChance" then
		if
			Config.SecondChance.StudioPreview
			and Run:IsStudio()
			and mode.SecondChance
			and not (reservedMatch and reservedMatch.mode == "Ranked")
			and active
			and participants[p]
			and not body(p)
			and s.eliminated
			and not s.secondChanceUsed
		then
			s.secondChanceUsed = true
			spawn(p, p.Team, 1)
			remote:FireClient(p, "Notice", "Studio-only Second Chance preview. No purchase occurred.")
			return
		end
		remote:FireClient(
			p,
			"Notice",
			"Second Chance payments unavailable: product and published-server verification required."
		)
		return
	end
	if action == "Capture" or action == "ReleaseCapture" or action == "EscapeCapture" then
		if
			revival
			and active
			and participants[p]
			and (
				action ~= "Capture"
				or (
					s.weapon == "Gun"
					and not s.stance
					and not s.pending
					and not s.strike
					and not s.guard
					and time >= (s.recoveryUntil or 0)
				)
			)
		then
			revival.action(p, action)
		end
		return
	end
	if mode.Training and action == "Drill" and ready(p) and cooldown(s, "Drill", 0.4) then
		s.drill = ((s.drill or 0) + 1) % 3
		p:SetAttribute("Drill", ({ "Stand", "Move", "Guard" })[s.drill + 1])
		return
	end
	if
		action == "ReconnectMatch"
		and transportRole == "Lobby"
		and cooldown(s, "ReconnectMatch", 10)
		and p:GetAttribute("InLobby")
		and not queue[p]
	then
		if not transport.reconnect(p) then
			remote:FireClient(p, "Notice", "No reserved match found")
		end
		return
	end
	if
		action == "RankedQueue"
		and transportRole == "Lobby"
		and Competitive.active()
		and cooldown(s, "RankedQueue", 5)
	then
		local members = table.clone((Parties.members(partyState, p)))
		local season = Competitive.season()
		local function eligible()
			local current = Parties.members(partyState, p)
			if current[1] ~= p or #members > 4 or #members ~= #current then
				return false
			end
			for i, member in members do
				if current[i] ~= member or not partyEligible(member) then
					return false
				end
			end
			return true
		end
		if not eligible() then
			return
		end
		local total, lo, hi = 0, math.huge, -math.huge
		for _, member in members do
			local profile = Competitive.load(member.UserId, season)
			if not profile then
				remote:FireClient(p, "Notice", "Rating storage unavailable")
				return
			end
			if (profile.restrictedUntil or 0) > os.time() then
				remote:FireClient(p, "Notice", "A party member has a temporary ranked queue restriction")
				return
			end
			total += profile.mmr
			lo, hi = math.min(lo, profile.mmr), math.max(hi, profile.mmr)
		end
		if hi - lo > RankedRules.PartyGap then
			remote:FireClient(p, "Notice", "Party ratings exceed the ranked queue limit")
			return
		end
		if eligible() and transport.join(members, "Ranked", total / #members, eligible) then
			for _, member in members do
				queue[member] = "Ranked"
				member:SetAttribute("QueuedMode", "Ranked")
			end
		end
		return
	end
	if
		action == "RankedProfile"
		and transportRole == "Lobby"
		and Competitive.active()
		and cooldown(s, "RankedProfile", 10)
	then
		local season = Competitive.season()
		local profile = Competitive.load(p.UserId, season)
		if profile and p.Parent == Players then
			local top = Competitive.top()
			remote:FireClient(p, "RankedProfile", {
				label = RankedRules.rank(profile.rp, profile.played),
				rp = profile.rp,
				played = profile.played,
				wins = profile.wins,
				restrictedUntil = profile.restrictedUntil,
				peak = profile.peak,
				history = profile.history,
				season = season,
				top = top,
			})
		end
		return
	end
	if action == "LeaveQueue" and lobbyEnabled then
		cancelQueue(p)
		return
	end
	if
		action == "Party"
		and lobbyEnabled
		and not participants[p]
		and p:GetAttribute("InLobby")
		and cooldown(s, "Party", 0.5)
	then
		if a == "Leave" then
			cancelQueue(p)
			local members = table.clone((Parties.members(partyState, p)))
			Parties.leave(partyState, p)
			for _, member in members do
				partyStatus(member)
			end
		elseif a == "Decline" then
			partyState.invites[p] = nil
			p:SetAttribute("PartyInvite", "")
		elseif a == "Accept" and partyEligible(p) then
			if Parties.accept(partyState, p, time, partyEligible) then
				partyStatus(p)
			end
			p:SetAttribute("PartyInvite", "")
		elseif
			(a == "Invite" or a == "Transfer")
			and type(b) == "number"
			and b ~= 0
			and b > -1e15
			and b < 1e15
			and b % 1 == 0
		then
			local guest = Players:GetPlayerByUserId(b)
			if guest and partyEligible(p) and partyEligible(guest) then
				if a == "Invite" and Parties.invite(partyState, p, guest, time) then
					guest:SetAttribute("PartyInvite", p.DisplayName)
					local invite = partyState.invites[guest]
					task.delay(30, function()
						if partyState.invites[guest] == invite then
							partyState.invites[guest] = nil
							guest:SetAttribute("PartyInvite", "")
						end
					end)
				elseif a == "Transfer" and Parties.transfer(partyState, p, guest) then
					partyStatus(p)
				end
			end
		end
		return
	end
	if action == "ExitTraining" and lobbyEnabled and mode.Training and participants[p] then
		p:SetAttribute("InTraining", false)
		return
	end
	if action == "Rematch" and p:GetAttribute("AwaitRematch") then
		if lobbyEnabled then
			if not partyEligible(p) or not s.rematchMode then
				return
			end
			local members = Parties.members(partyState, p)
			local config = Config.Modes[s.rematchMode]
			if not config or #members > (config.Solo and 1 or config.PerTeam) then
				return
			end
			queue[p] = s.rematchMode
			p:SetAttribute("QueuedMode", s.rematchMode)
		end
		p:SetAttribute("AwaitRematch", false)
		return
	end
	if action == "TrainingCosmetics" and mode.Training and ready(p) then
		remote:FireClient(p, "OpenCosmetics", "Locker")
		return
	end
	if action == "CosmeticProfile" and not s.cosmeticBusy and cooldown(s, "CosmeticProfile", 5) then
		s.cosmeticBusy = true
		s.cosmetics = cosmetics.load(p.UserId)
		if s.cosmetics and not s.cosmetics.owned.rankedPrism then
			local season = Competitive.reward(p.UserId)
			if season and cosmetics.receipt(p.UserId, "rank:" .. season, { "rankedPrism" }) then
				s.cosmetics = cosmetics.load(p.UserId) or s.cosmetics
			end
		end
		s.cosmeticBusy = false
		if p.Parent ~= Players then
			return
		end
		if s.weapon then
			publish(p, s)
		end
		remote:FireClient(
			p,
			"CosmeticProfile",
			s.cosmetics and cosmetics.view(s.cosmetics) or { equipped = Catalog.Defaults, owned = {} },
			s.cosmetics ~= nil
		)
		return
	end
	if
		action == "ShopPurchase"
		and releaseConfig.Purchases
		and p:GetAttribute("InLobby")
		and cooldown(s, "ShopPurchase", 5)
	then
		local profile = cosmetics.load(p.UserId)
		local offer = profile and shopOffers.lookup(releaseConfig, a, profile.owned, os.time())
		if offer and p.Parent == Players and p:GetAttribute("InLobby") then
			local ok = pcall(function()
				game:GetService("MarketplaceService"):PromptProductPurchase(p, offer.product)
			end)
			if not ok then
				remote:FireClient(p, "Notice", "Roblox checkout unavailable")
			end
		end
		return
	end
	if action == "SaveSettings" and not s.cosmeticBusy and s.cosmetics and cooldown(s, "SaveSettings", 2) then
		s.cosmeticBusy = true
		local saved = cosmetics.updateSettings(p.UserId, s.cosmetics, a)
		s.cosmeticBusy = false
		if saved then
			s.cosmetics = saved
		elseif p.Parent == Players then
			remote:FireClient(p, "Notice", "Settings save unavailable")
		end
		return
	end
	if action == "EquipCosmetic" and not s.cosmeticBusy and cooldown(s, "EquipCosmetic", 0.6) then
		local allowed = (not active) or not participants[p] or mode.Training
		if not allowed or not s.cosmetics or not Catalog.selection(s.cosmetics.owned, a, b) then
			return
		end
		s.cosmeticBusy = true
		local saved = cosmetics.equip(p.UserId, s.cosmetics, a, b)
		s.cosmeticBusy = false
		if p.Parent ~= Players then
			return
		end
		if not saved then
			remote:FireClient(p, "CosmeticSaveFailed")
			return
		end
		s.cosmetics = saved
		if s.weapon then
			publish(p, s)
		end
		remote:FireClient(p, "CosmeticProfile", cosmetics.view(saved), true)
		return
	end
	if action == "LoadPresets" and not s.loading and cooldown(s, "LoadPresets", 5) then
		s.loading = true
		local profile = profiles:load(p.UserId)
		s.loading = false
		if not p.Parent then
			return
		end
		p:SetAttribute("Storage", profile and "Available" or "Unavailable")
		if profile then
			s.builds = profile.builds
			remote:FireClient(p, "Presets", profile.builds)
		end
		return
	end
	if action == "PowerSelect" and (not active or mode.Training) then
		if
			mode.Training
			and (not participants[p] or not s.dash or s.strike or s.pending or time < s.recoveryUntil or s.dash.started)
		then
			return
		end
		if selectPower(p, a) then
			s.charge = nil
			s.echo = nil
			s.energy = 0
			s.history = {}
			s.deflectUntil = 0
			for key in Powers.Cooldowns do
				p:SetAttribute(
					key .. "Until",
					workspace:GetServerTimeNow() + math.max(0, (s.cd[s.power .. key] or 0) - time)
				)
			end
		end
		return
	end
	if action == "LockPower" and (not active or mode.Training) and participants[p] then
		s.locked = true
		p:SetAttribute("Locked", true)
		return
	end
	if
		action == "Build"
		and (not active or (mode.Training and participants[p]) or (lobbyEnabled and not participants[p]))
	then
		if (not s.locked and not (lobbyEnabled and not participants[p])) or s.loading then
			return
		end
		if type(a) ~= "string" or type(b) ~= "table" or not cooldown(s, "Build", 0.25) then
			return
		end
		local g = A.calculate(a, b.parts)
		if not g or type(b.slot) ~= "number" or b.slot % 1 ~= 0 or b.slot < 1 or b.slot > 5 then
			return
		end
		if type(b.name) ~= "string" or #b.name > 24 or not b.name:match("^[%w _%-]+$") then
			return
		end
		if
			active
			and participants[p]
			and (not s.dash or s.pending or s.strike or s.guard or s.dash.started or not ready(p))
		then
			return
		end
		s.builds[a] = s.builds[a] or {}
		local build = { parts = b.parts, name = b.name, slot = b.slot }
		s.builds[a][b.slot] = build
		s.gun, s.parts, s.stats = a, b.parts, g
		s.shots, s.hits = 0, 0
		p:SetAttribute("Accuracy", 0)
		s.ammo, s.reserve = g.Magazine, g.Reserve
		s.weapon, s.stance = "Knife", false
		stop(p, s, time)
		publish(p, s)
		remote:FireClient(p, "Saved", a, build)
		profiles:saveSlot(p.UserId, a, build, function(ok)
			if p.Parent then
				p:SetAttribute("Storage", ok and "Saved" or "Save unavailable")
			end
		end)
		return
	end
	if not ready(p) then
		return
	end
	if revival then
		revival.cancel(p)
	end
	local h, r, c = body(p)
	local now = os.clock()
	local g = s.stats
	if p:GetAttribute("CarryingUntil") and action ~= "Shoot" and action ~= "ADS" and action ~= "Reload" then
		return
	end
	if action == "TrickShot" then
		if
			h.FloorMaterial == Enum.Material.Air
			and s.weapon == "Gun"
			and not s.stance
			and not s.pending
			and not s.guard
			and not s.trickUsed
			and not s.dash.started
			and not s.slide
			and not p:GetAttribute("CarryingUntil")
		then
			s.trickUsed = true
			p:SetAttribute("TrickUntil", workspace:GetServerTimeNow() + 0.85)
		end
		return
	end
	if action == "Guard" and a == "None" then
		setGuard(p, s, nil)
		return
	end
	if action == "ADS" and a == false then
		s.aim = nil
		p:SetAttribute("Aiming", false)
		return
	end
	if action == "Sprint" and a == false then
		if s.sprint then
			stop(p, s, now)
		end
		return
	end
	if s.pending then
		return
	end
	if action == "Guard" then
		if s.slide or s.strike or s.dash.started or now < math.max(s.brokenUntil, s.recoveryUntil) then
			return
		end
		if a == "Left" or a == "Right" or a == "High" or a == "Low" then
			if s.guard ~= a then
				local canPerfect = cooldown(s, "GuardSwitch", 0.25)
				stop(p, s, now)
				setGuard(p, s, a)
				if not canPerfect then
					s.guardTime = now - 1
				end
			end
		end
		return
	end
	if action == "Feint" then
		if s.strike and now < s.strike.feintUntil and cooldown(s, "Feint", 1.2) then
			s.strike = nil
			s.recoveryUntil = now + 0.22
			pose(p, "Feint", 0.075, 0.22)
			p:SetAttribute("Action", "")
			p:SetAttribute("AttackDirection", "")
		end
		return
	end
	if s.guard or s.strike or s.dash.started or now < math.max(s.recoveryUntil, s.brokenUntil) then
		return
	end
	if s.slide then
		if action == "SlideJump" and now - s.slide.start < Movement.Duration then
			local speed = Movement.jumpCarry(s.slide.sprint, Movement.slideSpeed(s.slide.sprint, now - s.slide.start))
			r.AssemblyLinearVelocity = s.slide.direction * speed + Vector3.yAxis * math.min(h.JumpPower, 50)
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			s.carryUntil = now + Movement.CarryTime
			pose(p, "SlideJump", 0.09, 0.34)
			s.carrySpeed = speed
			s.slide = nil
			p:SetAttribute("Sliding", false)
		end
		return
	end
	if action == "Slide" then
		local gear = s.weapon == "Gun" and not s.stance and g or A.Knife
		local horizontal = r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		if
			not Movement.canSlide(s.sprint, h.FloorMaterial ~= Enum.Material.Air, horizontal.Magnitude, gear.Sprint)
			or not cooldown(s, "Slide", Movement.Cooldown)
		then
			return
		end
		stop(p, s, now)
		s.slide = { start = now, direction = horizontal.Unit, sprint = gear.Sprint }
		r.AssemblyLinearVelocity = horizontal.Unit * Movement.slideSpeed(gear.Sprint, 0)
			+ Vector3.yAxis * r.AssemblyLinearVelocity.Y
		p:SetAttribute("Sliding", true)
		return
	end
	if action == "Sprint" and a == true then
		if not s.aim then
			s.sprint = true
			p:SetAttribute("Sprint", true)
		end
		return
	end
	if action == "ADS" and a == true and s.weapon == "Gun" and not s.stance then
		stop(p, s, now)
		s.aim = now + g.ADS
		p:SetAttribute("Aiming", true)
		return
	end
	local function transition(kind, duration, finish)
		stop(p, s, now)
		local token = {}
		s.pending = token
		pose(p, kind, duration * 0.47, duration)
		p:SetAttribute("Action", kind)
		task.delay(duration, function()
			if s.pending ~= token or p.Character ~= c then
				return
			end
			s.pending = nil
			p:SetAttribute("Action", "")
			if ready(p) then
				finish()
				publish(p, s)
			end
		end)
	end
	if action == "Equip" or action == "Stance" then
		local stance = action == "Stance" and not s.stance
		local dest = action == "Stance" and s.weapon or a
		if dest ~= "Gun" and dest ~= "Knife" then
			return
		end
		if dest == s.weapon and stance == s.stance then
			return
		end
		local old = s.weapon == "Gun" and not s.stance and g or A.Knife
		local new = dest == "Gun" and not stance and g or A.Knife
		transition("Equip", old.Holster + new.Equip, function()
			s.weapon, s.stance = dest, stance
			p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
		end)
		return
	end
	if action == "Inspect" and cooldown(s, "Inspect", 1.5) then
		transition("Inspect", 0.85, function() end)
		return
	end
	if action == "Reload" then
		if s.weapon ~= "Gun" or s.stance or s.ammo >= g.Magazine or s.reserve <= 0 then
			return
		end
		transition("Reload", s.ammo == 0 and g.Empty or g.Reload, function()
			local transfer = math.min(g.Magazine - s.ammo, s.reserve)
			s.ammo += transfer
			s.reserve -= transfer
		end)
		return
	end
	if not vector(a) then
		return
	end
	local dir = a.Unit
	if action == "Dash" then
		if now < s.impulseUntil or not Dash.begin(s.dash, now, s.weapon == "Knife" and not s.stance) then
			return
		end
		stop(p, s, now)
		s.wallUntil = 0
		local dx, dz = Dash.horizontal(dir.X, dir.Z, r.CFrame.LookVector.X, r.CFrame.LookVector.Z)
		s.dashDirection = Vector3.new(dx, 0, dz)
		s.dashDistance = 0
		s.dashRoot = r
		if r:CanSetNetworkOwnership() then
			r:SetNetworkOwner(nil)
		end
		p:SetAttribute("DashStart", workspace:GetServerTimeNow())
		p:SetAttribute("DashStatus", "DASHING")
		local selected = s.cosmetics and s.cosmetics.equipped or Catalog.Defaults
		remote:FireAllClients("CosmeticFX", r.Position, selected.Dash)
		moveDash(p, s, r, c, Dash.TapDistance)
		return
	end
	if action == "WallJump" and s.wallNormal and now - s.lastWall < 0.16 and not s.jumped then
		s.jumped = true
		s.wallUntil = 0
		pose(p, "WallJump", 0.08, 0.32)
		r.AssemblyLinearVelocity = s.wallNormal * 26 + Vector3.yAxis * 32
		return
	end
	if action == "Wall" then
		s.wallUntil = now + 0.3
		return
	end
	if action == "Shoot" and s.weapon == "Gun" and not s.stance then
		if s.sprint then
			stop(p, s, now)
		end
		if now < s.readyAt or s.ammo <= 0 or now < (s.cd.Fire or 0) - (g.Auto and 0.012 or 0) then
			return
		end
		s.cd.Fire = math.max(now - (g.Auto and 0.012 or 0), s.cd.Fire or 0) + 60 / g.RPM
		s.ammo -= 1
		p:SetAttribute("Ammo", s.ammo)
		local spread = s.aim and now >= s.aim and g.Aim or g.Hip
		if p:GetAttribute("CarryingUntil") or (p:GetAttribute("TrickUntil") or 0) > workspace:GetServerTimeNow() then
			spread *= 1.6
		end
		local frame = CFrame.lookAt(Vector3.zero, dir)
		local bloom = math.max(0, (s.bloom or 0) - (now - (s.lastShot or 0)) / g.Recovery * 4)
		s.bloom = math.min(4, bloom + 1)
		s.lastShot = now
		local connected, headshot = false, false
		local origin = r.Position + Vector3.new(0, 1.5, 0)
		local rays = {}
		s.trickShot = (p:GetAttribute("TrickUntil") or 0) > workspace:GetServerTimeNow()
		for i = 1, g.Pellets or 1 do
			local yaw = (math.random() - 0.5) * (spread * 2 + bloom * g.Horizontal)
			local pitch = (math.random() - 0.5) * spread * 2 + bloom * g.Vertical * 0.18
			local ray = (frame * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)).LookVector
			local v, hit = target(p, ray, math.max(85, g.Range * 2))
			if v then
				local accepted = damage(p, v, A.hit(g, hit.Distance, hit.Instance.Name))
				connected = accepted or connected
				headshot = headshot or (accepted and hit.Instance.Name == "Head")
			end
			table.insert(
				rays,
				{ position = hit and hit.Position or origin + ray * math.max(85, g.Range * 2), hit = hit ~= nil }
			)
		end
		s.trickShot = nil
		if mode.Training then
			s.shots = (s.shots or 0) + 1
			s.hits = (s.hits or 0) + (connected and 1 or 0)
			p:SetAttribute("Accuracy", math.round(s.hits * 100 / s.shots))
		end
		remote:FireClient(p, "Kick", g.Vertical, g.Horizontal)
		if connected then
			remote:FireClient(p, "HitConfirm", headshot)
		end
		remote:FireAllClients("Shot", origin, rays)
		return
	end
	if action == "Melee" and (s.stance or s.weapon == "Knife") and type(b) == "table" then
		local id = Moves.select(not s.stance, b.axis, b.secondary == true, h.FloorMaterial == Enum.Material.Air)
		local m = s.stance and Powers.move(s.power, Moves.List[id], s.lastMove, id, now - (s.moveAt or 0))
			or Moves.List[id]
		if not cooldown(s, "Melee", m.Startup + m.Window + m.Recovery) then
			return
		end
		stop(p, s, now)
		pose(p, id, m.Startup, m.Startup + m.Window + m.Recovery)
		p:SetAttribute("Action", id)
		s.lastMove = id
		s.moveAt = now
		beginStrike(p, s, c, m.Side, m.Startup, true, function()
			s.recoveryUntil = os.clock() + m.Window + m.Recovery
			p:SetAttribute("Action", "")
			local deadline = os.clock() + m.Window
			repeat
				if p.Character ~= c or not ready(p) then
					return
				end
				local v = target(p, dir, m.Range)
				if v then
					local landed =
						damage(p, v, m.Damage, m.Side, dir * m.Push + Vector3.yAxis * (id == "Uppercut" and 24 or 3))
					if landed and s.stance then
						local _, vr = body(v)
						if vr then
							s.echo = { pos = vr.Position, time = os.clock() }
						end
						if s.energyMove ~= id and now - (s.energyAt or 0) >= 0.45 then
							s.energy = math.min(4, (s.energy or 0) + 1)
							s.energyMove = id
							s.energyAt = now
						end
					end
					remote:FireAllClients("Impact", r.Position + dir * 4, m.Side)
					break
				end
				Run.Heartbeat:Wait()
			until os.clock() > deadline
		end)
		return
	end
	if action == "Power" then
		if b ~= "Z" and b ~= "X" and b ~= "V" then
			return
		end
		local definition = Powers.Definitions[s.power]
		local ability = definition and definition[b]
		if not ability then
			return
		end
		local detonate = ability.Kind == "Charge" and s.charge and s.charge.expires > now
		if not detonate and not cooldown(s, s.power .. b, Powers.Cooldowns[b]) then
			return
		end
		stop(p, s, now)
		p:SetAttribute(b .. "Until", workspace:GetServerTimeNow() + math.max(0, (s.cd[s.power .. b] or 0) - now))
		pose(p, s.power .. b, ability.Startup, ability.Startup + 0.22)
		beginStrike(p, s, c, ability.Guard, ability.Startup, false, function()
			s.recoveryUntil = os.clock() + 0.22
			powerRuntime.cast(p, b, dir, ability)
		end)
	end
end)
revival = Revival(Players, Run, function()
	return active and mode.Wins ~= nil
end, function(p)
	return participants[p] == true
end, function(a, v, pos)
	recordKill(a, v, pos)
end, function(p)
	local s = state(p)
	if s.dash and s.dash.started then
		endDash(p, s)
	end
	s.slide = nil
	s.wallUntil = 0
	s.carryUntil = 0
	s.pending = nil
	p:SetAttribute("Action", "")
	p:SetAttribute("TrickUntil", nil)
	s.wallStart = nil
	s.wallNormal = nil
	s.strike = nil
	s.recoveryUntil = math.max(s.recoveryUntil or 0, os.clock() + 0.2)
	stop(p, s, os.clock())
	setGuard(p, s, nil)
	p:SetAttribute("Sliding", false)
	p:SetAttribute("WallSide", 0)
end, function()
	return Config.CaptureEnabled ~= false and not (reservedMatch and reservedMatch.mode == "Ranked")
end)
Run.Heartbeat:Connect(function(dt)
	for p in pairs(participants) do
		local s = state(p)
		local h, r, c = body(p)
		local now = os.clock()
		if reservedMatch and reservedMatch.mode == "Ranked" and now >= (s.nextIdleSample or 0) then
			s.nextIdleSample = now + 1
			if
				not active
				or not h
				or p:GetAttribute("DownedUntil")
				or not s.idlePosition
				or (r.Position - s.idlePosition).Magnitude > 1
				or (s.lastShot or 0) > now - 2
				or s.guard ~= s.idleGuard
				or s.strike
			then
				s.idleSince = now
				if p:GetAttribute("RankedIdle") then
					p:SetAttribute("RankedIdle", false)
				end
			elseif now - (s.idleSince or now) >= 40 and not p:GetAttribute("RankedIdle") then
				p:SetAttribute("RankedIdle", true)
				remote:FireClient(p, "Notice", "Ranked inactivity detected")
			end
			if p:GetAttribute("RankedIdle") and active and h and not p:GetAttribute("DownedUntil") then
				s.warnedIdleSeconds = (s.warnedIdleSeconds or 0) + 1
				if s.warnedIdleSeconds >= 30 then
					conduct[tostring(p.UserId)] = "Idle"
				end
			end
			s.idlePosition = r and r.Position
			s.idleGuard = s.guard
		end
		if h then
			if s.power == "Glitch" and now >= (s.nextHistory or 0) then
				s.nextHistory = now + 0.1
				s.history = s.history or {}
				table.insert(s.history, { time = now, pos = r.Position })
				while #s.history > 1 and now - s.history[2].time >= 2 do
					table.remove(s.history, 1)
				end
			end
			if now - (s.energyAt or 0) > 3 then
				s.energy = math.max(0, (s.energy or 0) - dt)
			end
			p:SetAttribute("Energy", math.floor(s.energy or 0))
		end
		if h and s.impulseUntil and s.impulseUntil > 0 and now >= s.impulseUntil then
			s.impulseUntil = 0
			if r:CanSetNetworkOwnership() then
				r:SetNetworkOwnershipAuto()
			end
		end
		if h and s.brokenUntil and s.brokenUntil > 0 and now >= s.brokenUntil then
			s.brokenUntil = 0
			guardMeter(p, s, 35)
		end
		if h and s.lastBlock and now - s.lastBlock >= 2 and s.guardMeter < 100 then
			guardMeter(p, s, s.guardMeter + 24 * dt)
		end
		if h and h.FloorMaterial ~= Enum.Material.Air then
			s.trickUsed = nil
			p:SetAttribute("TrickUntil", nil)
			s.wallStart = nil
			s.jumped = false
			s.wallNormal = nil
		end
		if s.dash and s.dash.started then
			if not active or not h or r ~= s.dashRoot or now < s.impulseUntil then
				endDash(p, s)
			else
				local elapsed = now - s.dash.started
				local remaining = Dash.distance(elapsed) - s.dashDistance
				if remaining > 0 then
					moveDash(p, s, r, c, remaining)
				end
				if s.dash.started and elapsed >= Dash.MaxHold then
					endDash(p, s)
				end
			end
		elseif s.dash then
			local label = Dash.label(s.dash, now)
			if label ~= s.dashLabel then
				s.dashLabel = label
				p:SetAttribute("DashStatus", label)
			end
		end
		local gear = s.weapon == "Gun" and not s.stance and s.stats or A.Knife
		if h then
			h.WalkSpeed = not active and 0
				or p:GetAttribute("DownedUntil") and (p:GetAttribute("CapturedBy") and 0 or 4)
				or p:GetAttribute("CarryingUntil") and 8
				or s.guard and 9
				or A.speed(gear, s.sprint, s.aim)
			if p:GetAttribute("DownedUntil") then
				h.Jump = false
			end
			local slideSpeed = 0
			if s.slide then
				local elapsed = now - s.slide.start
				local slide = s.slide
				if
					not active
					or elapsed >= Movement.Duration
					or now < s.impulseUntil
					or h.FloorMaterial == Enum.Material.Air
					or workspace:Raycast(r.Position, slide.direction * 2.1, params(c))
				then
					s.slide = nil
					p:SetAttribute("Sliding", false)
				else
					slideSpeed = Movement.slideSpeed(slide.sprint, elapsed)
					r.AssemblyLinearVelocity = slide.direction * slideSpeed + Vector3.yAxis * r.AssemblyLinearVelocity.Y
				end
			end
			-- Budget horizontal distance over time, allowing packet bursts and server impulses.
			if not active or not s.anchor or now < s.impulseUntil or s.dash.started or p:GetAttribute("CapturedBy") then
				s.anchor = r.CFrame
				s.distanceBudget = 12
			elseif r.Position and s.anchor.Position then
				local delta = (r.Position - s.anchor.Position) * Vector3.new(1, 0, 1)
				local allowed = math.max(
					h.WalkSpeed,
					slideSpeed,
					now < (s.carryUntil or 0) and s.carrySpeed or 0,
					s.wallNormal and now - s.lastWall < 0.35 and 32 or 0
				)
				s.distanceBudget = math.min(14, s.distanceBudget + allowed * dt * 1.18)
				if delta.Magnitude > s.distanceBudget then
					r.CFrame = s.anchor
					r.AssemblyLinearVelocity = Vector3.zero
				else
					s.distanceBudget -= delta.Magnitude
					s.anchor = r.CFrame
				end
			end
		end
		local wallSide = 0
		if
			active
			and h
			and not s.pending
			and not s.strike
			and now >= math.max(s.brokenUntil, s.impulseUntil)
			and (s.wallUntil or 0) > os.clock()
			and not s.dash.started
			and not s.guard
			and h.FloorMaterial == Enum.Material.Air
		then
			local ray = params(c)
			local hit = workspace:Raycast(r.Position, r.CFrame.RightVector * 3.5, ray)
				or workspace:Raycast(r.Position, -r.CFrame.RightVector * 3.5, ray)
			if hit and hit.Instance:GetAttribute("WallRunnable") then
				local forward = r.CFrame.LookVector
				local tangent = forward - hit.Normal * forward:Dot(hit.Normal)
				s.wallStart = s.wallStart or now
				if not s.jumped and now - s.wallStart < 1.25 and tangent.Magnitude > 0.1 then
					wallSide = hit.Normal:Dot(r.CFrame.RightVector) < 0 and 1 or -1
					s.wallNormal = hit.Normal
					s.lastWall = now
					r.AssemblyLinearVelocity = tangent.Unit * (30 - gear.Weight * 0.7) + Vector3.new(0, 2, 0)
				end
			end
		end
		if s.visualWall ~= wallSide then
			s.visualWall = wallSide
			p:SetAttribute("WallSide", wallSide)
		end
	end
end)
Players.PlayerRemoving:Connect(function(p)
	if reservedRoster and participants[p] then
		reconnectSlots[p.UserId] = {
			index = table.find(reservedRoster, p),
			team = p.Team,
			state = states[p],
			expires = os.clock() + (states[p].reconnectBudget or 120),
		}
	end
	cancelQueue(p)
	local members = table.clone((Parties.members(partyState, p)))
	Parties.leave(partyState, p)
	for _, member in members do
		if member ~= p then
			partyStatus(member)
		end
	end
	states[p] = nil
	queue[p] = nil
	participants[p] = nil
end)
status("Waiting for players")
local function train(p)
	p:SetAttribute("InTraining", true)
	p:SetAttribute("InLobby", false)
	participants = { [p] = true }
	spawn(p, blue, 1)
	local _, _, character = body(p)
	if not character then
		participants = {}
		if lobbyEnabled and p.Parent == Players then
			sendToLobby(p)
		end
		return
	end
	local archivable = character.Archivable
	character.Archivable = true
	local template = character:Clone()
	character.Archivable = archivable
	for _, child in template:GetDescendants() do
		if
			child:IsA("ForceField")
			or child.Name == "DeadshiftGear"
			or child:IsA("LuaSourceContainer")
			or child:IsA("Tool")
		then
			child:Destroy()
		end
	end
	local marker = arena.Spawns:FindFirstChild("Red1")
	active = true
	status("Training | Practice against the dummy")
	local nextHit = 0
	local cycle = 0
	while p.Parent == Players and p:GetAttribute("InTraining") do
		if not body(p) then
			spawn(p, blue, 1)
		end
		if not trainingDummy or not body(trainingDummy) then
			if trainingDummy then
				states[trainingDummy] = nil
				trainingDummy:Destroy()
			end
			trainingDummy = template:Clone()
			trainingDummy.Name = "Training Dummy"
			trainingDummy:PivotTo(marker.CFrame * CFrame.new(0, 3, 0))
			trainingDummy.Parent = arena
			local _, dummyRoot = body(trainingDummy)
			if dummyRoot and dummyRoot:CanSetNetworkOwnership() then
				dummyRoot:SetNetworkOwner(nil)
			end
		end
		local s = state(p)
		local dummy, origin = body(trainingDummy)
		local _, targetRoot = body(p)
		if dummy and s.drill == 1 then
			dummy:MoveTo(marker.Position + Vector3.xAxis * math.sin(os.clock() * 1.3) * 13)
		elseif dummy and s.drill == 2 and targetRoot and os.clock() >= nextHit then
			local delta = targetRoot.Position - origin.Position
			if delta.Magnitude < 8 then
				cycle = cycle % 4 + 1
				local side = ({ "Left", "High", "Right", "Low" })[cycle]
				nextHit = os.clock() + 2
				remote:FireClient(p, "Notice", "Incoming " .. side)
				local trainer = trainingDummy
				task.delay(0.5, function()
					if
						not ready(p)
						or s.drill ~= 2
						or trainer ~= trainingDummy
						or not body(trainer)
						or targetRoot.Parent ~= p.Character
					then
						return
					end
					local offset = origin.Position - targetRoot.Position
					if offset.Magnitude > 8 or offset.Magnitude < 0.01 then
						return
					end
					local hit = workspace:Raycast(origin.Position, -offset, params(trainer))
					if hit and hit.Instance:IsDescendantOf(p.Character) then
						damage(trainer, p, 6, side)
					end
				end)
			end
		end
		task.wait(0.25)
	end
	active = false
	if trainingDummy then
		states[trainingDummy] = nil
		trainingDummy:Destroy()
		trainingDummy = nil
	end
	template:Destroy()
	participants = {}
	if lobbyEnabled and p.Parent == Players then
		sendToLobby(p)
		local h = body(p)
		if h then
			h.WalkSpeed = 16
		else
			pcall(function()
				p:LoadCharacterAsync()
			end)
			sendToLobby(p)
		end
	end
end

if transportRole == "Match" then
	local arrivals = {}
	local function admit(player)
		local id, match = transport.admit(player)
		if not id or (reservedId and id ~= reservedId) or (match.mode == "Ranked" and not Competitive.active()) then
			if not transport.returnLobby({ player }) then
				player:Kick("Reservation unavailable. Rejoin the lobby.")
			end
			return
		end
		reservedId, reservedMatch = id, match
		arrivals[player.UserId] = player
		if matchRunning then
			local slot = reconnectSlots[player.UserId]
			if not reservedRoster or not slot or os.clock() > slot.expires then
				transport.returnLobby({ player })
				return
			end
			reconnectSlots[player.UserId] = nil
			reservedRoster[slot.index] = player
			states[player] = slot.state
			slot.state.reconnectBudget = math.max(0, slot.expires - os.clock())
			player:SetAttribute("Power", slot.state.power)
			player:SetAttribute("Locked", slot.state.locked == true)
			participants[player] = true
			player.Team = slot.team
			player.Neutral = false
			player:SetAttribute("InLobby", false)
			player:SetAttribute("SpectateAllowed", true)
			player:SetAttribute("Eliminations", freeScores[tostring(player.UserId)] or 0)
			remote:FireClient(
				player,
				"Notice",
				(mode.Target or mode.Payload) and "Reconnected • waiting to respawn"
					or "Reconnected • deploying at the next round"
			)
		end
	end
	Players.PlayerAdded:Connect(admit)
	for _, p in Players:GetPlayers() do
		task.spawn(admit, p)
	end
	local deadline = os.clock() + 90
	while os.clock() < deadline do
		if reservedMatch then
			local ordered = {}
			for _, member in ipairs(reservedMatch.roster) do
				local p = arrivals[member.user]
				if p and p.Parent == Players then
					table.insert(ordered, p)
				end
			end
			local nextMode = Config.Modes[reservedMatch.mode == "Ranked" and "TeamElimination" or reservedMatch.mode]
			if nextMode and #ordered == #reservedMatch.roster and transport.claim(reservedId) then
				loadArena(nextMode)
				local renewing = true
				task.spawn(function()
					while renewing do
						task.wait(45)
						if renewing and not transport.claim(reservedId) then
							warn("Reserved roster lease renewal unavailable")
						end
					end
				end)
				runMatch(ordered)
				renewing = false
				return
			end
		end
		status("Waiting for reserved players")
		task.wait(1)
	end
	if reservedId then
		transport.finish(reservedId)
	end
	transport.returnLobby(Players:GetPlayers())
	return
end

if lobbyEnabled then
	root:SetAttribute("DistributedQueue", transportRole == "Lobby")
	root:SetAttribute("RankedQueue", transportRole == "Lobby" and Competitive.active())
	lobbySpawn, signs = Lobby.build(workspace, Config.Modes, function(p, id)
		if participants[p] or not p:GetAttribute("InLobby") then
			return
		end
		if id == "Locker" then
			remote:FireClient(p, "OpenCosmetics", "Locker")
		elseif id == "Shop" then
			remote:FireClient(p, "OpenCosmetics", "Shop")
		elseif Config.Modes[id] then
			local members = Parties.members(partyState, p)
			local requested = Config.Modes[id]
			if members[1] ~= p then
				remote:FireClient(p, "Notice", "Party leader controls the queue")
				return
			end
			if #members > (requested.Training and 1 or requested.Solo and 1 or requested.PerTeam) then
				remote:FireClient(p, "Notice", "Party is too large for this mode")
				return
			end
			for _, member in members do
				if member.Parent ~= Players or not member:GetAttribute("InLobby") or participants[member] then
					return
				end
			end
			local newMode = queue[p] ~= id and id or nil
			if transportRole == "Lobby" and not requested.Training then
				if queue[p] then
					if not transport.cancel(p) then
						return
					end
					for _, member in members do
						queue[member] = nil
						member:SetAttribute("QueuedMode", nil)
					end
				end
				if newMode and not transport.join(members, id) then
					remote:FireClient(p, "Notice", "Queue unavailable or already joined")
					return
				end
			elseif transportRole == "Lobby" and queue[p] and not transport.cancel(p) then
				return
			end
			for _, member in members do
				member:SetAttribute("AwaitRematch", false)
				queue[member] = newMode
				member:SetAttribute("QueuedMode", newMode)
			end
		end
	end)
	local arriveParty = transportRole == "Lobby"
		and require(root.RemoteParty)(remote, partyEligible, function(leader, p)
			if
				Parties.invite(partyState, leader, p, os.clock())
				and Parties.accept(partyState, p, os.clock(), partyEligible)
			then
				partyStatus(p)
				return true
			end
			return false
		end, releaseConfig.QueueNamespace)
	local function join(p)
		p.CharacterAdded:Connect(function()
			if not participants[p] then
				sendToLobby(p)
			end
		end)
		if p.Character then
			sendToLobby(p)
		else
			p:SetAttribute("LobbyRespawning", true)
			pcall(function()
				p:LoadCharacterAsync()
			end)
			p:SetAttribute("LobbyRespawning", false)
		end
		if arriveParty then
			arriveParty(p)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	task.spawn(function()
		while true do
			if transportRole == "Lobby" then
				local modes = {}
				for name, data in pairs(Config.Modes) do
					if not data.Training then
						modes[name] = data.PerTeam
					end
				end
				if Competitive.active() then
					modes.Ranked = 4
				end
				transport.poll(modes)
				for p, id in pairs(queue) do
					if id ~= "Training" and not p:GetAttribute("QueuedMode") then
						queue[p] = nil
					end
				end
			end
			Lobby.refresh(signs, queue)
			for _, p in Players:GetPlayers() do
				if not participants[p] and not body(p) and not p:GetAttribute("LobbyRespawning") then
					p:SetAttribute("LobbyRespawning", true)
					task.spawn(function()
						pcall(function()
							p:LoadCharacterAsync()
						end)
						p:SetAttribute("LobbyRespawning", false)
					end)
				end
			end
			task.wait(1)
		end
	end)
	while true do
		local byMode = {}
		for p, id in pairs(queue) do
			if transportRole == "Lobby" and id ~= "Training" then
				continue
			end
			if p.Parent == Players and not p:GetAttribute("LobbyRespawning") and body(p) then
				byMode[id] = byMode[id] or {}
				table.insert(byMode[id], p)
			end
		end
		for _, id in Lobby.Order do
			local candidates = byMode[id]
			local nextMode = Config.Modes[id]
			if not candidates then
				continue
			end
			table.sort(candidates, function(a, b)
				return a.UserId < b.UserId
			end)
			local required = nextMode.Training and 1 or nextMode.PerTeam * 2
			if #candidates >= required then
				if not nextMode.Training then
					candidates = Parties.pick(partyState, candidates, nextMode.PerTeam)
					if not candidates then
						continue
					end
				end
				loadArena(nextMode)
				if nextMode.Training then
					local trainee = candidates[1]
					queue[trainee] = nil
					trainee:SetAttribute("QueuedMode", nil)
					train(trainee)
					status("Lobby")
				else
					runMatch(candidates)
				end
				break
			end
		end
		task.wait(1)
	end
end

if mode.Training then
	while true do
		status("Waiting for a trainee")
		local p = Players:GetPlayers()[1]
		if p then
			train(p)
		end
		task.wait(1)
	end
end

while true do
	if not matchRunning and #roster() >= mode.PerTeam * 2 then
		task.spawn(runMatch)
	else
		if not matchRunning then
			status("Waiting: " .. #roster() .. "/" .. mode.PerTeam * 2)
		end
	end
	task.wait(1)
end
]====]
local moduleCombatMechanicsUI = Instance.new("ModuleScript")
moduleCombatMechanicsUI.Name = "CombatMechanicsUI"
moduleCombatMechanicsUI.Source = [====[
-- Native ProximityPrompts supply PC E-hold and touch-hold revival controls.
return function(gui, remote, p)
	local UIS = game:GetService("UserInputService")
	local CAS = game:GetService("ContextActionService")
	local Run = game:GetService("RunService")
	local config = require(game.ReplicatedStorage.CombatAlpha.Config)
	local label = Instance.new("TextLabel")
	label.Name = "CombatInteraction"
	label.Size = UDim2.new(0.64, 0, 0, 60)
	label.Position = UDim2.new(0.18, 0, 0.72, 0)
	label.BackgroundColor3 = Color3.fromRGB(20, 24, 31)
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.fromRGB(110, 225, 235)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.TextWrapped = true
	label.Parent = gui
	local function capture(_, input)
		if input == Enum.UserInputState.Begin and not UIS:GetFocusedTextBox() then
			remote:FireServer(
				p:GetAttribute("CapturedBy") and "EscapeCapture"
					or p:GetAttribute("CarryingUntil") and "ReleaseCapture"
					or "Capture"
			)
		end
		return Enum.ContextActionResult.Sink
	end
	CAS:BindAction("CaptureOrEscape", capture, true, Enum.KeyCode[config.CaptureKey or "J"])
	CAS:SetTitle("CaptureOrEscape", "Capture / Release")
	CAS:SetPosition("CaptureOrEscape", UDim2.new(1, -220, 1, -210))
	CAS:BindAction("RequestRevival", function(_, input)
		if input == Enum.UserInputState.Begin then
			remote:FireServer("RequestHelp")
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode[config.HelpKey or "K"])
	CAS:SetTitle("RequestRevival", "Need revival")
	CAS:SetPosition("RequestRevival", UDim2.new(1, -290, 1, -270))
	local function trick()
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if
			h
			and h.FloorMaterial == Enum.Material.Air
			and not UIS:IsKeyDown(Enum.KeyCode.F)
			and (not p:GetAttribute("Guard") or p:GetAttribute("Guard") == "")
		then
			remote:FireServer("TrickShot")
		end
	end
	UIS.InputBegan:Connect(function(input, processed)
		if not processed and not UIS:GetFocusedTextBox() and input.KeyCode == Enum.KeyCode.S then
			trick()
		end
	end)
	CAS:BindAction("AerialTrick", function(_, input)
		if input == Enum.UserInputState.Begin then
			trick()
		end
		return Enum.ContextActionResult.Sink
	end, true)
	CAS:SetTitle("AerialTrick", "Aerial pose")
	CAS:SetPosition("AerialTrick", UDim2.new(1, -290, 1, -150))
	local second = Instance.new("TextButton")
	second.Name = "SecondChance"
	second.Size = UDim2.new(0.6, 0, 0, 46)
	second.Position = UDim2.new(0.2, 0, 0.81, 0)
	second.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
	second.TextColor3 = Color3.new(1, 1, 1)
	second.Text = "Second Chance • proposed 15 Robux • payments unavailable"
	second.TextWrapped = true
	second.Parent = gui
	second.Activated:Connect(function()
		remote:FireServer("SecondChance")
	end)
	remote.OnClientEvent:Connect(function(kind, who)
		if kind ~= "ReviveHelp" or typeof(who) ~= "Instance" or not who:IsA("Player") then
			return
		end
		local char = who.Character
		local head = char and char:FindFirstChild("Head")
		if not head then
			return
		end
		local marker = Instance.new("BillboardGui")
		marker.Adornee = head
		marker.Size = UDim2.fromOffset(160, 40)
		marker.StudsOffset = Vector3.new(0, 3, 0)
		marker.MaxDistance = 120
		marker.AlwaysOnTop = true
		marker.Parent = gui
		local text = Instance.new("TextLabel", marker)
		text.Size = UDim2.fromScale(1, 1)
		text.Text = "ALLY NEEDS REVIVAL"
		text.TextScaled = true
		text.TextColor3 = Color3.fromRGB(100, 230, 230)
		text.BackgroundTransparency = 0.4
		game:GetService("Debris"):AddItem(marker, 3)
	end)
	Run.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local down = p:GetAttribute("DownedUntil")
		local revive = p:GetAttribute("RevivingUntil")
		local held = p:GetAttribute("CarryingUntil")
		local captured = p:GetAttribute("CapturedBy")
		local helpButton = CAS:GetButton("RequestRevival")
		if helpButton then
			helpButton.Visible = down ~= nil
		end
		local captureButton = CAS:GetButton("CaptureOrEscape")
		if captureButton then
			captureButton.Visible = not p:GetAttribute("InLobby")
				and (captured ~= nil or held ~= nil or p:GetAttribute("Weapon") == "Gun")
		end
		local trickButton = CAS:GetButton("AerialTrick")
		if trickButton then
			trickButton.Visible = not p:GetAttribute("InLobby") and not down and p:GetAttribute("Weapon") == "Gun"
		end
		label.Visible = down ~= nil or revive ~= nil or held ~= nil
		if captured then
			label.Text = "CAPTURED • press J / Escape three times to break free"
		elseif down then
			label.Text = string.format(
				"DOWNED • %.1fs • ally hold E to revive%s",
				math.max(0, down - now),
				p:GetAttribute("RevivedThisRound") and " • revival already used" or ""
			)
		elseif revive then
			label.Text = string.format(
				"REVIVING • %d%% • hold E / touch",
				math.clamp((3 - (revive - now)) / 3 * 100, 0, 100)
			)
		elseif held then
			label.Text =
				string.format("CAPTURING • %.1fs • J / Release • reduced accuracy", math.max(0, held - now))
		end
		CAS:SetTitle("CaptureOrEscape", captured and "Escape" or held and "Release" or "Capture")
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		second.Visible = p:GetAttribute("SecondChanceMode") == true and h ~= nil and h.Health <= 0
	end)
end
]====]
moduleCombatMechanicsUI.Parent = root
local moduleCompetitive = Instance.new("ModuleScript")
moduleCompetitive.Name = "Competitive"
moduleCompetitive.Source = [====[
local Ranked = require(script.Parent.Ranked)
local Config = require(script.Parent.ReleaseConfig)
local Season = require(script.Parent.Season)
local Data = game:GetService("DataStoreService")
local profiles = Data:GetDataStore("DeadshiftRankedProfiles_v1")
local rewardLedger = Data:GetDataStore("DeadshiftSeasonRewardEligibility_v1")
local board
local Competitive = {}
function Competitive.season()
	return Season.id(Config.SeasonStart, os.time())
end
function Competitive.active()
	return Ranked.Enabled and Competitive.season() ~= nil
end
local function key(user, season)
	return season .. ":" .. user
end
function Competitive.load(user, season)
	local ok, value = pcall(function()
		return profiles:GetAsync(key(user, season))
	end)
	if
		not ok or (value ~= nil and (type(value) ~= "table" or value.season ~= season or type(value.mmr) ~= "number"))
	then
		return nil
	end
	if value then
		return value
	end
	local fresh = Ranked.profile(season)
	local previous = Season.id(Config.SeasonStart, os.time() - Season.Duration)
	if previous and season == Competitive.season() then
		local loaded, prior = pcall(profiles.GetAsync, profiles, key(user, previous))
		if not loaded then
			return nil
		end
		if prior then
			if type(prior) ~= "table" or prior.season ~= previous or type(prior.mmr) ~= "number" then
				return nil
			end
			fresh.mmr = math.round((fresh.mmr + prior.mmr) / 2)
			fresh.rp = fresh.mmr
			fresh.peak = 0
		end
	end
	local saved, profile = pcall(function()
		return profiles:UpdateAsync(key(user, season), function(old)
			return old or fresh
		end)
	end)
	return saved and profile or nil
end
function Competitive.reward(user)
	if not Competitive.active() then
		return nil
	end
	local ok, earned = pcall(rewardLedger.GetAsync, rewardLedger, tostring(user))
	if ok and earned and earned ~= Competitive.season() then
		return earned
	end
	local previous = Season.id(Config.SeasonStart, os.time() - Season.Duration)
	if not previous then
		return nil
	end
	local read, profile = pcall(profiles.GetAsync, profiles, key(user, previous))
	if read and profile and profile.played >= Ranked.LeaderboardMinimum and profile.peak >= 900 then
		return previous
	end
	return nil
end
local function deliver(id, payload)
	local assignment, winner = payload.assignment, payload.winner
	local season = assignment.season
	if winner ~= "Blue" and winner ~= "Red" then
		return
	end
	local members, totals, counts = {}, { 0, 0 }, { 0, 0 }
	for _, member in ipairs(assignment.roster) do
		table.insert(members, member.user)
		totals[member.side] += member.rating
		counts[member.side] += 1
	end
	if counts[1] ~= 4 or counts[2] ~= 4 then
		return
	end
	local complete = true
	local winnerSide = winner == "Blue" and 1 or 2
	local leaderboard = Data:GetOrderedDataStore("DeadshiftRP_" .. season)
	for _, member in ipairs(assignment.roster) do
		local opposite = 3 - member.side
		local result = {
			id = id,
			queue = "TeamElimination",
			conduct = payload.conduct and payload.conduct[tostring(member.user)],
			ended = payload.ended,
			season = season,
			valid = true,
			members = members,
			score = member.side == winnerSide and 1 or 0,
			opponent = totals[opposite] / counts[opposite],
		}
		local ok, value = pcall(function()
			return profiles:UpdateAsync(key(member.user, season), function(old)
				local profile = old or Ranked.profile(season)
				if profile.processed and profile.processed[id] then
					return profile
				end
				return (Ranked.apply(profile, result, member.user))
			end)
		end)
		if not ok or not value then
			complete = false
		elseif value.played >= Ranked.LeaderboardMinimum then
			if value.peak >= 900 then
				local recorded = pcall(function()
					rewardLedger:UpdateAsync(tostring(member.user), function(old)
						return old or season
					end)
				end)
				complete = complete and recorded
			end
			local published = pcall(function()
				leaderboard:SetAsync(tostring(member.user), value.rp)
			end)
			if published then
				-- Detect an older worker publishing after a newer rating. Keep the durable job until repaired.
				local checked, latest = pcall(function()
					return profiles:UpdateAsync(key(member.user, season), function(current)
						return current
					end)
				end)
				published = checked and latest and latest.played == value.played
			end
			complete = complete and published
		end
	end
	return complete
end
local results =
	require(script.Parent.PendingDelivery)(Data:GetDataStore("DeadshiftRankedDelivery_v1"), "rank:", deliver)
if Ranked.Enabled then
	results.start()
end
function Competitive.record(id, assignment, winner, conduct)
	if
		not Competitive.active()
		or (assignment.season ~= Competitive.season() and assignment.season ~= Season.id(
			Config.SeasonStart,
			os.time() - Season.Duration
		))
		or (winner ~= "Blue" and winner ~= "Red")
	then
		return
	end
	local payload = {
		ended = os.time(),
		conduct = conduct,
		assignment = { season = assignment.season, roster = assignment.roster },
		winner = winner,
	}
	for attempt = 1, 3 do
		if results.submit(id, payload) then
			task.defer(results.retry, "rank:" .. id)
			return true
		end
		task.wait(attempt)
	end
	warn("Ranked result could not be journaled", id)
	return false
end

function Competitive.top()
	if not Competitive.active() then
		return {}
	end
	local season = Competitive.season()
	local now = os.clock()
	if board and board.season == season and now - board.time < 60 then
		return board.rows
	end
	local ok, value = pcall(function()
		return Data:GetOrderedDataStore("DeadshiftRP_" .. season):GetSortedAsync(false, 100):GetCurrentPage()
	end)
	if not ok then
		return {}
	end
	board = { season = season, time = now, rows = value }
	return value
end
return Competitive
]====]
moduleCompetitive.Parent = root
local moduleConfig = Instance.new("ModuleScript")
moduleConfig.Name = "Config"
moduleConfig.Source = [====[
local Config = {
	FeintKey = "H",
	CaptureKey = "J",
	HelpKey = "K",
	CaptureEnabled = true, -- casual only; requires Studio balancing
	SecondChance = { Enabled = false, StudioPreview = false, ProductId = 0, ProposedRobux = 15 },
	Mode = "Lobby", -- Lobby, Duel, Duos, TeamElimination, Training
	Modes = {
		CasualSecondChance = {
			PerTeam = 4,
			Map = "Industrial District",
			Wins = 5,
			RoundSeconds = 60,
			SecondChance = true,
		},
		BombDefusal = { PerTeam = 4, Map = "Bunker", Wins = 5, RoundSeconds = 90, Bomb = true },
		PayloadEscort = { PerTeam = 4, Map = "Dead City", RoundSeconds = 300, Payload = true },
		TeamDeathmatch = { PerTeam = 4, Map = "Industrial District", Target = 40, RoundSeconds = 360 },
		KillConfirmed = { PerTeam = 4, Map = "Industrial District", Target = 30, RoundSeconds = 360, Tags = true },
		FreeForAll = { PerTeam = 4, Map = "Industrial District", Target = 30, RoundSeconds = 360, Solo = true },
		Training = { Training = true, Map = "Warehouse" },
		Duel = { PerTeam = 1, Map = "Warehouse", Wins = 5, RoundSeconds = 60 },
		Duos = { PerTeam = 2, Map = "Warehouse", Wins = 5, RoundSeconds = 75 },
		TeamElimination = { PerTeam = 4, Map = "Industrial District", Wins = 5, RoundSeconds = 60 },
	},
	Powers = {
		Vector = {
			Z = { Damage = 8, Cooldown = 8, Range = 18, Startup = 0.22, Guard = "High" },
			X = { Damage = 0, Cooldown = 12, Range = 32, Startup = 0.28, Guard = "High" },
			V = { Damage = 10, Cooldown = 18, Range = 18, Startup = 0.24, Guard = "Right" },
		},
	},
	PowerRoster = { "Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance" },
}

for _, name in { "TeamElimination", "TeamDeathmatch", "KillConfirmed", "BombDefusal", "PayloadEscort", "FreeForAll" } do
	local variant = table.clone(Config.Modes[name])
	variant.PerTeam = 6
	Config.Modes[name .. "12"] = variant
end
return Config
]====]
moduleConfig.Parent = root
local moduleCosmeticEffects = Instance.new("ModuleScript")
moduleCosmeticEffects.Name = "CosmeticEffects"
moduleCosmeticEffects.Source = [====[
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Catalog = require(script.Parent.Cosmetics)
local Effects = {}
local active = 0
local forms = {
	Drift = { 8, 0.65, 0.14 },
	Puff = { 8, 0.55, 0.45 },
	Pixels = { 12, 0.65, 0.19 },
	Petals = { 10, 0.95, 0.18 },
	Bolts = { 7, 0.45, 0.12 },
	Glitch = { 10, 0.55, 0.17 },
	Reaper = { 9, 0.65, 0.17 },
	Crystal = { 10, 0.85, 0.23 },
	Vortex = { 12, 0.75, 0.17 },
	Phoenix = { 12, 0.85, 0.16 },
	Dragon = { 12, 0.95, 0.2 },
	Moon = { 9, 0.8, 0.17 },
	Wings = { 12, 0.85, 0.16 },
	Blade = { 9, 0.65, 0.16 },
	Fracture = { 12, 0.75, 0.13 },
	Nova = { 14, 0.85, 0.21 },
}
local long = { Bolts = true, Fracture = true, Blade = true, Glitch = true }
local winged = { Wings = true, Phoenix = true, Reaper = true }
local cubes = { Pixels = true, Glitch = true, Fracture = true }
local function offset(pattern, angle, index, radius)
	local x, z = math.cos(angle), math.sin(angle)
	if winged[pattern] then
		return Vector3.new(x * radius, 0.7 + math.abs(x), z * radius * 0.35)
	end
	if pattern == "Dragon" then
		return Vector3.new(x * radius, index * 0.11, z * radius)
	end
	if pattern == "Moon" then
		return Vector3.new(x * radius, 1.4 + z * radius, 0)
	end
	if pattern == "Blade" then
		return Vector3.new(x * 0.22, index * 0.24, z * 0.22)
	end
	if pattern == "Petals" then
		return Vector3.new(x * radius, 1.7 + z * 0.45, z * radius)
	end
	return Vector3.new(x * radius, 0.5 + (index % 3) * 0.28, z * radius)
end

function Effects.play(parent, position, id, reduced)
	local item = Catalog.Items[id]
	local form = item and forms[item.Look.Pattern]
	if not form or active >= 6 then
		return
	end
	active += 1
	local pattern = item.Look.Pattern
	local dash = item.Category == "Dash"
	local count = reduced and 4 or dash and 5 or form[1]
	local duration = dash and 0.28 or form[2]
	local model = Instance.new("Model")
	model.Name = "CosmeticFX"
	model.Parent = parent
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local start = offset(pattern, angle, index, dash and 0.5 or 0.8)
		local finish =
			offset(pattern, angle + ((pattern == "Vortex" or pattern == "Dragon") and 1.2 or 0.15), index, 1.6)
		if pattern == "Vortex" then
			finish = -start * 0.1
		end
		if pattern == "Petals" then
			finish -= Vector3.yAxis * 1.1
		end
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Color = item.Look.Crown and index % 3 == 0 and Color3.fromRGB(66, 52, 87)
			or Color3.fromRGB(table.unpack(item.Look.Color))
		part.Material = pattern == "Puff" and Enum.Material.SmoothPlastic or Enum.Material.Neon
		part.Shape = (cubes[pattern] or long[pattern] or pattern == "Crystal" or winged[pattern])
				and Enum.PartType.Block
			or Enum.PartType.Ball
		local scale = form[3]
		part.Size = long[pattern] and Vector3.new(scale, scale * 4, scale) or Vector3.one * scale
		part.CFrame = CFrame.new(position + start) * CFrame.Angles(angle, 0, angle)
		part.Transparency = pattern == "Puff" and 0.65 or 0.36
		part.Parent = model
		TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad), {
			Position = position + finish,
			Transparency = 1,
			Size = part.Size * (pattern == "Puff" and 2.5 or 0.4),
		}):Play()
	end
	Debris:AddItem(model, duration + 0.08)
	task.delay(duration + 0.09, function()
		active -= 1
	end)
end
return Effects
]====]
moduleCosmeticEffects.Parent = root
local moduleCosmeticMenu = Instance.new("ModuleScript")
moduleCosmeticMenu.Name = "CosmeticMenu"
moduleCosmeticMenu.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Models = require(script.Parent.Models)
local A = require(script.Parent.Arsenal)
local Effects = require(script.Parent.CosmeticEffects)
local matches = require(script.Parent.LockerFilter)
local config = require(script.Parent.ReleaseConfig)
local offers = require(script.Parent.ShopOffers)
local Run = game:GetService("RunService")

return function(gui, remote, root, player, gunsmith)
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(0.76, 0.77)
	panel.Position = UDim2.fromScale(0.12, 0.11)
	panel.BackgroundColor3 = Color3.fromRGB(24, 28, 39)
	panel.ZIndex = 20
	panel.Visible = false
	panel.Parent = gui
	local function widget(class, parent, text, x, y, w, h)
		local o = Instance.new(class)
		o.Position = UDim2.fromScale(x, y)
		o.Size = UDim2.fromScale(w, h)
		o.BackgroundColor3 = Color3.fromRGB(41, 49, 64)
		o.BorderSizePixel = 0
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			o.Text = text
			o.TextScaled = true
			o.Font = Enum.Font.GothamMedium
			o.TextColor3 = Color3.fromRGB(227, 239, 244)
		end
		o.Parent = parent
		return o
	end
	local title = widget("TextLabel", panel, "", 0.02, 0.025, 0.36, 0.075)
	local showCrates = require(script.Parent.CrateMenu)(panel, remote)

	local close = widget("TextButton", panel, "Close", 0.79, 0.025, 0.19, 0.075)
	local categories = { "GunSkin", "KnifeSkin", "KnifeStyle", "Elimination", "Dash", "Bundles" }
	local names = { "Gun skins", "Knife skins", "Knife styles", "Eliminations", "Dash", "Bundles" }
	local list = widget("ScrollingFrame", panel, "", 0.02, 0.38, 0.29, 0.51)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 6
	local search = widget("TextBox", panel, "", 0.02, 0.21, 0.29, 0.075)
	search.PlaceholderText = "Search name or rarity"
	search.ClearTextOnFocus = false
	local filter = widget("TextButton", panel, "All items", 0.02, 0.295, 0.29, 0.075)
	local ownedOnly = false
	local viewport = widget("ViewportFrame", panel, "", 0.33, 0.21, 0.65, 0.45)
	viewport.Ambient = Color3.fromRGB(170, 180, 205)
	local world = Instance.new("WorldModel", viewport)
	local camera = Instance.new("Camera", viewport)
	viewport.CurrentCamera = camera
	local description = widget("TextLabel", panel, "", 0.33, 0.67, 0.65, 0.22)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	local preview = widget("TextButton", panel, "Replay", 0.02, 0.91, 0.24, 0.07)
	local equip = widget("TextButton", panel, "Equip", 0.27, 0.91, 0.34, 0.07)
	local builds = widget("TextButton", panel, "Gunsmith", 0.62, 0.91, 0.36, 0.07)
	local shop = false
	local buy = widget("TextButton", panel, "", 0.62, 0.91, 0.36, 0.07)
	buy.Visible = false
	local displayedKey
	buy.Activated:Connect(function()
		if displayedKey and buy.Active then
			remote:FireServer("ShopPurchase", displayedKey)
		end
	end)
	local profile = { owned = {}, equipped = Catalog.Defaults }
	local loaded = false
	local picked, bundle
	local category = "GunSkin"
	local gunIndex = 1
	local angle = 0
	local showcase
	local emblem = widget("TextLabel", panel, "", 0.37, 0.29, 0.56, 0.25)
	emblem.Visible = false

	local function dummy()
		for _, shape in
			{
				{ Vector3.new(1, 1, 1), Vector3.new(0, 1.35, 0) },
				{ Vector3.new(1.5, 1.55, 0.65), Vector3.new(0, 0, 0) },
				{ Vector3.new(0.52, 1.5, 0.52), Vector3.new(-0.4, -1.45, 0) },
				{ Vector3.new(0.52, 1.5, 0.52), Vector3.new(0.4, -1.45, 0) },
			}
		do
			local part = Instance.new("Part")
			part.Anchored = true
			part.Size = shape[1]
			part.Position = shape[2]
			part.Color = Color3.fromRGB(64, 75, 97)
			part.Parent = world
		end
	end

	local function draw()
		world:ClearAllChildren()
		buy.Visible = false
		displayedKey = nil
		showcase = nil
		emblem.Visible = false
		if not picked then
			description.Text = "No matching items"
			equip.Visible = false
			preview.Visible = false
			return
		end
		preview.Visible = true
		local selected = picked
		if selected.Category == "GunSkin" then
			local gun = selected.Look.Weapon or A.Order[gunIndex]
			Models.gun(world, nil, A.calculate(gun, {}), {}, selected.Id)
		elseif selected.Category == "KnifeSkin" or selected.Category == "KnifeStyle" then
			local skin = selected.Category == "KnifeSkin" and selected.Id or profile.equipped.KnifeSkin
			local style = selected.Category == "KnifeStyle" and selected.Id or profile.equipped.KnifeStyle
			Models.knife(world, nil, CFrame.new(-0.52, 0, 0), skin, style)
			Models.knife(world, nil, CFrame.new(0.52, 0, 0), skin, style)
		elseif selected.Look.Inspect or selected.Category == "Charm" then
			showcase = Instance.new("Model", world)
			if selected.Category == "GunInspect" then
				Models.gun(showcase, nil, A.calculate("Raptor", {}), {}, "sovereignRaptor")
			elseif selected.Category == "KnifeInspect" then
				Models.knife(showcase, nil, CFrame.new(-0.52, 0, 0), "sovereignBlade", "sovereignPair")
				Models.knife(showcase, nil, CFrame.new(0.52, 0, 0), "sovereignBlade", "sovereignPair")
			else
				local charm = Instance.new("Part", showcase)
				charm.Anchored = true
				charm.Size = Vector3.new(0.75, 0.75, 0.24)
				charm.Color = Color3.fromRGB(233, 194, 104)
				charm.Material = Enum.Material.Metal
				charm.CFrame = CFrame.Angles(0, 0, math.pi / 4)
			end
			showcase.WorldPivot = CFrame.identity
		elseif selected.Look.Symbol then
			emblem.Visible = true
			emblem.Text = selected.Look.Symbol
			emblem.TextColor3 = Color3.fromRGB(238, 201, 116)
		else
			dummy()
			Effects.play(world, Vector3.zero, selected.Id, false)
		end
		local owned = Catalog.owns(profile.owned, selected.Id)
		local equipped = profile.equipped[selected.Category] == selected.Id
		local availability = selected.Free and "Free"
			or (
				selected.ProposedPrice and tostring(selected.ProposedPrice) .. " Robux proposed • preview only"
				or "Collection preview"
			)
		local ownership = equipped and "Equipped" or owned and "Owned" or "Unowned"
		description.Text = selected.Name
			.. "  •  "
			.. selected.Rarity
			.. "  •  "
			.. ownership
			.. "\n"
			.. selected.Description
			.. "  •  "
			.. availability
		if bundle then
			local count = 0
			local names = {}
			for _, id in bundle.Items do
				if Catalog.owns(profile.owned, id) then
					count += 1
				end
				table.insert(names, Catalog.Items[id].Name)
			end
			description.Text = string.format(
				"%s • %d/%d owned\n%s\nPreviewing %s • %s",
				bundle.Name,
				count,
				#bundle.Items,
				table.concat(names, ", "),
				selected.Name,
				bundle.Tagline or "Collection preview"
			)
		end
		local key = bundle and bundle.Name or selected.Id
		local offer = shop and loaded and offers.lookup(config, key, profile.owned, workspace:GetServerTimeNow())
		if offer then
			displayedKey = key
			buy.Visible = true
			buy.Active = false
			buy.Text = "Checking price"
			if offer.starts then
				description.Text ..= " • From " .. os.date("!%Y-%m-%d %H:%M UTC", offer.starts)
			end
			if offer.ends then
				description.Text ..= " • Until " .. os.date("!%Y-%m-%d %H:%M UTC", offer.ends)
			end
			task.spawn(function()
				local ok, info = pcall(function()
					return game:GetService("MarketplaceService")
						:GetProductInfoAsync(offer.product, Enum.InfoType.Product)
				end)
				if displayedKey ~= key then
					return
				end
				buy.Active = ok and type(info.PriceInRobux) == "number"
				buy.Text = buy.Active and ("Review • " .. info.PriceInRobux .. " Robux") or "Price unavailable"
			end)
		end
		equip.Visible = owned and loaded and not bundle and not equipped
		preview.Text = bundle and "Next item" or selected.Category == "GunSkin" and "Next weapon" or "Replay"
	end
	local showTrade = require(script.Parent.TradeMenu)(panel, remote, widget, function(id)
		picked, bundle = Catalog.Items[id], nil
		draw()
	end)
	local function loadCategory(name)
		local previous = name == category and picked or nil
		local previousBundle = name == category and bundle or nil
		category = name
		picked, bundle = nil, nil
		list:ClearAllChildren()
		local layout = Instance.new("UIListLayout", list)
		layout.Padding = UDim.new(0, 4)
		local function row(text, choose)
			local button = widget("TextButton", list, text, 0, 0, 0.96, 0)
			button.Size = UDim2.new(0.96, 0, 0, 34)
			button.Activated:Connect(choose)
		end
		if name == "Bundles" then
			for _, entry in Catalog.Bundles do
				local complete = true
				for _, id in entry.Items do
					if not Catalog.owns(profile.owned, id) then
						complete = false
						break
					end
				end
				if not matches(entry.Name, nil, search.Text, complete, ownedOnly) then
					continue
				end
				if not bundle or entry == previousBundle then
					bundle = entry
				end
				row(entry.Name, function()
					bundle = entry
					picked = Catalog.Items[entry.Items[1]]
					draw()
				end)
			end
			picked = bundle and Catalog.Items[bundle.Items[1]]
			if bundle and bundle == previousBundle then
				picked = previous or picked
			end
		else
			picked = nil
			bundle = nil
			for _, item in Catalog.Order do
				if
					item.Category ~= name
					or not matches(item.Name, item.Rarity, search.Text, Catalog.owns(profile.owned, item.Id), ownedOnly)
				then
					continue
				end
				if not picked or item == previous then
					picked = item
				end
				row(item.Name, function()
					picked = item
					draw()
				end)
			end
		end
		list.CanvasPosition = Vector2.zero
		draw()
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if panel.Visible then
			loadCategory(category)
		end
	end)
	filter.Activated:Connect(function()
		ownedOnly = not ownedOnly
		filter.Text = ownedOnly and "Owned only" or "All items"
		loadCategory(category)
	end)
	for i, name in ipairs(categories) do
		widget("TextButton", panel, names[i], 0.02 + (i - 1) * 0.16, 0.115, 0.15, 0.075).Activated:Connect(function()
			loadCategory(name)
		end)
	end
	preview.Activated:Connect(function()
		if not picked then
			return
		end
		if bundle then
			local index = table.find(bundle.Items, picked.Id) or 1
			picked = Catalog.Items[bundle.Items[index % #bundle.Items + 1]]
		elseif picked and picked.Category == "GunSkin" then
			gunIndex = gunIndex % #A.Order + 1
		end
		draw()
	end)
	equip.Activated:Connect(function()
		if picked and not bundle then
			remote:FireServer("EquipCosmetic", picked.Category, picked.Id)
		end
	end)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	builds.Activated:Connect(function()
		panel.Visible = false
		gunsmith.Visible = true
	end)
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		player:SetAttribute("CosmeticMenuOpen", panel.Visible)
		if not panel.Visible then
			world:ClearAllChildren()
		end
	end)
	remote.OnClientEvent:Connect(function(event, data, available)
		if event == "CosmeticProfile" then
			profile = data
			loaded = available
			if panel.Visible then
				loadCategory(category)
				if not loaded then
					description.Text ..= "\nInventory storage unavailable"
				end
			end
		elseif event == "CosmeticSaveFailed" and panel.Visible then
			description.Text = "Save failed. Equipped item is unchanged."
		elseif event == "OpenCosmetics" then
			shop = data == "Shop"
			title.Text = shop and (config.Purchases and "SHOP" or "SHOP • PREVIEW") or "LOCKER"
			builds.Visible = data ~= "Shop"
			showCrates(builds.Visible)
			showTrade(builds.Visible)
			ownedOnly = data ~= "Shop"
			filter.Text = ownedOnly and "Owned only" or "All items"
			search.Text = ""
			panel.Visible = true
			loadCategory(category)
			remote:FireServer("CosmeticProfile")
		end
	end)
	Run.RenderStepped:Connect(function(dt)
		if not panel.Visible then
			return
		end
		if
			root:GetAttribute("RoundActive")
			and not (player:GetAttribute("InLobby") or player:GetAttribute("InTraining"))
		then
			panel.Visible = false
			return
		end
		angle += math.min(dt, 0.05) * 0.45
		if showcase then
			showcase:PivotTo(CFrame.Angles(math.sin(angle * 4) * 0.45, angle * 6, math.sin(angle * 3) * 0.34))
		end
		if emblem.Visible then
			emblem.TextTransparency = 0.18 + 0.16 * math.sin(angle * 5)
		end
		camera.CFrame = CFrame.lookAt(Vector3.new(math.cos(angle) * 5.5, 2, math.sin(angle) * 5.5), Vector3.zero)
	end)
	return panel
end
]====]
moduleCosmeticMenu.Parent = root
local moduleCosmeticStore = Instance.new("ModuleScript")
moduleCosmeticStore.Name = "CosmeticStore"
moduleCosmeticStore.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Store = {}
local Settings = require(script.Parent.Settings)
local Receipts = require(script.Parent.Receipts)
function Store.clean(raw)
	if type(raw) ~= "table" or raw.version ~= 1 or type(raw.owned) ~= "table" or type(raw.equipped) ~= "table" then
		return
	end
	local profile = {
		version = 1,
		owned = {},
		equipped = table.clone(Catalog.Defaults),
		receipts = {},
		transfer = raw.transfer,
		duplicateCrates = raw.duplicateCrates,
		blocked = raw.blocked or {},
		settings = Settings.clean(raw.settings),
	}
	for id, owned in pairs(raw.owned) do
		if type(id) ~= "string" or owned ~= true then
			return
		end
		-- Retain entitlements for retired catalog entries.
		profile.owned[id] = true
	end
	if raw.receipts ~= nil and type(raw.receipts) ~= "table" then
		return nil
	end
	for id, value in pairs(raw.receipts or {}) do
		if type(id) ~= "string" or value ~= true then
			return nil
		end
		profile.receipts[id] = true
	end
	for category, id in pairs(raw.equipped) do
		if Catalog.selection(profile.owned, category, id) then
			profile.equipped[category] = id
		end
	end
	return profile
end

function Store.empty()
	return { version = 1, owned = {}, equipped = table.clone(Catalog.Defaults) }
end

function Store.new(dataStore, hasBudget, wait)
	local ds = game:GetService("DataStoreService")
	local storage = dataStore or ds:GetDataStore("DeadshiftCosmetics_v1")
	hasBudget = hasBudget or function(requestType)
		return ds:GetRequestBudgetForRequestType(requestType) > 0
	end
	wait = wait or task.wait
	local pending = 0
	local function request(requestType, callback)
		for attempt = 1, 3 do
			if hasBudget(requestType) then
				local ok, value = pcall(callback)
				if ok then
					return true, value
				end
			end
			if attempt < 3 then
				wait(attempt)
			end
		end
		return false
	end
	local service = {}
	function service.view(profile)
		return {
			owned = profile.owned,
			equipped = profile.equipped,
			settings = profile.settings,
			blocked = profile.blocked,
			transfer = profile.transfer and { history = profile.transfer.history } or nil,
		}
	end
	function service.inventoryUpdate(user, transform)
		local result
		local ok, saved = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				result = nil
				local profile = old == nil and Store.empty() or Store.clean(old)
				if not profile then
					return nil
				end
				local inventory = profile.transfer or { applied = {} }
				inventory.version = 2
				inventory.items = {}
				for id in profile.owned do
					local def = Catalog.Items[id]
					inventory.items[id] = { cosmetic = id, tradable = def and def.Tradable == true }
				end
				result = transform(inventory)
				if not result then
					return nil
				end
				profile.owned = {}
				for id in result.items do
					profile.owned[id] = true
				end
				profile.transfer = table.clone(result)
				profile.transfer.items = nil
				return Store.clean(profile)
			end)
		end)
		return ok and saved and result
	end
	function service.load(user)
		local ok, raw = request(Enum.DataStoreRequestType.GetAsync, function()
			return storage:GetAsync(tostring(user))
		end)
		if not ok then
			return nil
		end
		return raw == nil and Store.empty() or Store.clean(raw)
	end
	function service.block(user, peer, value)
		local ok, saved = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local p = old == nil and Store.empty() or Store.clean(old)
				if not p then
					return nil
				end
				p.blocked = p.blocked or {}
				local count = 0
				for _ in p.blocked do
					count += 1
				end
				if value and count >= 100 and not p.blocked[tostring(peer)] then
					return nil
				end
				p.blocked[tostring(peer)] = value or nil
				return p
			end)
		end)
		return ok and saved
	end
	function service.equip(user, profile, category, id)
		if not profile or not Catalog.selection(profile.owned, category, id) then
			return
		end
		pending += 1
		local ok, raw = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if not latest or not Catalog.selection(latest.owned, category, id) then
					return nil
				end
				latest.equipped[category] = id
				return latest
			end)
		end)
		pending -= 1
		return ok and Store.clean(raw) or nil
	end
	function service.updateSettings(user, profile, settings)
		settings = Settings.clean(settings)
		if not profile or not settings then
			return nil
		end
		pending += 1
		local ok, raw = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if not latest then
					return nil
				end
				latest.settings = settings
				return latest
			end)
		end)
		pending -= 1
		return ok and Store.clean(raw) or nil
	end
	function service.receipt(user, receiptId, items)
		local ok, value = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if
					not latest
					or (latest.transfer and latest.transfer.lock)
					or not Receipts.grant(latest, receiptId, items)
				then
					return nil
				end
				return latest
			end)
		end)
		return ok and value ~= nil and value.receipts[receiptId] == true,
			value and value.duplicateCrates and value.duplicateCrates[receiptId]
	end
	game:BindToClose(function()
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			wait(0.1)
		end
	end)
	return service
end
return Store
]====]
moduleCosmeticStore.Parent = root
local moduleCosmetics = Instance.new("ModuleScript")
moduleCosmetics.Name = "Cosmetics"
moduleCosmetics.Source = [====[
local Catalog = { Items = {}, Order = {}, Defaults = {} }
local function add(category, id, name, rarity, price, look, description)
	local item = {
		Id = id,
		Name = name,
		Category = category,
		Rarity = rarity,
		ProposedPrice = price,
		Look = look,
		Description = description,
		Free = price == 0,
		Tradable = type(price) == "number" and price > 0 and rarity ~= "Collector" and rarity ~= "Ranked Exclusive",
	}
	Catalog.Items[id] = item
	table.insert(Catalog.Order, item)
	if item.Free and not Catalog.Defaults[category] then
		Catalog.Defaults[category] = id
	end
end

local finishes = {
	{ "Carbon Black", 29, 34, 41 },
	{ "Whiteout", 225, 230, 240 },
	{ "Desert Sand", 175, 144, 99 },
	{ "Forest Camo", 74, 105, 66 },
	{ "Arctic Steel", 141, 185, 207 },
	{ "Crimson Fade", 174, 48, 62 },
	{ "Neon Circuit", 42, 198, 168 },
	{ "Toxic Chrome", 143, 199, 67 },
	{ "Frostbite", 94, 176, 240 },
	{ "Midnight Blue", 40, 63, 134 },
	{ "Golden Alloy", 211, 167, 71 },
	{ "Static Surge", 72, 162, 234 },
	{ "Solar Burn", 238, 108, 35 },
	{ "Violet Rift", 149, 72, 224 },
	{ "Frozen Chrome", 143, 216, 234 },
	{ "Plasma Core", 224, 70, 160 },
	{ "Black Diamond", 27, 32, 47 },
	{ "Celestial Phantom", 225, 204, 145 },
	{ "Void Reaper", 75, 35, 115 },
	{ "Founder's Genesis", 189, 119, 53 },
}
for i, finish in ipairs(finishes) do
	local rarity = i <= 6 and "Common" or i <= 11 and "Rare" or i <= 16 and "Legendary" or "Collector"
	local color = { finish[2], finish[3], finish[4] }
	add(
		"GunSkin",
		"gun" .. i,
		finish[1],
		rarity,
		i == 1 and 0 or i <= 6 and 50 or i <= 11 and 199 or i <= 16 and 599 or 999,
		{ Color = color, Material = i >= 17 and "Glass" or "Metal", Stripe = i > 5 },
		"Receiver finish"
	)
end
local bladeNames = {
	"Carbon Fiber",
	"Arctic Chrome",
	"Crimson Steel",
	"Gold Alloy",
	"Obsidian",
	"Neon Voltage",
	"Frozen Crystal",
	"Inferno",
	"Violet Void",
	"Celestial Gold",
}
local styleNames = {
	"Dual Daggers",
	"Dual Butterfly Knives",
	"Dual Karambits",
	"Dual Tanto",
	"Dual Reapers",
	"Dual Phantom Blades",
	"Dual Crystal Daggers",
	"Dual Kunai",
	"Dual Celestial Blades",
	"Dual Obsidian Blades",
}
for i, name in ipairs(bladeNames) do
	local color = finishes[i + 3]
	add(
		"KnifeSkin",
		"blade" .. i,
		name,
		i >= 7 and "Rare" or "Common",
		i == 1 and 0 or 99,
		{ Color = { color[2], color[3], color[4] }, Material = "Metal" },
		"Finish applied to both blades"
	)
end
for i, name in ipairs(styleNames) do
	add(
		"KnifeStyle",
		"style" .. i,
		name,
		i >= 7 and "Legendary" or "Rare",
		i == 1 and 0 or 799,
		{ Shape = i },
		"Paired blade silhouette"
	)
end
local effects = {
	{ "Default Dissolve", 0, "Drift", 185, 210, 224 },
	{ "Smoke Vanish", 49, "Puff", 135, 147, 160 },
	{ "Pixel Explosion", 99, "Pixels", 63, 226, 208 },
	{ "Cherry Blossom", 149, "Petals", 248, 150, 200 },
	{ "Thunder Judgment", 299, "Bolts", 95, 173, 255 },
	{ "System Deleted", 399, "Glitch", 108, 252, 199 },
	{ "Shadow Reaper", 499, "Reaper", 79, 55, 126 },
	{ "Absolute Zero", 599, "Crystal", 151, 221, 255 },
	{ "Void Consumption", 799, "Vortex", 156, 82, 241 },
	{ "Phoenix Curse", 999, "Phoenix", 255, 144, 65 },
	{ "Dragon Soul", 999, "Dragon", 93, 230, 211 },
	{ "Blood Moon", 1499, "Moon", 187, 55, 79 },
	{ "Fallen Angel", 1999, "Wings", 119, 109, 166 },
	{ "Divine Judgment", 2499, "Blade", 249, 206, 99 },
	{ "End of Reality", 4999, "Fracture", 156, 120, 252 },
	{ "Celestial Destruction", 7499, "Nova", 248, 213, 128 },
}
for i, entry in ipairs(effects) do
	add(
		"Elimination",
		"ko" .. i,
		entry[1],
		i <= 3 and "Common" or i <= 8 and "Epic" or i <= 12 and "Legendary" or "Collector",
		entry[2],
		{ Pattern = entry[3], Color = { entry[4], entry[5], entry[6] } },
		"Effect on a confirmed elimination"
	)
end
local dashNames = {
	"Default Shift",
	"Electric Shift",
	"Flame Shift",
	"Shadow Shift",
	"Frost Shift",
	"Glitch Shift",
	"Dragon Shift",
	"Celestial Shift",
}
local dashPrices = { 0, 149, 299, 499, 499, 699, 999, 1499 }
local dashPatterns = { 1, 5, 10, 7, 8, 6, 11, 16 }
for i, name in ipairs(dashNames) do
	local entry = effects[dashPatterns[i]]
	add(
		"Dash",
		"shift" .. i,
		name,
		i == 1 and "Common" or "Epic",
		dashPrices[i],
		{ Pattern = entry[3], Color = { entry[4], entry[5], entry[6] } },
		"Short cosmetic dash accent"
	)
end
local sovereign = {}
local classes = { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" }
for i, weapon in ipairs(classes) do
	local id = "sovereign" .. weapon
	add(
		"GunSkin",
		id,
		"Sovereign " .. weapon,
		"Collector",
		false,
		{ Color = { 19, 21, 30 }, Accent = { 233, 194, 104 }, Stripe = true, Weapon = weapon, Pattern = i },
		"Obsidian receiver and latticed gold inlays"
	)
	table.insert(sovereign, id)
end
local function sovereignItem(category, id, name, look, description)
	add(category, id, name, "Collector", false, look, description)
	table.insert(sovereign, id)
end
sovereignItem(
	"KnifeStyle",
	"sovereignPair",
	"Sovereign Twin Blades",
	{ Shape = 10, Crown = true },
	"Paired black blades with gold guards"
)
sovereignItem(
	"KnifeSkin",
	"sovereignBlade",
	"Gilded Obsidian",
	{ Color = { 31, 32, 45 }, Accent = { 233, 194, 104 } },
	"Black crystal with gilt edges"
)
sovereignItem(
	"Elimination",
	"sovereignNova",
	"Sovereign Corona",
	{ Pattern = "Nova", Color = { 253, 207, 120 }, Crown = true },
	"Gold corona and dark crystal fragments"
)
sovereignItem(
	"Dash",
	"sovereignShift",
	"Sovereign Shift",
	{ Pattern = "Fracture", Color = { 243, 203, 106 }, Crown = true },
	"Brief gold crystal fragments"
)
sovereignItem("GunInspect", "sovereignGunInspect", "Royal Presentation", { Inspect = true }, "Rotating gun showcase")
sovereignItem("KnifeInspect", "sovereignKnifeInspect", "Crown Flourish", { Inspect = true }, "Paired blade showcase")
sovereignItem(
	"Banner",
	"sovereignBanner",
	"Sovereign Orbit",
	{ Symbol = "✦" },
	"Animated gold and obsidian profile banner"
)
sovereignItem("Charm", "sovereignCharm", "Gilded Prism", { Symbol = "◆" }, "Gold diamond-shaped charm")
sovereignItem("Title", "sovereignTitle", "THE SOVEREIGN", { Symbol = "THE SOVEREIGN" }, "Collector title")
add(
	"KnifeSkin",
	"rankedPrism",
	"Ranked Prism",
	"Ranked Exclusive",
	false,
	{ Color = { 87, 114, 192 }, Accent = { 230, 213, 158 } },
	"Previous-season Gold finish with at least twenty matches"
)
Catalog.Bundles = {
	{ Name = "Voltage Collection", Items = { "gun12", "blade6", "ko5", "shift2" } },
	{ Name = "Inferno Collection", Items = { "gun13", "blade8", "ko10", "shift3" } },
	{ Name = "Void Collection", Items = { "gun19", "blade9", "ko9", "shift4" } },
	{ Name = "Black Diamond Collection", Items = { "gun17", "blade5", "style10", "ko8" } },
	{ Name = "Celestial Phantom Collection", Items = { "gun18", "blade10", "style9", "ko16", "shift8" } },
	{ Name = "Founder's Genesis Collection", Items = { "gun20", "blade4", "ko14" } },
	{
		Name = "The Sovereign Collection",
		Tagline = "FOR THE RICH, IF YOU DARE.",
		ProposedPrice = 100000,
		Items = sovereign,
		Concept = true,
	},
}
function Catalog.owns(owned, id)
	local item = Catalog.Items[id]
	return item ~= nil and (item.Free or owned[id] == true)
end
function Catalog.selection(owned, category, id)
	if type(category) ~= "string" or type(id) ~= "string" then
		return
	end
	local item = Catalog.Items[id]
	if item and item.Category == category and Catalog.owns(owned, id) then
		return id
	end
	return nil
end
return Catalog
]====]
moduleCosmetics.Parent = root
local moduleCrateMenu = Instance.new("ModuleScript")
moduleCrateMenu.Name = "CrateMenu"
moduleCrateMenu.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Models = require(script.Parent.Models)
local A = require(script.Parent.Arsenal)
local Effects = require(script.Parent.CosmeticEffects)
return function(parent, remote)
	local button = Instance.new("TextButton", parent)
	button.Text = "CRATES"
	button.Position = UDim2.fromScale(0.39, 0.025)
	button.Size = UDim2.fromScale(0.16, 0.075)
	local panel = Instance.new("Frame", parent)
	panel.Size = UDim2.fromScale(0.96, 0.86)
	panel.Position = UDim2.fromScale(0.02, 0.12)
	panel.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	panel.ZIndex = 40
	panel.Visible = false
	local list = Instance.new("ScrollingFrame", panel)
	list.Size = UDim2.fromScale(0.62, 0.86)
	list.Position = UDim2.fromScale(0.02, 0.12)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.BackgroundTransparency = 1
	local viewport = Instance.new("ViewportFrame", panel)
	viewport.Size = UDim2.fromScale(0.31, 0.6)
	viewport.Position = UDim2.fromScale(0.67, 0.25)
	viewport.BackgroundTransparency = 1
	local camera = Instance.new("Camera", viewport)
	viewport.CurrentCamera = camera
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 2, 7), Vector3.zero)
	local world = Instance.new("WorldModel", viewport)
	local reduced = false
	local function preview(id)
		world:ClearAllChildren()
		local item = Catalog.Items[id]
		if item.Category == "GunSkin" then
			Models.gun(world, nil, A.calculate("Raptor", {}), {}, id)
		elseif item.Category == "KnifeSkin" then
			Models.knife(world, nil, CFrame.new(-0.5, 0, 0), id, "style1")
			Models.knife(world, nil, CFrame.new(0.5, 0, 0), id, "style1")
		else
			Effects.play(world, Vector3.zero, id, true)
		end
	end
	local function row(text, callback)
		local b = Instance.new(callback and "TextButton" or "TextLabel", list)
		b.Size = UDim2.new(1, -12, 0, 56)
		b.Text = text
		b.TextWrapped = true
		b.BackgroundColor3 = Color3.fromRGB(37, 47, 63)
		b.TextColor3 = Color3.fromRGB(225, 241, 245)
		b.Font = Enum.Font.Gotham
		b.TextSize = 15
		if callback then
			b.Activated:Connect(callback)
		end
	end
	local close = Instance.new("TextButton", panel)
	close.Text = "Back to Locker"
	close.Size = UDim2.fromScale(0.42, 0.09)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	button.Activated:Connect(function()
		panel.Visible = true
		remote:FireServer("CrateList")
	end)
	local function reset()
		list:ClearAllChildren()
		Instance.new("UIListLayout", list).Padding = UDim.new(0, 8)
	end
	remote.OnClientEvent:Connect(function(kind, data, pools, enabled)
		if kind == "CosmeticProfile" and data and data.settings then
			reduced = data.settings.reduced == true
		end
		if kind == "CrateInventory" then
			reset()
			row(
				enabled and "Earned through completed matches • no purchases"
					or "Crates await published-server validation"
			)
			if enabled and not data then
				row("Storage unavailable. Try again.")
			end
			if enabled and data then
				local day = math.floor(workspace:GetServerTimeNow() / 86400)
				local totals = data.challenges or {}
				row(
					string.format(
						"Daily • complete 3 matches • %d/3 • Voltage crate",
						totals["daily/" .. day] or 0
					)
				)
				row(
					string.format(
						"Weekly • earn 20 eliminations • %d/20 • Celestial crate",
						totals["weekly/" .. math.floor((day + 3) / 7)] or 0
					)
				)
			end
			for name, entries in pools do
				row(name)
				for _, entry in entries do
					local item = Catalog.Items[entry[1]]
					row(item.Name .. " • " .. entry[2] .. "%", function()
						world:ClearAllChildren()
						preview(entry[1])
					end)
				end
			end
			for id, name in data and data.crates or {} do
				row("Open " .. name, function()
					reset()
					row("Confirm opening " .. name .. " • consumes one earned crate")
					row("Confirm", function()
						reset()
						row("Opening " .. name .. "…")
						row("Refresh inventory", function()
							remote:FireServer("CrateList")
						end)
						remote:FireServer("CrateOpen", id)
					end)
					row("Cancel", function()
						remote:FireServer("CrateList")
					end)
				end)
			end
		elseif kind == "CrateReward" then
			reset()
			row(pools and "Reward saved to your Locker" or "Reward reserved • delivery will retry")
			local item = Catalog.Items[data]
			row(item.Name .. " • " .. item.Rarity)
			if enabled then
				row("Already owned • your original cosmetic is in the Locker")
			end
			world:ClearAllChildren()
			preview(data)
			if not reduced then
				camera.FieldOfView = 48
				game:GetService("TweenService")
					:Create(camera, TweenInfo.new(0.45, Enum.EasingStyle.Cubic), { FieldOfView = 70 })
					:Play()
			end
			row("Back to crates", function()
				remote:FireServer("CrateList")
			end)
			remote:FireServer("CosmeticProfile")
		end
	end)
	return function(visible)
		button.Visible = visible
		panel.Visible = false
	end
end
]====]
moduleCrateMenu.Parent = root
local moduleCrateRuntime = Instance.new("ModuleScript")
moduleCrateRuntime.Name = "CrateRuntime"
moduleCrateRuntime.Source = [====[
local Config = require(script.Parent.ReleaseConfig)
local Pools = require(script.Parent.Crates)
return function(remote, cosmetics, refreshCosmetics)
	local enabled = Config.Crates
	local players = game:GetService("Players")
	local storage = enabled and game:GetService("DataStoreService"):GetDataStore("DeadshiftEarnedCrates_v1")
	local service = enabled
		and require(script.Parent.CrateService).new(storage, cosmetics, function()
			return Random.new():NextNumber()
		end)
	local busy, last = {}, {}
	local function send(p, data)
		remote:FireClient(p, "CrateInventory", data, Pools.Definitions, enabled)
	end
	remote.OnServerEvent:Connect(function(p, action, id)
		if action ~= "CrateList" and action ~= "CrateOpen" then
			return
		end
		if busy[p] or os.clock() - (last[p] or -10) < 0.25 then
			return
		end
		last[p] = os.clock()
		if not enabled then
			send(p, nil)
			return
		end
		if not p:GetAttribute("InLobby") and not p:GetAttribute("InTraining") then
			return
		end
		if action == "CrateOpen" and (type(id) ~= "string" or #id > 120) then
			return
		end
		busy[p] = true
		local ok, data = pcall(function()
			if action == "CrateOpen" then
				return service.open(p.UserId, id)
			end
			return service.load(p.UserId)
		end)
		busy[p] = nil
		if p.Parent == players then
			send(p, ok and data or nil)
			if ok and data and action == "CrateOpen" and data.opened[id] then
				remote:FireClient(
					p,
					"CrateReward",
					data.opened[id].reward,
					data.opened[id].fulfilled,
					data.opened[id].duplicate
				)
				local profile = cosmetics.load(p.UserId)
				if profile and p.Parent == players then
					refreshCosmetics(p, profile)
				end
			end
		end
	end)
	players.PlayerRemoving:Connect(function(p)
		busy[p] = nil
		last[p] = nil
	end)
	local awards
	if enabled then
		awards = require(script.Parent.PendingDelivery)(
			game:GetService("DataStoreService"):GetDataStore("DeadshiftCrateDelivery_v1"),
			"crate:",
			function(id, payload)
				local users = payload.users or payload
				local kind = payload.kind or "Industrial"
				local complete = true
				for _, user in users do
					if
						not service.award(
							user,
							id,
							kind,
							payload.completedAt,
							payload.kills and payload.kills[tostring(user)]
						)
					then
						complete = false
					end
				end
				return complete
			end
		)
		awards.start()
		players.PlayerAdded:Connect(function(p)
			task.defer(service.load, p.UserId)
		end)
	end
	return function(participants, kills)
		if not enabled then
			return
		end
		local event = game:GetService("HttpService"):GenerateGUID(false)
		local users = {}
		for player in participants do
			table.insert(users, player.UserId)
		end
		local pools = { "Industrial", "Voltage", "Void", "Celestial" }
		local payload =
			{ completedAt = os.time(), kills = kills, users = users, kind = pools[Random.new():NextInteger(1, #pools)] }
		for attempt = 1, 3 do
			if awards.submit(event, payload) then
				task.defer(awards.retry, "crate:" .. event)
				return
			end
			task.wait(attempt)
		end
		warn("Crate award could not be journaled", event)
	end
end
]====]
moduleCrateRuntime.Parent = root
local moduleCrateService = Instance.new("ModuleScript")
moduleCrateService.Name = "CrateService"
moduleCrateService.Source = [====[
local Pools = require(script.Parent.Crates)
local Catalog = require(script.Parent.Cosmetics)
local Service = {}
function Service.new(storage, cosmetics, random)
	local service = {}
	local function update(user, fn)
		local ok, p = pcall(function()
			return storage:UpdateAsync(tostring(user), function(old)
				if old and old.version ~= 1 then
					return nil
				end
				return fn(old or { version = 1, earned = {}, crates = {}, opened = {} })
			end)
		end)
		return ok and p or nil
	end
	function service.award(user, event, kind, completedAt, kills)
		if not Pools.Definitions[kind] then
			return false
		end
		return update(user, function(p)
			if not p.earned[event] then
				p.earned[event] = true
				p.crates[event] = kind
				if completedAt then
					local day = math.floor(completedAt / 86400)
					local week = math.floor((day + 3) / 7)
					p.challenges = p.challenges or {}
					local function progress(key, amount, target, reward)
						local old = p.challenges[key] or 0
						local nextValue = math.min(target, old + amount)
						p.challenges[key] = nextValue
						if old < target and nextValue == target then
							p.crates[key] = reward
						end
					end
					progress("daily/" .. day, 1, 3, "Voltage")
					progress("weekly/" .. week, kills or 0, 20, "Celestial")
				end
			end
			return p
		end) ~= nil
	end
	function service.open(user, id)
		local roll = random()
		local p = update(user, function(old)
			if old.opened[id] then
				return old
			end
			local reward = Pools.reward(old.crates[id], roll, Catalog.Items)
			if not reward then
				return nil
			end
			old.opened[id] = { reward = reward, fulfilled = false }
			old.crates[id] = nil
			return old
		end)
		if not p then
			return
		end
		return service.recover(user, p)
	end
	function service.recover(user, p)
		for id, entry in p.opened do
			if not entry.fulfilled then
				local granted, duplicate = cosmetics.receipt(user, "crate:" .. id, { entry.reward })
				if granted then
					p = update(user, function(latest)
						latest.opened[id].fulfilled = true
						latest.opened[id].duplicate = duplicate == true
						return latest
					end)
					if not p then
						return
					end
				end
			end
		end
		return p
	end
	function service.load(user)
		local p = update(user, function(old)
			return old
		end)
		return p and service.recover(user, p)
	end
	return service
end
return Service
]====]
moduleCrateService.Parent = root
local moduleCrates = Instance.new("ModuleScript")
moduleCrates.Name = "Crates"
moduleCrates.Source = [====[
-- Earned-only definitions. No purchase, key or odds modifier path.
local Crates = {}
Crates.Definitions = {
	Industrial = { { "gun1", 25 }, { "gun5", 25 }, { "gun3", 25 }, { "ko2", 25 } },
	Voltage = { { "gun7", 25 }, { "gun12", 25 }, { "blade6", 25 }, { "shift2", 25 } },
	Void = { { "blade5", 25 }, { "gun14", 25 }, { "shift4", 25 }, { "blade9", 25 } },
	Celestial = { { "gun11", 50 }, { "blade10", 50 } },
}
function Crates.reward(name, roll, catalog)
	local rows = Crates.Definitions[name]
	if not rows or type(roll) ~= "number" or roll < 0 or roll >= 1 or roll ~= roll then
		return
	end
	local total = 0
	for _, row in rows do
		if not catalog[row[1]] then
			return
		end
		total += row[2]
	end
	if total ~= 100 then
		return
	end
	local cumulative = 0
	for _, row in rows do
		cumulative += row[2]
		if roll * 100 < cumulative then
			return row[1]
		end
	end
end
return Crates
]====]
moduleCrates.Parent = root
local moduleCrossServer = Instance.new("ModuleScript")
moduleCrossServer.Name = "CrossServer"
moduleCrossServer.Source = [====[
local Queue = require(script.Parent.QueueState)
local Config = require(script.Parent.ReleaseConfig)
local Ranked = require(script.Parent.Ranked)
local Season = require(script.Parent.Season)
local Memory = game:GetService("MemoryStoreService")
local Teleport = game:GetService("TeleportService")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local Run = game:GetService("RunService")
local Cross = {}
function Cross.role()
	if not Config.CrossServer or Run:IsStudio() or Config.MatchPlaceId <= 0 or Config.LobbyPlaceId <= 0 then
		return nil
	end
	if game.PlaceId == Config.LobbyPlaceId and game.PrivateServerId == "" then
		return "Lobby"
	end
	if game.PlaceId == Config.MatchPlaceId and game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
		return "Match"
	end
	return nil
end

function Cross.new(notify)
	local map = Memory:GetHashMap(Config.QueueNamespace)
	local localTickets = {}
	local retryAt = {}
	local departing = {}
	local lobbyAttempts = {}
	Players.PlayerRemoving:Connect(function(player)
		departing[player] = nil
		lobbyAttempts[player] = nil
	end)
	local stateKey = "queue"
	local function mutate(callback)
		local ok, result = pcall(function()
			return map:UpdateAsync(stateKey, function(old)
				local now = os.time()
				local state = Queue.prune(old or { tickets = {}, matches = {} }, now)
				if callback(state, now) then
					return state
				end
				return nil
			end, 1800)
		end)
		return ok and result or nil
	end
	local function read()
		local ok, value = pcall(function()
			return map:GetAsync(stateKey)
		end)
		return ok and value or nil
	end
	local function teleport(players, place, access, matchId)
		local batch = {}
		for _, player in players do
			if player.Parent == Players and not departing[player] then
				table.insert(batch, player)
			end
		end
		if #batch == 0 then
			return false
		end
		local options = Instance.new("TeleportOptions")
		if access then
			options.ReservedServerAccessCode = access
			options:SetTeleportData({ deadshiftMatch = matchId })
		end
		for _, player in batch do
			departing[player] = options
		end
		local ok = pcall(function()
			Teleport:TeleportAsync(place, batch, options)
		end)
		if not ok then
			for _, player in batch do
				if departing[player] == options then
					departing[player] = nil
				end
			end
		end
		return ok
	end
	Teleport.TeleportInitFailed:Connect(function(player, _, message, place)
		departing[player] = nil
		for id, team in pairs(localTickets) do
			if table.find(team, player) then
				retryAt[id] = os.clock() + 5
				break
			end
		end
		if place == Config.LobbyPlaceId and lobbyAttempts[player] and lobbyAttempts[player] < 3 then
			lobbyAttempts[player] += 1
			task.delay(3, function()
				if player.Parent == Players then
					teleport({ player }, Config.LobbyPlaceId)
				end
			end)
		end
		if notify then
			notify(player, "Teleport failed. " .. message)
		end
	end)
	local api = {}
	function api.join(players, mode, rating, eligible)
		local id = Http:GenerateGUID(false)
		local users = {}
		for _, player in players do
			table.insert(users, player.UserId)
		end
		local result = mutate(function(state, now)
			if eligible and not eligible() then
				return false
			end
			return Queue.join(state, id, {
				users = users,
				mode = mode,
				rating = rating or 1000,
				season = mode == "Ranked" and Season.id(Config.SeasonStart, now) or nil,
				joined = now,
				expires = now + 60,
			})
		end)
		if not result then
			return false
		end
		localTickets[id] = table.clone(players)
		return true
	end
	function api.cancel(player)
		for id, team in pairs(localTickets) do
			if not table.find(team, player) then
				continue
			end
			local removed = mutate(function(state)
				local ticket = state.tickets[id]
				if ticket and ticket.match then
					return false
				end
				state.tickets[id] = nil
				return true
			end)
			if removed then
				localTickets[id] = nil
				retryAt[id] = nil
			end
			return removed ~= nil
		end
		return true
	end
	function api.poll(modes)
		if next(localTickets) == nil then
			return
		end
		local snapshot = read()
		if not snapshot then
			return
		end
		for id, team in pairs(localTickets) do
			local ticket = snapshot.tickets[id]
			local match = ticket and ticket.match and snapshot.matches[ticket.match]
			local online = {}
			for _, player in team do
				if player.Parent == Players then
					table.insert(online, player)
				end
			end
			if
				not ticket
				or ticket.expires <= os.time()
				or #online == 0
				or (ticket.mode == "Ranked" and ticket.season ~= Season.id(Config.SeasonStart, os.time()))
			then
				for _, player in online do
					player:SetAttribute("QueuedMode", nil)
				end
				localTickets[id] = nil
				retryAt[id] = nil
			elseif match and os.clock() >= (retryAt[id] or 0) then
				retryAt[id] = os.clock() + 8
				teleport(online, Config.MatchPlaceId, match.access, ticket.match)
			elseif not ticket.match and ticket.expires - os.time() < 35 and #online == #team then
				mutate(function(state, now)
					local current = state.tickets[id]
					if not current or current.match then
						return false
					end
					current.expires = now + 60
					return true
				end)
			end
		end
		for mode, size in pairs(modes) do
			local teams = Queue.pick(snapshot, mode, size, os.time(), mode == "Ranked" and Ranked.window or nil)
			if teams then
				local lease = Http:GenerateGUID(false)
				local acquired = mutate(function(state, now)
					state.leases = state.leases or {}
					if state.leases[mode] and state.leases[mode].untilAt > now then
						return false
					end
					state.leases[mode] = { id = lease, untilAt = now + 20 }
					return true
				end)
				if not acquired then
					break
				end
				local ok, access, privateId = pcall(function()
					return Teleport:ReserveServerAsync(Config.MatchPlaceId)
				end)
				if ok then
					local id = Http:GenerateGUID(false)
					mutate(function(state, now)
						if not state.leases or not state.leases[mode] or state.leases[mode].id ~= lease then
							return false
						end
						return Queue.commit(state, teams, id, {
							access = access,
							privateId = privateId,
							mode = mode,
							season = mode == "Ranked" and Season.id(Config.SeasonStart, now) or nil,
						}, now)
					end)
				end
				break
			end
		end
	end
	function api.admit(player)
		local data = player:GetJoinData().TeleportData
		local id = type(data) == "table" and data.deadshiftMatch
		if type(id) ~= "string" or #id ~= 36 then
			return
		end
		local state
		for attempt = 1, 3 do
			state = read()
			if state then
				break
			end
			if attempt < 3 then
				task.wait(attempt)
			end
		end
		local match = state and state.matches[id]
		if match and match.job and match.job ~= game.JobId then
			return nil
		end
		if Queue.admit(match, game.PrivateServerId, player.UserId, os.time()) then
			return id, match
		end
		return nil
	end
	function api.reconnect(player)
		local state = read()
		if not state then
			return false
		end
		for id, match in pairs(state.matches) do
			if Queue.admit(match, match.privateId, player.UserId, os.time()) then
				return teleport({ player }, Config.MatchPlaceId, match.access, id)
			end
		end
		return false
	end
	function api.claim(id)
		return mutate(function(state)
			local match = state.matches[id]
			if not match or match.privateId ~= game.PrivateServerId or (match.job and match.job ~= game.JobId) then
				return false
			end
			match.job = game.JobId
			match.expires = os.time() + 300
			return true
		end) ~= nil
	end
	function api.finish(id)
		mutate(function(state)
			local match = state.matches[id]
			if not match or match.privateId ~= game.PrivateServerId or (match.job and match.job ~= game.JobId) then
				return false
			end
			state.matches[id] = nil
			for key, ticket in pairs(state.tickets) do
				if ticket.match == id then
					state.tickets[key] = nil
				end
			end
			return true
		end)
	end
	function api.returnLobby(players)
		for _, player in players do
			lobbyAttempts[player] = lobbyAttempts[player] or 1
		end
		return teleport(players, Config.LobbyPlaceId)
	end
	return api
end
return Cross
]====]
moduleCrossServer.Parent = root
local moduleCrownTake = Instance.new("ModuleScript")
moduleCrownTake.Name = "CrownTake"
moduleCrownTake.Source = [====[
-- Generated by art/crown.py; grip-local samples of CrownFlourish.
return {
L={
CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000),
CFrame.new(-0.01257,-0.00615,0.00010,0.99972,0.02190,0.00875,-0.02200,0.99970,0.01104,-0.00850,-0.01123,0.99990),
CFrame.new(-0.04192,-0.02034,0.00112,0.99700,0.07136,0.03009,-0.07244,0.99670,0.03664,-0.02738,-0.03871,0.99888),
CFrame.new(-0.07515,-0.03614,0.00359,0.99066,0.12449,0.05571,-0.12803,0.98962,0.06527,-0.04701,-0.07179,0.99631),
CFrame.new(-0.09855,-0.04711,0.00616,0.98428,0.16005,0.07462,-0.16620,0.98241,0.08516,-0.05968,-0.09622,0.99357),
CFrame.new(-0.09603,-0.04477,0.00580,0.98573,0.15208,0.07221,-0.15777,0.98415,0.08095,-0.05876,-0.09119,0.99410),
CFrame.new(-0.05405,-0.01695,0.00165,0.99784,0.05370,0.03793,-0.05487,0.99803,0.03057,-0.03621,-0.03259,0.99881),
CFrame.new(0.01101,0.02752,0.00048,0.99249,-0.12224,-0.00448,0.12188,0.99133,-0.04907,0.01044,0.04816,0.99879),
CFrame.new(0.08003,0.07579,0.00657,0.93983,-0.34021,-0.03116,0.33363,0.93363,-0.13047,0.07348,0.11222,0.99096),
CFrame.new(0.13914,0.11490,0.01783,0.83443,-0.54994,-0.03600,0.53506,0.82404,-0.18618,0.13206,0.13609,0.98186),
CFrame.new(0.18136,0.13602,0.02850,0.70480,-0.70873,-0.03103,0.68974,0.69483,-0.20362,0.16587,0.12211,0.97856),
CFrame.new(0.20618,0.14566,0.03573,0.58547,-0.81035,-0.02374,0.79124,0.57755,-0.20093,0.17654,0.09886,0.97932),
CFrame.new(0.21893,0.14890,0.03960,0.49338,-0.86963,-0.01794,0.85201,0.48733,-0.19128,0.17509,0.07909,0.98137),
CFrame.new(0.22398,0.14896,0.04104,0.43647,-0.89960,-0.01463,0.88346,0.43160,-0.18228,0.17030,0.06663,0.98314),
CFrame.new(0.22492,0.14848,0.04124,0.41744,-0.90860,-0.01358,0.89306,0.41297,-0.17859,0.16787,0.06242,0.98383),
CFrame.new(0.21847,0.14848,0.03967,0.42021,-0.90738,-0.00926,0.89198,0.41491,-0.17953,0.16674,0.06718,0.98371),
CFrame.new(0.20215,0.14798,0.03577,0.43549,-0.90019,0.00020,0.88510,0.42815,-0.18246,0.16417,0.07964,0.98321),
CFrame.new(0.18045,0.14609,0.03077,0.47331,-0.88084,0.00942,0.86615,0.46342,-0.18715,0.16048,0.09674,0.98229),
CFrame.new(0.15845,0.14101,0.02560,0.54828,-0.83622,0.01118,0.82189,0.53631,-0.19203,0.15458,0.11447,0.98133),
CFrame.new(0.14047,0.12746,0.02016,0.68107,-0.73220,-0.00476,0.71833,0.66940,-0.18949,0.14193,0.12564,0.98187),
CFrame.new(0.12109,0.10467,0.01405,0.82388,-0.56612,-0.02703,0.55444,0.81493,-0.16881,0.11759,0.12410,0.98528),
CFrame.new(0.09422,0.07440,0.00774,0.93049,-0.36417,-0.03968,0.35680,0.92550,-0.12706,0.08299,0.10407,0.99110),
CFrame.new(0.05653,0.04072,0.00257,0.98385,-0.17605,-0.03225,0.17341,0.98223,-0.07176,0.04431,0.06501,0.99690),
CFrame.new(0.01781,0.01205,0.00024,0.99884,-0.04674,-0.01171,0.04648,0.99869,-0.02152,0.01270,0.02096,0.99970),
CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000),
},
R={
CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000),
CFrame.new(0.01980,-0.00966,0.00025,0.99932,-0.03429,-0.01388,0.03453,0.99925,0.01736,0.01328,-0.01783,0.99975),
CFrame.new(0.06129,-0.02959,0.00239,0.99370,-0.10271,-0.04485,0.10505,0.99303,0.05338,0.03905,-0.05776,0.99757),
CFrame.new(0.09634,-0.04608,0.00589,0.98495,-0.15677,-0.07281,0.16264,0.98316,0.08330,0.05853,-0.09388,0.99386),
CFrame.new(0.09603,-0.04477,0.00580,0.98573,-0.15208,-0.07221,0.15777,0.98415,0.08095,0.05876,-0.09119,0.99410),
CFrame.new(0.05405,-0.01695,0.00165,0.99784,-0.05370,-0.03793,0.05487,0.99803,0.03057,0.03621,-0.03259,0.99881),
CFrame.new(-0.01101,0.02752,0.00048,0.99249,0.12224,0.00448,-0.12188,0.99133,-0.04907,-0.01044,0.04816,0.99879),
CFrame.new(-0.08003,0.07579,0.00657,0.93983,0.34021,0.03116,-0.33363,0.93363,-0.13047,-0.07348,0.11222,0.99096),
CFrame.new(-0.13914,0.11490,0.01783,0.83443,0.54994,0.03600,-0.53506,0.82404,-0.18618,-0.13206,0.13609,0.98186),
CFrame.new(-0.18136,0.13602,0.02850,0.70480,0.70873,0.03103,-0.68974,0.69483,-0.20362,-0.16587,0.12211,0.97856),
CFrame.new(-0.20618,0.14566,0.03573,0.58547,0.81035,0.02374,-0.79124,0.57755,-0.20093,-0.17654,0.09886,0.97932),
CFrame.new(-0.21893,0.14890,0.03960,0.49338,0.86963,0.01794,-0.85201,0.48733,-0.19128,-0.17509,0.07909,0.98137),
CFrame.new(-0.22398,0.14896,0.04104,0.43647,0.89960,0.01463,-0.88346,0.43160,-0.18228,-0.17030,0.06663,0.98314),
CFrame.new(-0.22492,0.14848,0.04124,0.41744,0.90860,0.01358,-0.89306,0.41297,-0.17859,-0.16787,0.06242,0.98383),
CFrame.new(-0.21887,0.14848,0.03977,0.42015,0.90740,0.00954,-0.89199,0.41490,-0.17948,-0.16682,0.06690,0.98372),
CFrame.new(-0.20311,0.14796,0.03598,0.43535,0.90026,0.00049,-0.88513,0.42814,-0.18234,-0.16437,0.07895,0.98323),
CFrame.new(-0.18118,0.14608,0.03091,0.47321,0.88090,-0.00891,-0.86618,0.46341,-0.18706,-0.16066,0.09623,0.98231),
CFrame.new(-0.15737,0.14080,0.02537,0.54923,0.83559,-0.01164,-0.82134,0.53719,-0.19193,-0.15412,0.11497,0.98134),
CFrame.new(-0.13710,0.12594,0.01941,0.68598,0.72761,0.00419,-0.71412,0.67434,-0.18789,-0.13954,0.12590,0.98218),
CFrame.new(-0.11639,0.10191,0.01312,0.83003,0.55710,0.02620,-0.54605,0.82134,-0.16499,-0.11344,0.12264,0.98595),
CFrame.new(-0.09124,0.07249,0.00729,0.93305,0.35766,0.03872,-0.35068,0.92825,-0.12398,-0.08028,0.10211,0.99153),
CFrame.new(-0.06120,0.04376,0.00299,0.98189,0.18630,0.03456,-0.18324,0.98005,-0.07701,-0.04822,0.06928,0.99643),
CFrame.new(-0.03124,0.02061,0.00073,0.99701,0.07457,0.02004,-0.07380,0.99660,-0.03673,-0.02271,0.03514,0.99912),
CFrame.new(-0.00873,0.00543,0.00006,0.99985,0.01652,0.00591,-0.01646,0.99982,-0.00972,-0.00607,0.00962,0.99994),
CFrame.new(0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000,0.00000,0.00000,0.00000,1.00000),
},
}
]====]
moduleCrownTake.Parent = root
local moduleDash = Instance.new("ModuleScript")
moduleDash.Name = "Dash"
moduleDash.Source = [====[
local Dash = {
	TapDistance = 8,
	MaxDistance = 24,
	MaxHold = 0.6,
	Cooldown = 1,
}

-- Normalize only horizontal components, including a tilted-avatar fallback.
function Dash.horizontal(x, z, fx, fz)
	local magnitude = math.sqrt(x * x + z * z)
	if magnitude < 0.01 then
		x, z = fx, fz
		magnitude = math.sqrt(x * x + z * z)
	end
	if magnitude ~= magnitude or magnitude < 0.01 or magnitude == math.huge then
		return 0, -1
	end
	return x / magnitude, z / magnitude
end

function Dash.state()
	return { readyAt = 0 }
end

function Dash.remaining(state, now)
	return math.max(0, state.readyAt - now)
end

function Dash.begin(state, now, knives)
	if state.started or now < state.readyAt or not knives then
		return false
	end
	state.started = now
	return true
end

-- Only a real end starts the cooldown. Duplicate release messages cannot move it.
function Dash.finish(state, now)
	if not state.started then
		return false
	end
	state.started = nil
	state.readyAt = now + Dash.Cooldown
	return true
end

function Dash.distance(elapsed)
	return Dash.TapDistance + (Dash.MaxDistance - Dash.TapDistance) * math.clamp(elapsed / Dash.MaxHold, 0, 1)
end

function Dash.sweptDistance(requested, obstacle)
	if obstacle == nil then
		return requested
	end
	return math.clamp(obstacle - 0.25, 0, requested)
end

function Dash.label(state, now)
	if state.started then
		return "DASHING"
	end
	if Dash.remaining(state, now) > 0 then
		return "DASH COOLDOWN"
	end
	return "DASH READY"
end

return Dash
]====]
moduleDash.Parent = root
local moduleEliminationEffects = Instance.new("ModuleScript")
moduleEliminationEffects.Name = "EliminationEffects"
moduleEliminationEffects.Source = [====[
local Service = {}
local announcements = {
	[2] = "DOUBLE SHIFT",
	[3] = "TRIPLE SHIFT",
	[4] = "OVERDRIVE",
	[5] = "UNSTOPPABLE",
	[7] = "GODSHIFT",
	[10] = "REALITY BREAKER",
	[15] = "DEATH INCARNATE",
}

-- Mark the victim's life before any score or cosmetic notifications are sent.
function Service.confirm(attacker, victim)
	if victim.eliminated then
		return false
	end
	victim.eliminated = true
	victim.streak = 0
	attacker.streak = (attacker.streak or 0) + 1
	return true, announcements[attacker.streak]
end
return Service
]====]
moduleEliminationEffects.Parent = root
local moduleExchange = Instance.new("ModuleScript")
moduleExchange.Name = "Exchange"
moduleExchange.Source = [====[
-- Disabled integration foundation. One durable ledger is the atomic ownership domain.
-- Production partitioning and migration from cosmetic entitlements remain required.
local Exchange = {}
local categories = {
	GunSkin = true,
	KnifeSkin = true,
	KnifeStyle = true,
	Elimination = true,
	Dash = true,
	Charm = true,
	GunInspect = true,
	KnifeInspect = true,
}
function Exchange.allowed(item)
	return item and categories[item.Category] == true and item.Tradable == true and not item.Free
end
function Exchange.offer(state, user, items)
	if state.phase ~= "Review" or not state.members[user] or #items > 8 then
		return false
	end
	local seen = {}
	for _, id in items do
		if type(id) ~= "string" or seen[id] then
			return false
		end
		seen[id] = true
	end
	state.offers[user] = table.clone(items)
	state.confirmed = {}
	state.revision += 1
	return true
end
function Exchange.confirm(state, user, revision)
	if state.phase ~= "Review" or not state.members[user] or revision ~= state.revision then
		return false
	end
	state.confirmed[user] = true
	for member in state.members do
		if not state.confirmed[member] then
			return false
		end
	end
	state.phase = "Locked"
	return true
end
function Exchange.new(id, a, b)
	assert(a ~= b and type(id) == "string")
	return { id = id, members = { [a] = true, [b] = true }, offers = { [a] = {}, [b] = {} }, confirmed = {}, revision = 0, phase = "Review" }
end
function Exchange.cancel(state)
	if state.phase ~= "Review" then
		return false
	end
	state.phase = "Cancelled"
	return true
end
-- Called only inside UpdateAsync. Entries are unique inventory instances.
-- An empty receiving offer is a gift. Both participants still review and confirm.
function Exchange.apply(ledger, trade, catalog)
	if ledger.transactions[trade.id] then
		return ledger, "Replay"
	end
	if trade.phase ~= "Locked" then
		return nil, "Unconfirmed"
	end
	local members = {}
	for user in trade.members do
		table.insert(members, user)
	end
	if #members ~= 2 then
		return nil, "Participants"
	end
	local transferred = {}
	for _, user in members do
		for _, serial in trade.offers[user] do
			local item = ledger.items[serial]
			if
				transferred[serial]
				or not item
				or item.owner ~= user
				or not Exchange.allowed(catalog[item.cosmetic])
			then
				return nil, "Ownership"
			end
			transferred[serial] = true
		end
	end
	local copy = table.clone(ledger)
	copy.items = table.clone(ledger.items)
	copy.transactions = table.clone(ledger.transactions)
	for i, user in members do
		for _, serial in trade.offers[user] do
			local item = table.clone(ledger.items[serial])
			item.owner = members[3 - i]
			copy.items[serial] = item
		end
	end
	copy.transactions[trade.id] = { members = members, offers = trade.offers }
	return copy, "Committed"
end
function Exchange.commit(storage, key, trade, catalog)
	local result
	local ok = pcall(function()
		storage:UpdateAsync(key, function(old)
			if not old or old.version ~= 1 then
				return nil
			end
			result = Exchange.apply(old, trade, catalog)
			return result
		end)
	end)
	-- An ambiguous failure must retry the same transaction ID.
	return ok and result ~= nil
end
return Exchange
]====]
moduleExchange.Parent = root
local moduleExtinction = Instance.new("ModuleScript")
moduleExtinction.Name = "Extinction"
moduleExtinction.Source = [====[
local E = { Required = 20, Warning = 5 }
function E.eligible(mode, ranked)
	return not ranked and mode.Target ~= nil and not mode.Training and not mode.Bomb and not mode.Payload
end
function E.activate(match, user, streak, now)
	if match.used or streak < E.Required then
		return false
	end
	match.used = true
	match.owner = user
	match.detonate = now + E.Warning
	return true
end
function E.due(match, now)
	return not match.resolved and match.detonate ~= nil and now >= match.detonate
end
function E.resolve(match, now)
	if not E.due(match, now) then
		return false
	end
	match.resolved = true
	return true
end
return E
]====]
moduleExtinction.Parent = root
local moduleExtinctionCinema = Instance.new("ModuleScript")
moduleExtinctionCinema.Name = "ExtinctionCinema"
moduleExtinctionCinema.Source = [====[
-- All geometry is local and cosmetic. Absolute server time drives every phase.
local Cinema = {}
local Audio = require(script.Parent.AudioCues)
function Cinema.play(gui, origin, deadline, reduced)
	local Run = game:GetService("RunService")
	local folder = Instance.new("Folder", workspace)
	folder.Name = "ExtinctionCinema"
	local low = game:GetService("UserInputService").TouchEnabled or reduced()
	local objects = {}
	local function part(shape, color)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = folder
		return p
	end
	local violet = Color3.fromRGB(143, 83, 255)
	local cyan = Color3.fromRGB(71, 223, 255)
	local core = part(Enum.PartType.Ball, cyan)
	local shell = part(Enum.PartType.Ball, violet)
	local a = Instance.new("Attachment", core)
	a.Position = Vector3.new(-1, 0, 0)
	local b = Instance.new("Attachment", core)
	b.Position = Vector3.new(1, 0, 0)
	local trail = Instance.new("Trail", core)
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = 0.6
	trail.Color = ColorSequence.new(cyan, violet)
	trail.Transparency = NumberSequence.new(0.3, 1)
	local lamp = Instance.new("PointLight", core)
	lamp.Color = cyan
	lamp.Range = 60
	lamp.Brightness = 0
	local tint = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
	tint.Name = "ExtinctionAtmosphere"
	local title = Instance.new("TextLabel", gui)
	title.Size = UDim2.fromScale(1, 0.15)
	title.Position = UDim2.fromScale(0, 0.38)
	title.BackgroundTransparency = 1
	title.Text = "EXTINCTION"
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = cyan
	title.TextTransparency = 1
	local segments = low and 12 or 24
	for ring = 1, 3 do
		for segment = 1, segments do
			table.insert(objects, { part(Enum.PartType.Block, ring == 2 and violet or cyan), ring, segment })
		end
	end
	local sparks = {}
	for i = 1, (low and 8 or 24) do
		sparks[i] = part(Enum.PartType.Ball, cyan)
	end
	local high = origin + Vector3.new(0, 100, 0)
	local played = false
	local connection
	connection = Run.RenderStepped:Connect(function()
		local t = workspace:GetServerTimeNow() - (deadline - 5)
		if t > 7.5 or not gui.Parent then
			connection:Disconnect()
			folder:Destroy()
			tint:Destroy()
			title:Destroy()
			return
		end
		t = math.max(t, 0)
		local position = origin:Lerp(high, math.clamp(t / 1.8, 0, 1))
		local size = t < 1.8 and 3
			or t < 4.4 and 8 + (t - 1.8) * 9 + math.sin(t * 4) * 1.2
			or t < 5 and 31 * (1 - (t - 4.4) / 0.6) + 2
			or 4 + (t - 5) * 110
		core.Position = position
		core.Size = Vector3.one * math.max(1, size)
		core.Transparency = t >= 5 and math.clamp(0.65 + (t - 5) * 0.14, 0.65, 1) or 0.25
		shell.Position = position
		shell.Size = core.Size * 1.2
		shell.Transparency = 0.86
		trail.Enabled = t < 1.8
		lamp.Brightness = reduced() and 0 or math.min(1.5, t * 0.25)
		local envelope = math.clamp(t / 4, 0, 1) * math.clamp((7.5 - t) / 2.5, 0, 1)
		tint.TintColor = Color3.new(1, 1 - envelope * 0.06, 1)
		tint.Contrast = reduced() and 0 or envelope * 0.045
		title.TextTransparency = t >= 5 and math.clamp((t - 5) / 2.5, 0, 1) or 1
		for _, row in objects do
			local p, index, segment = table.unpack(row)
			local radius = t < 5 and (size * 0.7 + index * 3) or math.max(1, (t - 5) * 90 - index * 9)
			local angle = segment / segments * math.pi * 2 + t * 0.12
			local tilt = CFrame.Angles(index * 0.6, 0, index * 0.35)
			local point = tilt:PointToWorldSpace(Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius))
			p.Size = Vector3.new(0.35, 0.35, math.max(0.4, radius * math.pi * 2 / segments))
			p.CFrame = CFrame.new(high)
				* tilt
				* CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
				* CFrame.Angles(0, -angle, 0)
			p.Transparency = t >= 5 and math.clamp(0.5 + (t - 5) * 0.2, 0.5, 1) or 0.6
		end
		for i, p in sparks do
			local angle = i * 2.399 + t * 0.4
			local radius = t < 5 and 25 or 25 + (t - 5) * 35
			p.Position = high + Vector3.new(
				math.cos(angle) * radius,
				math.sin(i * 3 + t) * radius * 0.6,
				math.sin(angle) * radius
			)
			p.Size = Vector3.one * (low and 0.6 or 1)
			p.Transparency = math.clamp(0.35 + math.max(0, t - 5) * 0.26, 0, 1)
		end
		if t >= 5 and not played then
			played = true
			Audio.play("Extinction")
		end
	end)
end
return Cinema
]====]
moduleExtinctionCinema.Parent = root
local moduleExtinctionHUD = Instance.new("ModuleScript")
moduleExtinctionHUD.Name = "ExtinctionHUD"
moduleExtinctionHUD.Source = [====[
return function(gui, remote, root, player, reduced)
	local input = game:GetService("UserInputService")
	local run = game:GetService("RunService")
	local button = Instance.new("TextButton", gui)
	button.Size = UDim2.fromOffset(230, 42)
	button.Position = UDim2.new(0.5, -115, 0, 64)
	button.BackgroundColor3 = Color3.fromRGB(35, 30, 44)
	button.TextColor3 = Color3.fromRGB(255, 205, 115)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 16
	local function activate()
		remote:FireServer("Extinction")
	end
	button.Activated:Connect(activate)
	input.InputBegan:Connect(function(key, used)
		if not used and not input:GetFocusedTextBox() and key.KeyCode == Enum.KeyCode.N then
			activate()
		end
	end)
	run.RenderStepped:Connect(function()
		local deadline = root:GetAttribute("ExtinctionUntil")
		local enabled = root:GetAttribute("ExtinctionEnabled")
		button.Visible = enabled == true
		local count = player:GetAttribute("Killstreak") or 0
		button.Text = deadline
				and ("EXTINCTION • " .. math.max(0, math.ceil(deadline - workspace:GetServerTimeNow())) .. "s")
			or count >= 20 and "EXTINCTION READY [N]"
			or "EXTINCTION " .. count .. " / 20"
	end)
	local seen
	local function start()
		local deadline = root:GetAttribute("ExtinctionUntil")
		local origin = root:GetAttribute("ExtinctionOrigin")
		if deadline and origin and deadline ~= seen then
			seen = deadline
			require(script.Parent.ExtinctionCinema).play(gui, origin, deadline, reduced)
		end
	end
	root:GetAttributeChangedSignal("ExtinctionUntil"):Connect(start)
	start()
end
]====]
moduleExtinctionHUD.Parent = root
local moduleGunEffects = Instance.new("ModuleScript")
moduleGunEffects.Name = "GunEffects"
moduleGunEffects.Source = [====[
-- Cosmetic-only local pool. No hitboxes, touches, damage or physics ownership.
local Effects = {}
local Run = game:GetService("RunService")
local free, live = {}, {}
local allocated = 0
local cap = 96
local function take()
	local part = table.remove(free)
	if not part then
		if allocated >= cap then
			return
		end
		allocated += 1
		part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
	end
	part.Parent = workspace
	part.Transparency = 0.35
	return part
end
local function add(frame, size, color, duration, velocity)
	local p = take()
	if not p then
		return
	end
	p.CFrame = frame
	p.Size = size
	p.Color = color
	live[p] = { finish = os.clock() + duration, duration = duration, velocity = velocity, start = frame }
end
Run.RenderStepped:Connect(function()
	local now = os.clock()
	for p, e in live do
		if now >= e.finish then
			live[p] = nil
			p.Parent = nil
			table.insert(free, p)
		else
			if e.velocity then
				local age = now - (e.finish - e.duration)
				p.CFrame = (e.start + e.velocity * age + Vector3.new(0, -18 * age * age, 0))
					* CFrame.Angles(0, age * 14, age * 9)
			end
			p.Transparency = 0.4 + 0.6 * (1 - (e.finish - now) / e.duration)
		end
	end
end)
function Effects.shot(origin, rays, reduced, mobile)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - origin).Magnitude > 180 or type(rays) ~= "table" then
		return
	end
	local limit = mobile and 2 or 4
	for i = 1, math.min(limit, #rays) do
		local endpoint = rays[i].position
		local delta = endpoint - origin
		local length = math.min(180, delta.Magnitude)
		if length > 0.01 then
			local finish = origin + delta.Unit * length
			add(
				CFrame.lookAt((origin + finish) / 2, finish),
				Vector3.new(0.035, 0.035, length),
				Color3.fromRGB(220, 190, 125),
				reduced and 0.035 or 0.065
			)
		end
		if rays[i].hit and not reduced and (endpoint - cam.CFrame.Position).Magnitude < 100 then
			add(CFrame.new(endpoint), Vector3.one * 0.16, Color3.fromRGB(220, 225, 230), 0.11)
		end
	end
	if not reduced then
		if not mobile and rays[1] and (cam.CFrame.Position - origin).Magnitude < 24 then
			local axis = rays[1].position - origin
			if axis.Magnitude > 0.1 and math.abs(axis.Unit.Y) < 0.98 then
				local ejection = CFrame.lookAt(origin, origin + axis)
				add(
					ejection * CFrame.new(0.24, -0.08, 0.38),
					Vector3.new(0.055, 0.055, 0.13),
					Color3.fromRGB(191, 153, 88),
					0.25,
					ejection.RightVector * 5 + Vector3.yAxis * 3
				)
			end
		end
		add(CFrame.new(origin), Vector3.one * 0.25, Color3.fromRGB(255, 210, 140), 0.04)
	end
end
return Effects
]====]
moduleGunEffects.Parent = root
local moduleGunsmith = Instance.new("ModuleScript")
moduleGunsmith.Name = "Gunsmith"
moduleGunsmith.Source = [====[
local player = game:GetService("Players").LocalPlayer
local A = require(script.Parent.Arsenal)
local Models = require(script.Parent.Models)
local Run = game:GetService("RunService")
local accent = Color3.fromRGB(60, 226, 210)
local ink = Color3.fromRGB(19, 24, 32)
local panel = Color3.fromRGB(40, 48, 61)
return function(gui, remote, root, training)
	local function widget(class, parent, text, x, y, w, h)
		local v = Instance.new(class)
		v.Position = UDim2.fromOffset(x, y)
		v.Size = UDim2.fromOffset(w, h)
		v.BackgroundColor3 = panel
		v.BorderSizePixel = 0
		if text then
			v.Text = text
			v.Font = Enum.Font.GothamMedium
			v.TextSize = 15
			v.TextColor3 = Color3.new(1, 1, 1)
		end
		v.Parent = parent
		return v
	end
	local open = widget("TextButton", gui, "GUNSMITH [B]", 12, 104, 120, 36)
	local page = widget("Frame", gui, nil, 0, 0, 960, 580)
	page.BackgroundColor3 = ink
	page.AnchorPoint = Vector2.new(0.5, 0.5)
	page.Position = UDim2.fromScale(0.5, 0.5)
	page.Visible = false
	page.Active = true
	page.ZIndex = 10
	local scale = Instance.new("UIScale", page)
	local title = widget("TextLabel", page, "", 16, 14, 840, 40)
	title.TextColor3 = accent
	local view = widget("ViewportFrame", page, nil, 234, 118, 386, 230)
	local cam = Instance.new("Camera", view)
	cam.FieldOfView = 36
	view.CurrentCamera = cam
	view.Ambient = Color3.fromRGB(185, 190, 210)
	local preview = Instance.new("Model", view)
	local name = widget("TextBox", page, "Custom", 234, 410, 180, 38)
	name.ClearTextOnFocus = false
	local gun, parts, slot = "Raptor", {}, 1
	local saved, buttons, rows = {}, {}, {}
	local compare = nil
	local stats = {
		"Damage",
		"RPM",
		"Magazine",
		"Reserve",
		"ADS",
		"Ready",
		"Run",
		"Sprint",
		"Strafe",
		"Vertical",
		"Horizontal",
		"Recovery",
		"Range",
		"Hip",
		"Aim",
		"Reload",
		"Empty",
		"Equip",
		"Holster",
		"Weight",
		"Zoom",
	}
	local lower = {
		ADS = true,
		Ready = true,
		Vertical = true,
		Horizontal = true,
		Recovery = true,
		Hip = true,
		Aim = true,
		Reload = true,
		Empty = true,
		Equip = true,
		Holster = true,
		Weight = true,
	}
	for i, key in stats do
		rows[key] = widget("TextLabel", page, "", 634, 118 + (i - 1) * 21, 310, 20)
	end
	local function draw()
		local g = A.calculate(gun, parts)
		local base = A.calculate(gun, compare or {})
		title.Text = string.format(
			"DEADSHIFT   /   %s    •    %s    •    %d / %d    •    Slot %d    •    %s",
			gun,
			g.Class,
			g.Count,
			A.Limit,
			slot,
			compare and "Pinned comparison" or "Factory comparison"
		)
		preview:ClearAllChildren()
		Models.gun(preview, nil, g, parts)
		for key, row in rows do
			local factor = (key == "ADS" or key == "Ready") and 1000 or 1
			local change = (g[key] - base[key]) * factor
			row.Text = string.format(
				"%s%s    %g → %g    (%+g)",
				key,
				factor == 1000 and " ms" or "",
				base[key] * factor,
				g[key] * factor,
				change
			)
			row.TextColor3 = change == 0 and Color3.new(1, 1, 1)
				or (change > 0) ~= (lower[key] == true) and accent
				or Color3.fromRGB(255, 135, 120)
		end
		for category, button in buttons do
			button.Text = category .. "   /   " .. (parts[category] or "—")
		end
	end
	local function button(text, x, y, w, fn)
		local b = widget("TextButton", page, text, x, y, w, 38)
		b.Activated:Connect(fn)
		return b
	end
	for i, id in A.Order do
		button(A.Guns[id].Class, 16 + (i - 1) * 156, 66, 148, function()
			gun, parts, compare, slot = id, {}, nil, 1
			name.Text = "Custom"
			draw()
		end)
	end
	for i, category in A.Slots do
		buttons[category] = button(category, 16, 118 + (i - 1) * 47, 206, function()
			local choices = {}
			for id, item in A.Parts do
				if item.Slot == category and A.calculate(gun, { [category] = id }) then
					table.insert(choices, id)
				end
			end
			table.sort(choices)
			local index = table.find(choices, parts[category]) or 0
			local trial = table.clone(parts)
			trial[category] = choices[index + 1]
			if not A.calculate(gun, trial) then
				title.Text = "Five attachments equipped. Cycle a slot to — to remove it."
				return
			end
			parts = trial
			draw()
		end)
	end
	for i = 1, 5 do
		button(tostring(i), 234 + (i - 1) * 78, 360, 74, function()
			slot = i
			local build = saved[gun] and (saved[gun][tostring(i)] or saved[gun][i])
			parts = build and table.clone(build.parts) or {}
			name.Text = build and build.name or "Custom"
			draw()
		end)
	end
	button("Save + equip", 424, 410, 196, function()
		remote:FireServer("Build", gun, { slot = slot, parts = parts, name = name.Text })
	end).BackgroundColor3 =
		Color3.fromRGB(20, 112, 110)
	button("Example", 234, 458, 115, function()
		parts = {}
		for _, id in A.Examples[gun] do
			parts[A.Parts[id].Slot] = id
		end
		draw()
	end)
	button("Reset", 355, 458, 100, function()
		parts = {}
		draw()
	end)
	button("Pin / clear", 462, 458, 158, function()
		compare = not compare and table.clone(parts) or nil
		draw()
	end)
	local help = widget(
		"TextLabel",
		page,
		"Cycle a slot to preview. ADS = time to aim. Ready = delay after sprint.\nLower times and recoil help handling. Strafe = aimed speed. Units are seconds, studs/s and degrees.",
		16,
		505,
		604,
		62
	)
	help.TextWrapped = true
	button("Close", 864, 14, 80, function()
		page.Visible = false
	end)
	game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.B and open.Visible then
			page.Visible = not page.Visible and game:GetService("Players").LocalPlayer:GetAttribute("Locked") == true
			if page.Visible then
				draw()
			end
		end
	end)
	open.Activated:Connect(function()
		page.Visible = game:GetService("Players").LocalPlayer:GetAttribute("Locked") == true
		draw()
	end)
	remote.OnClientEvent:Connect(function(kind, id, build)
		if kind == "OpenLocker" then
			page.Visible = true
			draw()
		elseif kind == "Presets" then
			saved = id
		elseif kind == "Saved" then
			saved[id] = saved[id] or {}
			saved[id][tostring(build.slot)] = build
			page.Visible = false
		end
	end)
	local angle = 0
	Run.RenderStepped:Connect(function(dt)
		open.Visible = training
			or player:GetAttribute("InTraining")
			or player:GetAttribute("InLobby")
			or not root:GetAttribute("RoundActive")
		if not open.Visible then
			page.Visible = false
		end
		if page.Visible then
			local size = gui.AbsoluteSize
			scale.Scale = math.min(size.X / 970, size.Y / 590, 1.3)
			angle += dt * 0.55
			local center = Vector3.new(0, 0.15, -0.55)
			cam.CFrame = CFrame.lookAt(center + Vector3.new(4.7 * math.cos(angle), 1, 4.7 * math.sin(angle)), center)
		end
	end)
	return page
end
]====]
moduleGunsmith.Parent = root
local moduleInventory = Instance.new("ModuleScript")
moduleInventory.Name = "Inventory"
moduleInventory.Source = [====[
local Inventory = {}
function Inventory.migrate(user, legacy, catalog)
	if type(legacy) ~= "table" or legacy.version ~= 1 or type(legacy.owned) ~= "table" then
		return
	end
	local profile = { version = 2, items = {}, applied = {}, crates = {}, earned = {}, opened = {} }
	for cosmetic, owned in legacy.owned do
		if owned ~= true or type(cosmetic) ~= "string" then
			return
		end
		local item = catalog[cosmetic]
		profile.items["legacy/" .. user .. "/" .. cosmetic] = {
			cosmetic = cosmetic,
			tradable = item and item.Tradable == true or false,
			origin = "Legacy",
		}
	end
	return profile
end
-- event is a server-generated completed match/achievement ID. No client grant path.
function Inventory.earn(profile, event, crate)
	if profile.lock or profile.earned[event] then
		return false
	end
	profile.earned[event] = true
	profile.crates[event] = { kind = crate }
	return true
end
-- reward and token must be selected by the server before UpdateAsync retries.
-- Reopening the same crate always returns its original instance.
function Inventory.open(profile, crateId, reward, catalog)
	if profile.opened[crateId] then
		return profile.opened[crateId]
	end
	if profile.lock or not profile.crates[crateId] or not catalog[reward] then
		return
	end
	local id = "crate/" .. crateId
	if profile.items[id] then
		return
	end
	profile.items[id] = { cosmetic = reward, tradable = catalog[reward].Tradable == true, origin = "Earned" }
	profile.opened[crateId] = id
	profile.crates[crateId] = nil
	return id
end
return Inventory
]====]
moduleInventory.Parent = root
local moduleLobby = Instance.new("ModuleScript")
moduleLobby.Name = "Lobby"
moduleLobby.Source = [====[
local Lobby = {}
Lobby.Order = {
	"Duel",
	"Duos",
	"TeamElimination",
	"CasualSecondChance",
	"TeamDeathmatch",
	"KillConfirmed",
	"BombDefusal",
	"PayloadEscort",
	"FreeForAll",
	"Training",
	"Locker",
	"Shop",
}
for _, name in { "TeamElimination", "TeamDeathmatch", "KillConfirmed", "BombDefusal", "PayloadEscort", "FreeForAll" } do
	table.insert(Lobby.Order, name .. "12")
end
local names = {
	TeamElimination = "Team Elimination",
	CasualSecondChance = "Casual Second Chance (payments disabled)",
	TeamDeathmatch = "Team Deathmatch",
	KillConfirmed = "Kill Confirmed",
	BombDefusal = "Bomb Defusal",
	PayloadEscort = "Payload Escort",
	FreeForAll = "Free-for-all",
}
function Lobby.toggle(queue, player, mode)
	if queue[player] == mode then
		queue[player] = nil
	else
		queue[player] = mode
	end
	return queue[player]
end

function Lobby.build(parent, modes, onInteract)
	local hub = Instance.new("Model")
	hub.Name = "DeadshiftLobby"
	hub:SetAttribute("DeadshiftManaged", true)
	local center = Vector3.new(0, 28, 320)
	local cyan = Color3.fromRGB(72, 225, 215)
	local charcoal = Color3.fromRGB(38, 43, 51)
	local function part(name, offset, size, color)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Material = Enum.Material.Metal
		p.Position = center + offset
		p.Size = size
		p.Color = color
		p.Parent = hub
		return p
	end
	local function label(p, text, width)
		local board = Instance.new("BillboardGui")
		board.Size = UDim2.fromOffset(width, 70)
		board.StudsOffset = Vector3.new(0, 4.5, 0)
		board.MaxDistance = 65
		board.Parent = p
		local title = Instance.new("TextLabel")
		title.Size = UDim2.fromScale(1, 1)
		title.BackgroundColor3 = charcoal
		title.BackgroundTransparency = 0.18
		title.TextColor3 = cyan
		title.TextScaled = true
		title.TextWrapped = true
		title.Font = Enum.Font.GothamBold
		title.Text = text
		title.Parent = board
		return title
	end
	part("Concrete floor", Vector3.new(0, -1, 0), Vector3.new(130, 2, 90), charcoal).Material = Enum.Material.Concrete
	for _, side in { -1, 1 } do
		part("Metal wall", Vector3.new(side * 64, 7, 0), Vector3.new(2, 16, 90), charcoal)
		part("End wall", Vector3.new(0, 7, side * 44), Vector3.new(130, 16, 2), charcoal)
	end
	for _, x in { -40, 0, 40 } do
		local beam = part("Service gantry", Vector3.new(x, 17, 0), Vector3.new(1.2, 1.5, 88), charcoal)
		beam.CanCollide = false
		for _, z in { -24, 24 } do
			local fixture =
				part("Work light", Vector3.new(x, 16, z), Vector3.new(0.85, 0.18, 8), Color3.fromRGB(233, 213, 177))
			fixture.Material = Enum.Material.Neon
			fixture.CanCollide = false
			local light = Instance.new("SurfaceLight", fixture)
			light.Face = Enum.NormalId.Bottom
			light.Range = 25
			light.Brightness = 0.65
			light.Color = fixture.Color
		end
	end
	local platform = part("Arrival", Vector3.zero, Vector3.new(18, 1, 12), cyan)
	label(platform, "DEADSHIFT", 300)
	local signs = {}
	for index, id in Lobby.Order do
		local x = -50 + ((index - 1) % 6) * 20
		local z = -27 + math.floor((index - 1) / 6) * 27
		local p = part(id, Vector3.new(x, 3, z), Vector3.new(4, 6, 4), charcoal)
		local strip = part("Signal", Vector3.new(x, 6.15, z), Vector3.new(4, 0.3, 4), cyan)
		strip.Material = Enum.Material.Neon
		local mode = modes[id]
		local base = id:gsub("12$", "")
		local name = (names[base] or base)
			.. (id ~= base and (base == "FreeForAll" and " • 12 players" or " • 6v6") or "")
		signs[id] = {
			title = label(p, name, 150),
			name = name,
			required = mode and (mode.Training and 1 or mode.PerTeam * 2),
		}
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = mode and "Join / leave" or id == "Locker" and "Open locker" or "Browse previews"
		prompt.ObjectText = name
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.MaxActivationDistance = 9
		prompt.Parent = p
		prompt.Triggered:Connect(function(player)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - p.Position).Magnitude <= 12 then
				onInteract(player, id)
			end
		end)
	end
	hub.Parent = parent
	return center + Vector3.yAxis * 4, signs
end

function Lobby.refresh(signs, queue)
	local counts = {}
	for _, id in pairs(queue) do
		counts[id] = (counts[id] or 0) + 1
	end
	for id, sign in pairs(signs) do
		local text = sign.required and string.format("%s / %d queued • Casual", counts[id] or 0, sign.required)
			or id == "Locker" and "Weapons and presets"
			or "Preview catalog"
		sign.title.Text = sign.name .. "\n" .. text
	end
end
return Lobby
]====]
moduleLobby.Parent = root
local moduleLockerFilter = Instance.new("ModuleScript")
moduleLockerFilter.Name = "LockerFilter"
moduleLockerFilter.Source = [====[
return function(name, rarity, query, owned, ownedOnly)
	if ownedOnly and not owned then
		return false
	end
	query = string.lower(query):match("^%s*(.-)%s*$")
	return string.find(string.lower(name .. " " .. (rarity or "")), query, 1, true) ~= nil
end
]====]
moduleLockerFilter.Parent = root
local moduleMatchRules = Instance.new("ModuleScript")
moduleMatchRules.Name = "MatchRules"
moduleMatchRules.Source = [====[
local Rules = {}
function Rules.winner(scores, target, expired)
	local winner, highest, tied = nil, -1, false
	for side, score in pairs(scores) do
		if score > highest then
			winner, highest, tied = side, score, false
		elseif score == highest then
			tied = true
		end
	end
	if highest >= target or expired then
		return tied and "Draw" or winner
	end
	return nil
end

function Rules.escort(blue, red)
	if math.abs(blue.distance - red.distance) > 0.001 then
		return blue.distance > red.distance and "Blue" or "Red"
	end
	if blue.distance == 1 and red.distance == 1 and math.abs(blue.time - red.time) > 0.2 then
		return blue.time < red.time and "Blue" or "Red"
	end
	return "Draw"
end

function Rules.collect(tag, team)
	if tag.consumed or not team then
		return false
	end
	tag.consumed = true
	return team ~= tag.team
end

function Rules.bombResult(attackers, defenders, now, plantDeadline, detonation, defused)
	if defused then
		return "Defense"
	end
	if defenders == 0 or (detonation and now >= detonation) then
		return "Attack"
	end
	if not detonation and (attackers == 0 or now >= plantDeadline) then
		return "Defense"
	end
	return nil
end
function Rules.payloadStep(progress, dt, push, contest, elapsed, limit)
	if push and not contest then
		progress = math.min(1, progress + math.clamp(dt, 0, 0.3) / 65)
	end
	return progress, progress == 1 or elapsed >= limit + 15 or (elapsed >= limit and not push)
end
return Rules
]====]
moduleMatchRules.Parent = root
local moduleMeshIndex = Instance.new("ModuleScript")
moduleMeshIndex.Name = "MeshIndex"
moduleMeshIndex.Source = [====[
-- Generated by art/build.py. Offsets relative to each grip, in studs.
return {
Colors={
Ink="141c2e",
Graphite="344361",
Alloy="8295b2",
Shell="dae5f3",
Ice="b8e6ff",
Pulse="16e2f5",
Brass="ffc359",
Flame="ff5533",
Viridian="47ffbe",
Orchid="bd73ff",
Rose="ff5790",
Black="161127",
White="fff8e4",
Cloth="232337",
},
Wasp={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,0.07600,-0.78000},Sight={0.00000,0.79700,-0.12300},MagazineGrip={0.00000,-0.26000,-0.45000},BarrelStart={0.00000,0.35000,-0.98000},Tip={0.00000,0.35000,-1.33000},Meshes={
{"Body","Ink",{0.00000,0.36375,-0.32500},{0.37800,0.41750,1.31000}},
{"Body","Graphite",{0.00000,0.19000,-0.20000},{0.32500,0.20000,0.89000}},
{"Body","Shell",{0.00000,0.38000,-0.28500},{0.35500,0.32000,1.19000}},
{"Shroud","Shell",{0.00000,0.36000,-0.79500},{0.33000,0.32000,0.37000}},
{"Body","Brass",{0.00000,0.38800,-0.13900},{0.39800,0.03000,0.32800}},
{"Body","Alloy",{0.00000,0.45717,-0.20650},{0.38600,0.28565,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-0.83250},{0.35000,0.15400,0.13800}},
{"Shroud","Brass",{0.00000,0.39800,-0.89000},{0.35200,0.17700,0.03600}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.49000},{0.22320,0.40700,0.52000}},
{"Stock","Ink",{0.00000,0.22700,0.42425},{0.26660,0.50500,0.70850}},
{"Stock","Shell",{0.00000,0.43500,0.48750},{0.26660,0.11000,0.38420}},
{"Stock","Brass",{0.00000,0.25200,0.51850},{0.27590,0.26800,0.29500}},
{"Magazine","Graphite",{0.00000,-0.08000,-0.38900},{0.21900,0.52000,0.44200}},
{"Magazine","Ink",{0.00000,-0.33000,-0.45000},{0.25800,0.08700,0.34700}},
{"Magazine","Alloy",{0.00000,-0.15700,-0.36723},{0.23100,0.29640,0.23454}},
{"Magazine","Brass",{0.00000,-0.25500,-0.45000},{0.23800,0.02800,0.26560}},
{"Barrel","Alloy",{0.00000,0.35000,-1.15500},{0.18159,0.18159,0.43000}},
{"Underbarrel","Graphite",{0.00000,0.14200,-0.79300},{0.27900,0.14500,0.32300}},
{"Muzzle","Ink",{0.00000,0.35000,-1.33000},{0.25307,0.25307,0.21000}},
{"Muzzle","Brass",{0.00000,0.35000,-1.39600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.62100,-0.12300},{0.21200,0.06600,0.25000}},
{"Optic","Graphite",{0.00000,0.79700,-0.12300},{0.35292,0.35292,0.16700}},
{"Optic","Brass",{0.00000,0.79700,-0.12300},{0.36216,0.36216,0.19066}},
{"Module","Ink",{0.22000,0.38500,-0.77000},{0.11500,0.11000,0.34000}},
{"Module","Brass",{0.22000,0.38500,-0.93500},{0.12000,0.09400,0.03400}},
}},
Raptor={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,-0.04800,-0.98700},Sight={0.00000,0.79700,-0.12300},MagazineGrip={0.00000,-0.41000,-0.45000},BarrelStart={0.00000,0.35000,-1.40000},Tip={0.00000,0.35000,-1.94000},Meshes={
{"Body","Ink",{0.00000,0.36375,-0.53500},{0.37800,0.41750,1.73000}},
{"Body","Graphite",{0.00000,0.19000,-0.20000},{0.32500,0.20000,0.89000}},
{"Body","Shell",{0.00000,0.38000,-0.28500},{0.35500,0.32000,1.19000}},
{"Shroud","Shell",{0.00000,0.36000,-1.00500},{0.33000,0.32000,0.79000}},
{"Body","Pulse",{0.00000,0.38800,-0.13900},{0.39800,0.03000,0.32800}},
{"Body","Alloy",{0.00000,0.45717,-0.20650},{0.38600,0.28565,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-1.00500},{0.35000,0.15400,0.48300}},
{"Shroud","Pulse",{0.00000,0.39800,-1.31000},{0.35200,0.17700,0.03600}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.64500},{0.22320,0.40700,0.83000}},
{"Stock","Ink",{0.00000,0.22700,1.04000},{0.26660,0.50500,0.09700}},
{"Stock","Shell",{0.00000,0.43500,0.64250},{0.26660,0.11000,0.61980}},
{"Stock","Pulse",{0.00000,0.25600,0.95500},{0.27590,0.26000,0.04200}},
{"Magazine","Graphite",{0.00000,-0.15500,-0.38900},{0.21900,0.67000,0.44200}},
{"Magazine","Ink",{0.00000,-0.48000,-0.45000},{0.25800,0.08700,0.34700}},
{"Magazine","Alloy",{0.00000,-0.23200,-0.36723},{0.23100,0.38190,0.23454}},
{"Magazine","Pulse",{0.00000,-0.40500,-0.45000},{0.23800,0.02800,0.26560}},
{"Barrel","Alloy",{0.00000,0.35000,-1.67000},{0.18159,0.18159,0.62000}},
{"Underbarrel","Graphite",{0.00000,-0.01625,-1.10175},{0.27900,0.46150,0.54550}},
{"Underbarrel","Pulse",{0.00000,-0.14100,-0.94700},{0.19300,0.04500,0.15900}},
{"Stock","Alloy",{0.00000,0.09300,0.63300},{0.20500,0.25000,0.47300}},
{"Muzzle","Ink",{0.00000,0.35000,-1.94000},{0.25307,0.25307,0.21000}},
{"Muzzle","Pulse",{0.00000,0.35000,-2.00600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.62100,-0.12300},{0.21200,0.06600,0.25000}},
{"Optic","Graphite",{0.00000,0.79700,-0.12300},{0.35292,0.35292,0.16700}},
{"Optic","Pulse",{0.00000,0.79700,-0.12300},{0.36216,0.36216,0.19066}},
{"Module","Ink",{0.22000,0.38500,-1.19000},{0.11500,0.11000,0.34000}},
{"Module","Pulse",{0.22000,0.38500,-1.35500},{0.12000,0.09400,0.03400}},
}},
Breach={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,0.07600,-1.32000},Sight={0.00000,0.79700,-0.12300},MagazineGrip={0.00000,-0.25000,-0.45000},BarrelStart={0.00000,0.35000,-1.52000},Tip={0.00000,0.35000,-1.90000},Meshes={
{"Body","Ink",{0.00000,0.36375,-0.59500},{0.42800,0.41750,1.85000}},
{"Body","Graphite",{0.00000,0.33000,-0.16250},{0.44000,0.48000,0.96500}},
{"Body","Shell",{0.00000,0.38000,-0.28500},{0.40500,0.32000,1.19000}},
{"Shroud","Shell",{0.00000,0.36000,-1.06500},{0.38000,0.32000,0.91000}},
{"Body","Flame",{0.00000,0.30850,-0.07400},{0.44800,0.18900,0.46200}},
{"Body","Alloy",{0.00000,0.45717,-0.20650},{0.43600,0.28565,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-1.06250},{0.40000,0.15400,0.59800}},
{"Shroud","Flame",{0.00000,0.39800,-1.43000},{0.40200,0.17700,0.03600}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.67000},{0.25920,0.40700,0.88000}},
{"Stock","Ink",{0.00000,0.22700,1.09000},{0.30960,0.50500,0.09700}},
{"Stock","Shell",{0.00000,0.43500,0.66750},{0.30960,0.11000,0.65780}},
{"Stock","Flame",{0.00000,0.25600,1.00500},{0.32040,0.26000,0.04200}},
{"Magazine","Graphite",{0.00000,-0.07500,-0.46250},{0.21900,0.51000,0.34500}},
{"Magazine","Ink",{0.00000,-0.32000,-0.45000},{0.25800,0.08700,0.34700}},
{"Magazine","Alloy",{0.00000,-0.15200,-0.40913},{0.23100,0.29070,0.17925}},
{"Magazine","Flame",{0.00000,-0.24500,-0.45000},{0.23800,0.02800,0.26560}},
{"Barrel","Alloy",{0.00000,0.35000,-1.71000},{0.18159,0.18159,0.46000}},
{"Barrel","Graphite",{0.00000,0.16800,-1.67200},{0.16807,0.16807,0.34200}},
{"Underbarrel","Ink",{0.00000,0.12800,-1.12400},{0.36500,0.20000,0.63000}},
{"Underbarrel","Graphite",{0.00000,0.13300,-1.11750},{0.38900,0.20900,0.52100}},
{"Muzzle","Ink",{0.00000,0.35000,-1.90000},{0.25307,0.25307,0.21000}},
{"Muzzle","Flame",{0.00000,0.35000,-1.96600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.62100,-0.12300},{0.21200,0.06600,0.25000}},
{"Optic","Graphite",{0.00000,0.79700,-0.12300},{0.35292,0.35292,0.16700}},
{"Optic","Flame",{0.00000,0.79700,-0.12300},{0.36216,0.36216,0.19066}},
{"Module","Ink",{0.24500,0.38500,-1.31000},{0.11500,0.11000,0.34000}},
{"Module","Flame",{0.24500,0.38500,-1.47500},{0.12000,0.09400,0.03400}},
}},
Atlas={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,0.07600,-1.46000},Sight={0.00000,0.79700,0.12200},MagazineGrip={0.00000,-0.63000,-0.45000},BarrelStart={0.00000,0.35000,-1.66000},Tip={0.00000,0.35000,-2.22000},Meshes={
{"Body","Ink",{0.00000,0.48450,-0.66500},{0.54000,0.65900,1.99000}},
{"Body","Graphite",{0.00000,0.40150,-0.39975},{0.57700,0.62300,1.28950}},
{"Body","Shell",{0.00000,0.50150,-0.48500},{0.56400,0.56300,1.59000}},
{"Shroud","Shell",{0.00000,0.36000,-1.13500},{0.48000,0.32000,1.05000}},
{"Body","Viridian",{0.00000,0.53425,-0.42400},{0.59100,0.32250,0.89800}},
{"Body","Alloy",{0.00000,0.45717,-0.20650},{0.53600,0.28565,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-1.12000},{0.50000,0.15400,0.71300}},
{"Shroud","Viridian",{0.00000,0.39800,-1.57000},{0.50200,0.17700,0.03600}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.69500},{0.33120,0.40700,0.93000}},
{"Stock","Ink",{0.00000,0.22700,1.14000},{0.39560,0.50500,0.09700}},
{"Stock","Shell",{0.00000,0.43500,0.69250},{0.39560,0.11000,0.69580}},
{"Stock","Viridian",{0.00000,0.25600,1.05500},{0.40940,0.26000,0.04200}},
{"Magazine","Graphite",{0.00000,-0.26500,-0.46250},{0.53500,0.89000,0.57500}},
{"Magazine","Ink",{0.00000,-0.38750,-0.45000},{0.57500,0.71200,0.57700}},
{"Magazine","Alloy",{0.00000,-0.34200,-0.40913},{0.54700,0.50730,0.17925}},
{"Magazine","Viridian",{0.00000,-0.37200,-0.45000},{0.58100,0.53400,0.45650}},
{"Barrel","Alloy",{0.00000,0.35000,-1.94000},{0.18159,0.18159,0.64000}},
{"Underbarrel","Graphite",{0.00000,0.14200,-1.47300},{0.41400,0.14500,0.32300}},
{"Barrel","Ink",{0.00000,0.35000,-1.81600},{0.26080,0.26080,0.35200}},
{"Muzzle","Ink",{0.00000,0.35000,-2.22000},{0.25307,0.25307,0.21000}},
{"Muzzle","Viridian",{0.00000,0.35000,-2.28600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.62100,0.12200},{0.21200,0.06600,0.25000}},
{"Optic","Graphite",{0.00000,0.79700,0.12200},{0.35292,0.35292,0.16700}},
{"Optic","Viridian",{0.00000,0.79700,0.12200},{0.36216,0.36216,0.19066}},
{"Module","Ink",{0.29500,0.38500,-1.45000},{0.11500,0.11000,0.34000}},
{"Module","Viridian",{0.29500,0.38500,-1.61500},{0.12000,0.09400,0.03400}},
}},
Longshot={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,0.07600,-1.35000},Sight={0.00000,0.79700,-0.12300},MagazineGrip={0.00000,-0.25000,-0.45000},BarrelStart={0.00000,0.35000,-1.55000},Tip={0.00000,0.35000,-2.72000},Meshes={
{"Body","Ink",{0.00000,0.36375,-0.61000},{0.37800,0.41750,1.88000}},
{"Body","Graphite",{0.00000,0.19000,-0.20000},{0.32500,0.20000,0.89000}},
{"Body","Shell",{0.00000,0.38000,-0.28500},{0.35500,0.32000,1.19000}},
{"Shroud","Shell",{0.00000,0.29125,-1.09550},{0.38000,0.45750,0.97100}},
{"Body","Orchid",{0.00000,0.38800,-0.13900},{0.39800,0.03000,0.32800}},
{"Body","Alloy",{0.00000,0.42550,-0.20650},{0.39000,0.34900,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-1.12000},{0.35000,0.15400,0.71300}},
{"Shroud","Orchid",{0.00000,0.27400,-1.26800},{0.39000,0.42500,0.42000}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.77000},{0.22320,0.40700,1.08000}},
{"Stock","Ink",{0.00000,0.22700,1.29000},{0.26660,0.50500,0.09700}},
{"Stock","Shell",{0.00000,0.43500,0.76750},{0.26660,0.11000,0.80980}},
{"Stock","Orchid",{0.00000,0.25600,1.20500},{0.27590,0.26000,0.04200}},
{"Stock","Black",{0.00000,0.51600,0.75600},{0.22000,0.08000,0.53800}},
{"Magazine","Graphite",{0.00000,-0.07500,-0.46250},{0.21900,0.51000,0.34500}},
{"Magazine","Ink",{0.00000,-0.32000,-0.45000},{0.25800,0.08700,0.34700}},
{"Magazine","Alloy",{0.00000,-0.15200,-0.40913},{0.23100,0.29070,0.17925}},
{"Magazine","Orchid",{0.00000,-0.24500,-0.45000},{0.23800,0.02800,0.26560}},
{"Barrel","Alloy",{0.00000,0.35000,-2.13500},{0.18159,0.18159,1.25000}},
{"Underbarrel","Graphite",{0.00000,0.14200,-1.36300},{0.27900,0.14500,0.32300}},
{"Shroud","Graphite",{0.00000,0.29100,-1.03950},{0.36900,0.47000,1.61900}},
{"Barrel","Ink",{0.00000,0.35000,-2.05800},{0.22989,0.22989,0.36900}},
{"Muzzle","Ink",{0.00000,0.35000,-2.72000},{0.25307,0.25307,0.21000}},
{"Muzzle","Orchid",{0.00000,0.35000,-2.78600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.79700,-0.12300},{0.42958,0.42958,1.32320}},
{"Optic","Graphite",{0.00000,0.79700,-0.12300},{0.37466,0.37466,1.02000}},
{"Optic","Orchid",{0.00000,0.79700,-0.12300},{0.38447,0.38447,1.02660}},
{"Optic","Alloy",{0.00000,0.95000,-0.12300},{0.42600,0.13909,0.13909}},
{"Module","Ink",{0.22000,0.38500,-1.34000},{0.11500,0.11000,0.34000}},
{"Module","Orchid",{0.22000,0.38500,-1.50500},{0.12000,0.09400,0.03400}},
}},
Falcon={RightGrip={0.00000,0.00000,0.00000},LeftGrip={0.00000,0.07600,-1.22000},Sight={0.00000,0.79700,-0.12300},MagazineGrip={0.00000,-0.35000,-0.45000},BarrelStart={0.00000,0.35000,-1.42000},Tip={0.00000,0.35000,-2.29000},Meshes={
{"Body","Ink",{0.00000,0.36375,-0.54500},{0.37800,0.41750,1.75000}},
{"Body","Graphite",{0.00000,0.19000,-0.20000},{0.32500,0.20000,0.89000}},
{"Body","Shell",{0.00000,0.38000,-0.28500},{0.35500,0.32000,1.19000}},
{"Shroud","Shell",{0.00000,0.36000,-1.01500},{0.33000,0.32000,0.81000}},
{"Body","Rose",{0.00000,0.38800,-0.13900},{0.39800,0.03000,0.32800}},
{"Body","Alloy",{0.00000,0.42025,-0.20650},{0.39000,0.35950,0.91500}},
{"Shroud","Ink",{0.00000,0.32500,-1.00500},{0.35000,0.15400,0.48300}},
{"Shroud","Rose",{0.00000,0.39800,-1.33000},{0.35200,0.17700,0.03600}},
{"Grip","Ink",{0.00000,-0.09300,0.04250},{0.21000,0.50600,0.37800}},
{"Grip","Graphite",{0.00000,-0.10000,0.04450},{0.20400,0.31000,0.24200}},
{"Stock","Graphite",{0.00000,0.22650,0.72000},{0.22320,0.40700,0.98000}},
{"Stock","Ink",{0.00000,0.09175,0.70325},{0.26660,0.77550,1.07050}},
{"Stock","Shell",{0.00000,0.43500,0.71750},{0.26660,0.11000,0.73380}},
{"Stock","Rose",{0.00000,0.21800,0.94150},{0.27590,0.33600,0.36900}},
{"Stock","Black",{0.00000,0.51600,0.70600},{0.22000,0.08000,0.48800}},
{"Magazine","Graphite",{0.00000,-0.12500,-0.46250},{0.21900,0.61000,0.34500}},
{"Magazine","Ink",{0.00000,-0.42000,-0.45000},{0.25800,0.08700,0.34700}},
{"Magazine","Alloy",{0.00000,-0.20200,-0.40913},{0.23100,0.34770,0.17925}},
{"Magazine","Rose",{0.00000,-0.34500,-0.45000},{0.23800,0.02800,0.26560}},
{"Barrel","Alloy",{0.00000,0.35000,-1.85500},{0.18159,0.18159,0.95000}},
{"Underbarrel","Graphite",{0.00000,0.14200,-1.23300},{0.27900,0.14500,0.32300}},
{"Muzzle","Ink",{0.00000,0.35000,-2.29000},{0.25307,0.25307,0.21000}},
{"Muzzle","Rose",{0.00000,0.35000,-2.35600},{0.25887,0.25887,0.02500}},
{"Optic","Ink",{0.00000,0.79700,-0.12300},{0.42958,0.42958,0.94504}},
{"Optic","Graphite",{0.00000,0.79700,-0.12300},{0.37466,0.37466,0.69400}},
{"Optic","Rose",{0.00000,0.79700,-0.12300},{0.38447,0.38447,0.70712}},
{"Optic","Alloy",{0.00000,0.95000,-0.12300},{0.42600,0.13909,0.13909}},
{"Module","Ink",{0.22000,0.38500,-1.21000},{0.11500,0.11000,0.34000}},
{"Module","Rose",{0.22000,0.38500,-1.37500},{0.12000,0.09400,0.03400}},
}},
DaggerL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.00000,-0.94000},{0.07200,0.30600,1.12000}},
{"Edge","Ice",{0.00000,-0.07832,-0.94000},{0.01700,0.14935,1.12000}},
{"Rune","Pulse",{0.00000,0.04697,-0.94000},{0.07500,0.08965,1.12000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Pulse",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Pulse",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
DaggerR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.00000,-0.94000},{0.07200,0.30600,1.12000}},
{"Edge","Ice",{0.00000,-0.07832,-0.94000},{0.01700,0.14935,1.12000}},
{"Rune","Pulse",{0.00000,0.04697,-0.94000},{0.07500,0.08965,1.12000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Pulse",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Pulse",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
ButterflyL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.01550,-0.87250},{0.07200,0.21700,0.98500}},
{"Edge","Ice",{0.00000,0.00818,-0.87250},{0.01700,0.20235,0.98500}},
{"Rune","Rose",{0.00000,0.07799,-0.87250},{0.07500,0.07601,0.98500}},
{"Grip","Graphite",{0.00000,-0.07900,-0.00000},{0.14200,0.11100,0.73200}},
{"Grip","Ink",{0.00000,-0.07900,0.09200},{0.15000,0.06837,0.41037}},
{"Grip","Rose",{0.00000,0.00000,0.06241},{0.25694,0.25694,0.57918}},
{"Hinge","Graphite",{0.00000,0.07900,-0.00000},{0.14200,0.11100,0.73200}},
{"Hinge","Ink",{0.00000,0.07900,0.09200},{0.15000,0.06837,0.41037}},
{"Hinge","Rose",{0.00000,0.07900,-0.19300},{0.15000,0.06837,0.06837}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Rose",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
{"Guard","Ice",{-0.11300,0.00000,-0.34700},{0.03200,0.05374,0.05374}},
}},
ButterflyR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.01550,-0.87250},{0.07200,0.21700,0.98500}},
{"Edge","Ice",{0.00000,0.00818,-0.87250},{0.01700,0.20235,0.98500}},
{"Rune","Rose",{0.00000,0.07799,-0.87250},{0.07500,0.07601,0.98500}},
{"Grip","Graphite",{0.00000,-0.07900,-0.00000},{0.14200,0.11100,0.73200}},
{"Grip","Ink",{0.00000,-0.07900,0.09200},{0.15000,0.06837,0.41037}},
{"Grip","Rose",{0.00000,0.00000,0.06241},{0.25694,0.25694,0.57918}},
{"Hinge","Graphite",{0.00000,0.07900,-0.00000},{0.14200,0.11100,0.73200}},
{"Hinge","Ink",{0.00000,0.07900,0.09200},{0.15000,0.06837,0.41037}},
{"Hinge","Rose",{0.00000,0.07900,-0.19300},{0.15000,0.06837,0.06837}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Rose",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
{"Guard","Ice",{0.11300,0.00000,-0.34700},{0.03200,0.05374,0.05374}},
}},
KarambitL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.20350,-0.69200},{0.07200,0.67700,0.62400}},
{"Edge","Ice",{0.00000,0.19831,-0.69200},{0.01700,0.66662,0.62400}},
{"Rune","Flame",{0.00000,0.29883,-0.69200},{0.07500,0.48155,0.62400}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Ice",{0.00000,0.00000,0.44800},{0.10200,0.33151,0.33151}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Flame",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
{"Guard","Ice",{-0.11300,0.00000,-0.34700},{0.03200,0.05374,0.05374}},
}},
KarambitR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.20350,-0.69200},{0.07200,0.67700,0.62400}},
{"Edge","Ice",{0.00000,0.19831,-0.69200},{0.01700,0.66662,0.62400}},
{"Rune","Flame",{0.00000,0.29883,-0.69200},{0.07500,0.48155,0.62400}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Ice",{0.00000,0.00000,0.44800},{0.10200,0.33151,0.33151}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Flame",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
{"Guard","Ice",{0.11300,0.00000,-0.34700},{0.03200,0.05374,0.05374}},
}},
TantoL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.01200,-0.94350},{0.07200,0.30600,1.12700}},
{"Edge","Ice",{0.00000,-0.00342,-0.94350},{0.01700,0.27516,1.12700}},
{"Rune","Viridian",{0.00000,0.10272,-0.94350},{0.07500,0.08417,1.12700}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Viridian",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Viridian",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
TantoR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.01200,-0.94350},{0.07200,0.30600,1.12700}},
{"Edge","Ice",{0.00000,-0.00342,-0.94350},{0.01700,0.27516,1.12700}},
{"Rune","Viridian",{0.00000,0.10272,-0.94350},{0.07500,0.08417,1.12700}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Viridian",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Viridian",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
ReaperL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.15200,-0.78300},{0.07200,0.62800,0.80600}},
{"Edge","Ice",{0.00000,0.14681,-0.78300},{0.01700,0.61762,0.80600}},
{"Rune","Rose",{0.00000,0.26233,-0.78300},{0.07500,0.40254,0.80600}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Rose",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.65000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Rose",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
ReaperR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Alloy",{0.00000,0.15200,-0.78300},{0.07200,0.62800,0.80600}},
{"Edge","Ice",{0.00000,0.14681,-0.78300},{0.01700,0.61762,0.80600}},
{"Rune","Rose",{0.00000,0.26233,-0.78300},{0.07500,0.40254,0.80600}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Rose",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.65000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Rose",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
PhantomL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.02750,-1.01500},{0.07200,0.29300,1.27000}},
{"Edge","Ice",{0.00000,0.02054,-1.01500},{0.01700,0.27908,1.27000}},
{"Rune","Orchid",{0.00000,0.07754,-1.01500},{0.07500,0.17572,1.27000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Orchid",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Orchid",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
PhantomR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.02750,-1.01500},{0.07200,0.29300,1.27000}},
{"Edge","Ice",{0.00000,0.02054,-1.01500},{0.01700,0.27908,1.27000}},
{"Rune","Orchid",{0.00000,0.07754,-1.01500},{0.07500,0.17572,1.27000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Orchid",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Orchid",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
CrystalL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.00000,-0.91100},{0.07200,0.48200,1.06200}},
{"Edge","Ice",{0.00000,-0.12232,-0.91100},{0.01700,0.23735,1.06200}},
{"Rune","Pulse",{0.00000,0.07338,-0.91100},{0.07500,0.14245,1.06200}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Pulse",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Pulse",{0.00000,0.00000,-0.53309},{0.22800,0.60600,0.49381}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
CrystalR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.00000,-0.91100},{0.07200,0.48200,1.06200}},
{"Edge","Ice",{0.00000,-0.12232,-0.91100},{0.01700,0.23735,1.06200}},
{"Rune","Pulse",{0.00000,0.07338,-0.91100},{0.07500,0.14245,1.06200}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Pulse",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Pulse",{0.00000,0.00000,-0.53309},{0.22800,0.60600,0.49381}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
KunaiL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.00000,-0.76500},{0.07200,0.44200,0.77000}},
{"Edge","Ice",{0.00000,-0.11306,-0.76500},{0.01700,0.21589,0.77000}},
{"Rune","Flame",{0.00000,0.06780,-0.76500},{0.07500,0.12959,0.77000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Ice",{0.00000,0.00000,0.44800},{0.10200,0.33151,0.33151}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Flame",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
KunaiR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.00000,-0.76500},{0.07200,0.44200,0.77000}},
{"Edge","Ice",{0.00000,-0.11306,-0.76500},{0.01700,0.21589,0.77000}},
{"Rune","Flame",{0.00000,0.06780,-0.76500},{0.07500,0.12959,0.77000}},
{"Grip","Cloth",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Graphite",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Ice",{0.00000,0.00000,0.44800},{0.10200,0.33151,0.33151}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
{"Guard","Flame",{0.00000,0.00000,-0.34700},{0.22800,0.12162,0.12162}},
}},
CelestialL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.05450,-0.99000},{0.07200,0.43300,1.22000}},
{"Edge","Brass",{0.00000,0.02290,-0.99000},{0.01700,0.36981,1.22000}},
{"Rune","Brass",{0.00000,0.12071,-0.99000},{0.07500,0.18218,1.22000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Brass",{0.00000,0.00000,0.07250},{0.25694,0.25694,0.55900}},
{"Guard","Brass",{-0.00750,0.00000,-0.53000},{0.24300,0.65000,0.50000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
CelestialR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Graphite",{0.00000,0.05450,-0.99000},{0.07200,0.43300,1.22000}},
{"Edge","Brass",{0.00000,0.02290,-0.99000},{0.01700,0.36981,1.22000}},
{"Rune","Brass",{0.00000,0.12071,-0.99000},{0.07500,0.18218,1.22000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Brass",{0.00000,0.00000,0.07250},{0.25694,0.25694,0.55900}},
{"Guard","Brass",{0.00750,0.00000,-0.53000},{0.24300,0.65000,0.50000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
ObsidianL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Black",{0.00000,0.03700,-0.90000},{0.07200,0.43800,1.04000}},
{"Edge","Ice",{0.00000,-0.04046,-0.90000},{0.01700,0.28308,1.04000}},
{"Rune","Orchid",{0.00000,0.10543,-0.90000},{0.07500,0.12594,1.04000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Ice",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Orchid",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{-0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Orchid",{0.00000,0.00000,-0.53309},{0.22800,0.60600,0.49381}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
ObsidianR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Black",{0.00000,0.03700,-0.90000},{0.07200,0.43800,1.04000}},
{"Edge","Ice",{0.00000,-0.04046,-0.90000},{0.01700,0.28308,1.04000}},
{"Rune","Orchid",{0.00000,0.10543,-0.90000},{0.07500,0.12594,1.04000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Ice",{0.00000,0.00000,0.01000},{0.19898,0.19898,0.43400}},
{"Grip","Orchid",{0.00000,0.00000,0.32600},{0.25694,0.25694,0.05200}},
{"Guard","Ice",{0.02525,0.00000,-0.40500},{0.20750,0.43000,0.25000}},
{"Guard","Orchid",{0.00000,0.00000,-0.53309},{0.22800,0.60600,0.49381}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
SovereignL={LeftGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Black",{0.00000,0.00000,-1.01000},{0.07200,0.44600,1.26000}},
{"Edge","Brass",{0.00000,-0.11296,-1.01000},{0.01700,0.22008,1.26000}},
{"Rune","Brass",{0.00000,0.06776,-1.01000},{0.07500,0.13208,1.26000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Brass",{0.00000,0.00000,0.07250},{0.25694,0.25694,0.55900}},
{"Guard","Brass",{-0.00750,0.00000,-0.53000},{0.24300,0.65000,0.50000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
SovereignR={RightGrip={0.00000,0.00000,0.00000},Pivot={0.00000,0.00000,-0.34700},Meshes={
{"Blade","Black",{0.00000,0.00000,-1.01000},{0.07200,0.44600,1.26000}},
{"Edge","Brass",{0.00000,-0.11296,-1.01000},{0.01700,0.22008,1.26000}},
{"Rune","Brass",{0.00000,0.06776,-1.01000},{0.07500,0.13208,1.26000}},
{"Grip","Black",{0.00000,0.00000,0.00500},{0.23976,0.19661,0.71000}},
{"Grip","Brass",{0.00000,0.00000,0.07250},{0.25694,0.25694,0.55900}},
{"Guard","Brass",{0.00750,0.00000,-0.53000},{0.24300,0.65000,0.50000}},
{"Guard","Ink",{0.00000,0.00000,-0.34700},{0.21000,0.21988,0.21988}},
}},
GauntletL={Wrist={-0.09200,-0.01500,0.15100},Meshes={
{"Palm","Cloth",{-0.02650,0.00900,-0.00000},{0.38800,0.35700,0.36600}},
{"Palm","Graphite",{-0.16625,-0.03550,-0.00000},{0.17150,0.30100,0.36600}},
{"Palm","Pulse",{-0.25300,0.00000,0.00250},{0.01100,0.03400,0.14900}},
{"Palm","Ink",{0.00475,-0.03100,-0.00575},{0.36650,0.35900,0.37350}},
{"Sleeve","Cloth",{0.00000,0.00000,0.50000},{0.37281,0.39200,1.00000}},
{"Sleeve","Ink",{0.00000,0.00000,0.20600},{0.40895,0.43000,0.20200}},
{"Sleeve","Pulse",{0.00000,0.00000,0.26300},{0.41276,0.43400,0.02000}},
{"Sleeve","Graphite",{0.00000,0.00000,0.60000},{0.40135,0.42200,0.43200}},
}},
GauntletR={Wrist={0.09200,-0.01500,0.15100},Meshes={
{"Palm","Cloth",{0.02650,0.00900,-0.00000},{0.38800,0.35700,0.36600}},
{"Palm","Graphite",{0.16625,-0.03550,-0.00000},{0.17150,0.30100,0.36600}},
{"Palm","Pulse",{0.25300,0.00000,0.00250},{0.01100,0.03400,0.14900}},
{"Palm","Ink",{-0.00475,-0.03100,-0.00575},{0.36650,0.35900,0.37350}},
{"Sleeve","Cloth",{0.00000,0.00000,0.50000},{0.37281,0.39200,1.00000}},
{"Sleeve","Ink",{0.00000,0.00000,0.20600},{0.40895,0.43000,0.20200}},
{"Sleeve","Pulse",{0.00000,0.00000,0.26300},{0.41276,0.43400,0.02000}},
{"Sleeve","Graphite",{0.00000,0.00000,0.60000},{0.40135,0.42200,0.43200}},
}},
}
]====]
moduleMeshIndex.Parent = root
local moduleMeshLibrary = Instance.new("ModuleScript")
moduleMeshLibrary.Name = "MeshLibrary"
moduleMeshLibrary.Source = [====[
-- Geometry is imported in Edit mode. Never accept asset references from remotes.
local index = require(script.Parent.MeshIndex)
local Registry = require(script.Parent.AssetRegistry)
local library = {}
local storage = game:GetService("ReplicatedStorage")
local classes = { SMG = "Wasp", AR = "Raptor", Shotgun = "Breach", LMG = "Atlas", Sniper = "Longshot", DMR = "Falcon" }
function library.id(class)
	return classes[class]
end
local styles =
	{ "Dagger", "Butterfly", "Karambit", "Tanto", "Reaper", "Phantom", "Crystal", "Kunai", "Celestial", "Obsidian" }
local function vector(row)
	return Vector3.new(table.unpack(row))
end

local function templates(label)
	local folder = storage:FindFirstChild("DeadshiftArt")
	local data = index[label]
	if not folder or not data then
		return
	end
	local kit = folder:FindFirstChild(Registry.approved(label) or "")
		or folder:FindFirstChild((data.Pivot or data.Wrist) and label:sub(1, -2) or label)
	if not kit then
		return
	end
	local found = {}
	for i, row in data.Meshes do
		local name = label .. "_" .. row[1] .. "_" .. row[2]
		local part = kit:FindFirstChild(name)
		if not part or not part:IsA("MeshPart") or not part.Archivable then
			return
		end
		found[i] = part
	end
	return found
end

-- Scale whole component groups about their common mount, never individual centres.
local function fit(role, data, parts, g)
	local x, y, z, dy, dz = 1, 1, 1, 0, 0
	local tube = ({ Short = 0.61, Long = 1.42, Heavy = 1.08, Light = 0.87 })[parts.Barrel] or 1
	if role == "Body" and g and g.Class == "LMG" then
		-- Leave the centre of the sight clear of the raised Atlas fairing.
		y = 0.81
	elseif role == "Grip" then
		x = ({ Sprint = 0.89, Quickdraw = 0.95, Precision = 1.08, Stability = 1.15 })[parts.Grip] or 1
	elseif role == "Barrel" then
		z = tube
		dz = data.BarrelStart[3] * (1 - z)
		if parts.Barrel == "Heavy" then
			x = 1.19
		end
	elseif role == "Muzzle" then
		z = ({ Brake = 1.3, Compensator = 1.6, ["Light tip"] = 0.71 })[parts.Muzzle] or 1
		dz = data.Tip[3] * (1 - z) + (data.Tip[3] - data.BarrelStart[3]) * (tube - 1)
	elseif role == "Magazine" then
		y = ({ Extended = 1.26, Fast = 0.85, Slim = 0.9 })[parts.Magazine] or 1
		dy = 0.18 * (1 - y)
	elseif role == "Stock" then
		z = ({ Collapsed = 0.43, Mobile = 0.84, ["Heavy stock"] = 1.1, ["Light stock"] = 0.91 })[parts.Stock] or 1
		dz = 0.23 * (1 - z)
	elseif role == "Underbarrel" then
		y = ({ Vertical = 2.4, Angled = 1.8, Handguard = 1.1, Tactical = 1.45 })[parts.Underbarrel] or 1
		dy = 0.21 * (1 - y)
	elseif role == "Optic" then
		if not parts.Optic then
			return
		end
		local base = ({ Sniper = 1.02, DMR = 0.694 })[g.Class] or 0.167
		z = (0.12 + 0.119 * g.Zoom) / base
		dz = data.Sight[3] * (1 - z)
	elseif role == "Module" then
		if not parts.Module then
			return
		end
		if parts.Module == "Align" then
			y = 1.22
			dy = -0.085
		end
	end
	return Vector3.new(x, y, z), Vector3.new(0, dy, dz)
end

local patterns = {
	gun1 = "Carbon",
	blade1 = "Carbon",
	gun17 = "Damascus",
	gun6 = "Crimson",
	blade3 = "Crimson",
	gun11 = "Engraved",
	blade4 = "Engraved",
	gun8 = "Iridescent",
	blade6 = "Iridescent",
	gun10 = "Obsidian",
	blade5 = "Obsidian",
	gun14 = "Galaxy",
	blade9 = "Galaxy",
	gun9 = "Frost",
	blade7 = "Frost",
	gun13 = "Molten",
	blade8 = "Molten",
}
local function draw(label, parent, hand, frame, tint, accent, parts, g, finish)
	local patternsFolder = storage:FindFirstChild("DeadshiftFinishes")
	local name = finish and (patterns[finish] or (finish:match("^sovereign") and "Sovereign"))
	local surface = name and patternsFolder and patternsFolder:FindFirstChild(name)
	local source = templates(label)
	if not source then
		return
	end
	local data = index[label]
	local groups = {}
	for i, template in source do
		local row = data.Meshes[i]
		local role, material = row[1], row[2]
		local scale, offset = fit(role, data, parts, g)
		if not scale then
			continue
		end
		local part = template:Clone()
		part:ClearAllChildren()
		part.TextureID = ""
		part.Name = role
		part.Anchored = not hand
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		part.Transparency = 0
		part.Size = vector(row[4]) * scale
		local color = Color3.fromHex(index.Colors[material])
		if material == "Shell" or role == "Blade" then
			color = tint or color
		end
		if
			accent
			and (
				material == "Pulse"
				or material == "Viridian"
				or material == "Rose"
				or material == "Flame"
				or material == "Orchid"
				or material == "Brass"
				or role == "Edge"
			)
		then
			color = accent
		end
		part.Material = material == "Cloth" and Enum.Material.Fabric or Enum.Material.Metal
		part.Color = color
		if surface and surface:IsA("SurfaceAppearance") and (material == "Shell" or role == "Blade") then
			surface:Clone().Parent = part
			part.Color = Color3.new(1, 1, 1)
		end
		part.CFrame = (hand and hand.CFrame or CFrame.identity) * frame * CFrame.new(vector(row[3]) * scale + offset)
		if hand then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
		end
		part.Parent = parent
		groups[role] = groups[role] or {}
		table.insert(groups[role], part)
	end
	return data, groups
end

function library.gun(parent, hand, frame, g, parts, color, accent, finish)
	local data = draw(classes[g.Class], parent, hand, frame, color, accent, parts, g, finish)
	if not data then
		return
	end
	local magScale, magOffset = fit("Magazine", data, parts, g)
	local gripScale, gripOffset = fit("Underbarrel", data, parts, g)
	return {
		Left = vector(data.LeftGrip) * gripScale + gripOffset,
		Right = vector(data.RightGrip),
		Sight = parts.Optic and data.Sight[2] or 0.70,
		Magazine = vector(data.MagazineGrip) * magScale + magOffset,
	}
end
function library.knife(parent, hand, frame, look, side, color, accent, finish)
	local style = look.Crown and "Sovereign" or styles[look.Shape]
	local data = draw(style .. side, parent, hand, frame, color, accent, {}, nil, finish)
	if data then
		return vector(data.Pivot)
	end
	return nil
end
function library.arm(parent, side)
	local data, groups = draw("Gauntlet" .. side, parent, nil, CFrame.identity, nil, nil, {})
	if data then
		return vector(data.Wrist), groups.Sleeve
	end
	return nil, nil
end
return library
]====]
moduleMeshLibrary.Parent = root
local moduleModels = Instance.new("ModuleScript")
moduleModels.Name = "Models"
moduleModels.Source = [====[
local Models = {}
local MeshLibrary = require(script.Parent.MeshLibrary)

local function grip(hand)
	if not hand then
		return CFrame.identity
	end
	local r6 = string.find(hand.Name, " Arm")
	return CFrame.new(0, r6 and -hand.Size.Y * 0.39 or 0, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
end
local Catalog = require(script.Parent.Cosmetics)
local cyan = Color3.fromRGB(54, 216, 243)
local dark = Color3.fromRGB(46, 54, 70)
local steel = Color3.fromRGB(142, 161, 177)
local function piece(parent, hand, name, size, offset, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Material = color == cyan and Enum.Material.Neon or Enum.Material.Metal
	part.Color = color
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.Anchored = not hand
	part.CFrame = (hand and hand.CFrame or CFrame.identity) * offset
	if hand then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = part
		weld.Parent = part
	end
	part.Parent = parent
end
function Models.gun(parent, hand, g, parts, skin)
	local frame = grip(hand)
	local length = 1.2 + g.Weight * 0.16
	local function box(name, w, h, l, y, z, color)
		piece(parent, hand, name, Vector3.new(w, h, l), frame * CFrame.new(0, y, z), color)
	end
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.GunSkin]
	if finish.Look.Weapon and MeshLibrary.id(g.Class) ~= finish.Look.Weapon then
		finish = Catalog.Items[Catalog.Defaults.GunSkin]
	end
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	local anchors = MeshLibrary.gun(
		parent,
		hand,
		frame,
		g,
		parts,
		color,
		finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)),
		finish.Id
	)
	if anchors then
		return anchors
	end
	box(g.Class, 0.34, 0.43, length, 0.35, -0.38, color)
	if finish.Look.Stripe then
		for i = 1, 3 do
			local accent = finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)) or steel
			box("Inlay", 0.346, 0.075 + (finish.Look.Pattern or 1) * 0.007, 0.045, 0.36, -0.22 - i * 0.17, accent)
		end
	end
	box("Spine", 0.36, 0.06, length * 0.8, 0.45, -0.4, cyan)
	box("Handle", 0.23, 0.65, 0.26, 0, 0, steel)
	box("Stock", 0.3, 0.32, parts.Stock == "Collapsed" and 0.35 or 0.8, 0.28, 0.45, dark)
	local nose = -0.38 - length / 2
	local tube = parts.Barrel == "Short" and 0.22 or parts.Barrel == "Long" and 1.1 or 0.58
	box("Front", 0.18, 0.18, tube, 0.35, nose - tube / 2, steel)
	if parts.Muzzle then
		box(parts.Muzzle, 0.26, 0.25, 0.24, 0.35, nose - tube, dark)
	end
	if parts.Underbarrel then
		box(parts.Underbarrel, 0.2, 0.4, 0.2, 0, nose + 0.2, dark)
	end
	box("Magazine", g.Class == "LMG" and 0.52 or 0.26, 0.32 + math.sqrt(g.Magazine) * 0.065, 0.32, -0.08, -0.48, steel)
	if parts.Optic then
		box(parts.Optic, 0.24, 0.085, 0.24 + g.Zoom * 0.09, 0.61, -0.25, steel)
		for _, sign in { -1, 1 } do
			piece(
				parent,
				hand,
				"Rim",
				Vector3.new(0.034, 0.252, 0.15),
				frame * CFrame.new(sign * 0.118, 0.728, -0.25),
				steel
			)
		end
		box("Lens", 0.19, 0.025, 0.03, 0.85, -0.25, cyan)
	end
	return {
		Left = Vector3.new(0, parts.Underbarrel and 0.04 or 0.17, nose + 0.2),
		Right = Vector3.zero,
		Sight = parts.Optic and 0.75 or 0.62,
		Magazine = Vector3.new(0, -0.18, -0.48),
	}
end
function Models.knife(parent, hand, frame, skin, style, side)
	side = side or ((hand and hand.Name:find("Left") or frame.X < 0) and "L" or "R")
	frame = grip(hand) * frame
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.KnifeSkin]
	local look = (Catalog.Items[style] or Catalog.Items[Catalog.Defaults.KnifeStyle]).Look
	local shape = look.Shape
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	local pivot = MeshLibrary.knife(
		parent,
		hand,
		frame,
		look,
		side,
		color,
		finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)),
		finish.Id
	)
	if pivot then
		return pivot
	end
	piece(parent, hand, "Grip", Vector3.new(0.2, 0.2, 0.8), frame, dark)
	local widths = { 0.25, 0.17, 0.32, 0.26, 0.31, 0.13, 0.35, 0.26, 0.28, 0.33 }
	local lengths = { 1.12, 0.98, 0.61, 1.12, 0.77, 1.25, 1.07, 0.77, 1.24, 1.03 }
	local length = lengths[shape]
	local curve = shape == 3 and 0.64 or shape == 5 and 0.45 or 0
	piece(
		parent,
		hand,
		"Blade",
		Vector3.new(0.1, widths[shape], length),
		frame * CFrame.new(0, 0, -0.36 - length / 2) * CFrame.Angles(curve, 0, 0),
		color
	)
	if curve > 0 then
		piece(
			parent,
			hand,
			"Hook",
			Vector3.new(0.1, 0.23, 0.46),
			frame * CFrame.new(0, 0.27, -0.98) * CFrame.Angles(curve * 1.9, 0, 0),
			color
		)
	elseif shape == 2 then
		for _, side in { -1, 1 } do
			piece(
				parent,
				hand,
				side == 1 and "Hinge" or "Split grip",
				Vector3.new(0.11, 0.15, 0.68),
				frame * CFrame.new(side * 0.13, 0, 0.03),
				steel
			)
		end
	elseif shape >= 6 then
		piece(
			parent,
			hand,
			"Inset",
			Vector3.new(0.12, 0.12, length * 0.67),
			frame * CFrame.new(0, 0.02, -0.39 - length / 2),
			steel
		)
		piece(parent, hand, "Guard", Vector3.new(0.32, 0.28, 0.12), frame * CFrame.new(0, 0, -0.39), color)
	end
	if finish.Look.Accent or (Catalog.Items[style] and Catalog.Items[style].Look.Crown) then
		local gold = Color3.fromRGB(233, 194, 104)
		piece(parent, hand, "Crown guard", Vector3.new(0.37, 0.29, 0.13), frame * CFrame.new(0, 0, -0.35), gold)
		piece(
			parent,
			hand,
			"Gilded edge",
			Vector3.new(0.11, 0.045, length * 0.79),
			frame * CFrame.new(0, -0.12, -0.39 - length * 0.49),
			gold
		)
	end
	return Vector3.new(0, 0, -0.34)
end
-- Articulate each rigid cluster with a single cosmetic motor. All decorative
-- pieces stay massless and outside collision and combat queries.
local function articulate(model, hand, prefix, shape)
	local roots = {}
	for _, part in model:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		local weld = part:FindFirstChildOfClass("WeldConstraint")
		if not weld or weld.Part0 ~= hand then
			continue
		end
		local key = (part.Name == "Hinge" or part.Name == "Magazine") and part.Name or "Main"
		if roots[key] then
			weld.Part0 = roots[key]
		else
			weld:Destroy()
			roots[key] = part
		end
	end
	local origin = hand.CFrame * grip(hand)
	for key, part in roots do
		local motor = Instance.new("Motor6D")
		motor.Name = prefix .. key
		local base = key == "Main" and hand or roots.Main
		motor.C0 = base.CFrame:ToObjectSpace(origin)
		motor.C1 = part.CFrame:ToObjectSpace(origin)
		motor.Part0 = base
		motor.Part1 = part
		motor.Parent = model
	end
	if shape then
		model:SetAttribute("Shape", shape)
	end
end
function Models.equip(character, weapon, g, parts, cosmetics)
	cosmetics = cosmetics or Catalog.Defaults
	if not character then
		return
	end
	local old = character:FindFirstChild("DeadshiftGear")
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "DeadshiftGear"
	for _, side in { "Left", "Right" } do
		local hand = character:FindFirstChild(side .. "Hand") or character:FindFirstChild(side .. " Arm")
		if not hand then
			continue
		end
		if weapon == "Knife" then
			local pivot = Models.knife(model, hand, CFrame.identity, cosmetics.KnifeSkin, cosmetics.KnifeStyle)
			model:SetAttribute("Pivot", pivot)
			local style = Catalog.Items[cosmetics.KnifeStyle] or Catalog.Items[Catalog.Defaults.KnifeStyle]
			articulate(model, hand, side, style.Look.Shape)
		elseif weapon == "Gun" and side == "Right" then
			Models.gun(model, hand, g, parts, cosmetics.GunSkin)
			articulate(model, hand, side, nil)
		end
	end
	model.Parent = character
end
return Models
]====]
moduleModels.Parent = root
local moduleMotion = Instance.new("ModuleScript")
moduleMotion.Name = "Motion"
moduleMotion.Source = [====[
-- Client-only pose clock. Startup ends at contact, then ease back through recovery.
local Motion = {}
function Motion.ease(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
function Motion.sample(p, now)
	local id = p:GetAttribute("Pose") or ""
	local start = p:GetAttribute("PoseStartup") or 0.1
	local duration = p:GetAttribute("PoseDuration") or 0.2
	local age = now - (p:GetAttribute("MotionStart") or 0)
	if age < 0 or age >= duration or id == "" then
		return "", 0, 0, 0
	end
	local progress = age / duration
	local wind = Motion.ease(age / (start * 0.55)) * (1 - Motion.ease((age / start - 0.55) / 0.45))
	local strike = Motion.ease((age / start - 0.47) / 0.53) * (1 - Motion.ease((age - start) / (duration - start)))
	return id, progress, wind, strike
end
function Motion.reload(progress)
	-- Take the magazine, lower and seat it, then release.
	local reach = Motion.ease(progress / 0.22) * (1 - Motion.ease((progress - 0.78) / 0.22))
	local lower = Motion.ease((progress - 0.23) / 0.24) * (1 - Motion.ease((progress - 0.56) / 0.2))
	return reach, lower
end
function Motion.dash(p, now)
	local age = now - (p:GetAttribute("DashStart") or -1)
	if age < 0 then
		return 0
	end
	-- Keep a short follow-through even if press and release replicate together.
	if p:GetAttribute("DashStatus") == "DASHING" then
		return 0.72 + 0.28 * Motion.ease(age / 0.35)
	end
	return 0.72 * (1 - Motion.ease(age / 0.17))
end
function Motion.inspect(shape, sign, u, reduced)
	local amount = reduced and 0.2 or 1
	local phase = Motion.ease(u)
	if shape == 2 then
		return sign * 0.67 * math.sin(4 * math.pi * phase) * amount,
			sign * 2.79 * math.sin(2 * math.pi * phase) * amount,
			0
	elseif shape == 3 and not reduced then
		return 0, 0, sign * math.pi * 2 * phase
	end
	return 0, 0, 0
end
return Motion
]====]
moduleMotion.Parent = root
local moduleMovement = Instance.new("ModuleScript")
moduleMovement.Name = "Movement"
moduleMovement.Source = [====[
local Movement = {
	Duration = 0.64,
	Cooldown = 1.1,
	CarryTime = 0.32,
}

function Movement.slideSpeed(sprint, elapsed)
	local start = math.min(34, sprint * 1.14)
	local finish = sprint * 0.54
	return start + (finish - start) * math.clamp(elapsed / Movement.Duration, 0, 1)
end

function Movement.canSlide(sprinting, grounded, speed, sprint)
	return sprinting and grounded and speed >= sprint * 0.6 and speed <= sprint * 1.22
end

function Movement.jumpCarry(sprint, current)
	return math.min(sprint * 1.08, current)
end

return Movement
]====]
moduleMovement.Parent = root
local moduleMoves = Instance.new("ModuleScript")
moduleMoves.Name = "Moves"
moduleMoves.Source = [====[
local M = {}
local function move(side, damage, startup, recovery, reach, push, air)
	return {
		Side = side,
		Damage = damage,
		Startup = startup,
		Recovery = recovery,
		Range = reach,
		Push = push,
		Air = air,
		Window = 0.09,
	}
end
M.List = {
	Punch = move("Left", 5, 0.19, 0.14, 6, 3),
	Kick = move("Right", 7, 0.24, 0.2, 6.5, 7),
	Heavy = move("High", 10, 0.35, 0.28, 6, 10),
	Roundhouse = move("High", 9, 0.31, 0.26, 7, 11),
	Retreat = move("Low", 6, 0.23, 0.18, 6, 6),
	Backflip = move("Low", 9, 0.32, 0.26, 6.5, 13),
	LeftHook = move("Left", 8, 0.25, 0.21, 6, 8),
	RightHook = move("Right", 8, 0.25, 0.21, 6, 8),
	Uppercut = move("High", 7, 0.23, 0.19, 6, 5, true),
	Spin = move("Right", 8, 0.26, 0.22, 7, 12, true),
	Slash = move("Left", 25, 0.25, 0.32, 6, 6),
	Reverse = move("Right", 25, 0.25, 0.32, 6, 6),
	Cross = move("High", 32, 0.39, 0.42, 6.5, 9),
	Sweep = move("Low", 28, 0.35, 0.36, 6.5, 8),
}
function M.select(knife, axis, secondary, air)
	if knife then
		if air or axis == "W" then
			return "Cross"
		end
		if axis == "S" then
			return "Sweep"
		end
		return secondary and "Reverse" or "Slash"
	end
	if air then
		return secondary and "Spin" or "Uppercut"
	end
	if axis == "W" then
		return secondary and "Roundhouse" or "Heavy"
	end
	if axis == "S" then
		return secondary and "Backflip" or "Retreat"
	end
	if not secondary and axis == "A" then
		return "LeftHook"
	end
	if not secondary and axis == "D" then
		return "RightHook"
	end
	return secondary and "Kick" or "Punch"
end
function M.block(guard, side, facing, elapsed)
	if not side or guard ~= side or facing <= 0.15 then
		return 1
	end
	return elapsed <= 0.15 and 0 or 0.2
end
function M.scale(count)
	return math.max(0.55, 1 - 0.08 * count)
end
return M
]====]
moduleMoves.Parent = root
local moduleParties = Instance.new("ModuleScript")
moduleParties.Name = "Parties"
moduleParties.Source = [====[
local Parties = {}
function Parties.new()
	return { groups = {}, invites = {} }
end
function Parties.members(state, player)
	local group = state.groups[player]
	return group and group.members or { player }
end
function Parties.leave(state, player)
	local group = state.groups[player]
	state.invites[player] = nil
	if not group then
		return
	end
	state.groups[player] = nil
	table.remove(group.members, table.find(group.members, player))
	if #group.members == 1 then
		state.groups[group.members[1]] = nil
	end
end
function Parties.invite(state, leader, guest, now)
	local members = Parties.members(state, leader)
	if leader == guest or members[1] ~= leader or #members >= 6 or state.groups[guest] then
		return false
	end
	state.invites[guest] = { leader = leader, expires = now + 30 }
	return true
end
function Parties.accept(state, guest, now, eligible)
	local invite = state.invites[guest]
	state.invites[guest] = nil
	if not invite or invite.expires <= now or state.groups[guest] or not eligible(invite.leader) then
		return false
	end
	local leader = invite.leader
	local group = state.groups[leader] or { members = { leader } }
	if group.members[1] ~= leader or #group.members >= 6 then
		return false
	end
	table.insert(group.members, guest)
	state.groups[guest] = group
	state.groups[leader] = group
	return true
end
function Parties.transfer(state, leader, guest)
	local group = state.groups[leader]
	if not group or group.members[1] ~= leader or guest == leader or state.groups[guest] ~= group then
		return false
	end
	local index = table.find(group.members, guest)
	group.members[1], group.members[index] = guest, leader
	return true
end

-- The table has at most 49 states for two teams of six.
function Parties.pick(state, candidates, teamSize)
	local eligible = {}
	for _, p in candidates do
		eligible[p] = true
	end
	local layouts = { ["0:0"] = { {}, {} } }
	for _, leader in candidates do
		local members = Parties.members(state, leader)
		if members[1] ~= leader then
			continue
		end
		local complete = true
		for _, p in members do
			if not eligible[p] then
				complete = false
				break
			end
		end
		if not complete or #members > teamSize then
			continue
		end
		local nextLayouts = table.clone(layouts)
		for _, layout in pairs(layouts) do
			for side = 1, 2 do
				if #layout[side] + #members > teamSize then
					continue
				end
				local nextTeam = table.clone(layout[side])
				for _, p in members do
					table.insert(nextTeam, p)
				end
				local nextLayout = table.clone(layout)
				nextLayout[side] = nextTeam
				local key = #nextLayout[1] .. ":" .. #nextLayout[2]
				nextLayouts[key] = nextLayouts[key] or nextLayout
			end
		end
		layouts = nextLayouts
	end
	local complete = layouts[teamSize .. ":" .. teamSize]
	if not complete then
		return nil
	end
	local roster = table.clone(complete[1])
	for _, p in complete[2] do
		table.insert(roster, p)
	end
	return roster
end
return Parties
]====]
moduleParties.Parent = root
local modulePartyMenu = Instance.new("ModuleScript")
modulePartyMenu.Name = "PartyMenu"
modulePartyMenu.Source = [====[
local Players = game:GetService("Players")
return function(gui, remote, player)
	local function control(class, parent, text, x, y, w, h)
		local v = Instance.new(class)
		v.Text = text
		v.TextScaled = true
		v.TextColor3 = Color3.fromRGB(227, 239, 244)
		v.BackgroundColor3 = Color3.fromRGB(39, 49, 64)
		v.Position = UDim2.fromScale(x, y)
		v.Size = UDim2.fromScale(w, h)
		v.Parent = parent
		return v
	end
	local open = control("TextButton", gui, "Party", 0.02, 0.32, 0.15, 0.05)
	local panel = Instance.new("Frame")
	panel.Position = UDim2.fromScale(0.23, 0.22)
	panel.Size = UDim2.fromScale(0.62, 0.66)
	panel.BackgroundColor3 = Color3.fromRGB(22, 29, 40)
	panel.ZIndex = 22
	panel.Visible = false
	panel.Parent = gui
	local status = control("TextLabel", panel, "", 0.03, 0.04, 0.94, 0.13)
	local invite = control("TextLabel", panel, "", 0.03, 0.2, 0.94, 0.12)
	local selected
	local picker = control("TextButton", panel, "Select a player", 0.03, 0.37, 0.94, 0.13)
	picker.Activated:Connect(function()
		local candidates = {}
		for _, candidate in Players:GetPlayers() do
			if candidate ~= player and candidate:GetAttribute("InLobby") then
				table.insert(candidates, candidate)
			end
		end
		table.sort(candidates, function(a, b)
			return a.UserId < b.UserId
		end)
		local index = table.find(candidates, selected) or 0
		selected = #candidates > 0 and candidates[index % #candidates + 1] or nil
		picker.Text = selected and selected.DisplayName .. " (@" .. selected.Name .. ")" or "No available players"
	end)
	for index, action in ipairs({ "Invite", "Transfer", "Accept", "Decline", "Leave", "Close" }) do
		control(
			"TextButton",
			panel,
			action,
			0.03 + ((index - 1) % 3) * 0.32,
			0.52 + math.floor((index - 1) / 3) * 0.14,
			0.30,
			0.12
		).Activated:Connect(function()
			if action == "Close" then
				panel.Visible = false
				return
			end
			if player:GetAttribute("RemotePartyInvite") and (action == "Accept" or action == "Decline") then
				remote:FireServer("FriendRespond", action == "Accept")
				return
			end
			remote:FireServer("Party", action, selected and selected.UserId)
		end)
	end
	local friend = control("TextBox", panel, "", 0.03, 0.82, 0.59, 0.14)
	friend.PlaceholderText = "Friend username"
	local inviteFriend = control("TextButton", panel, "Invite across lobbies", 0.64, 0.82, 0.30, 0.14)
	inviteFriend.Activated:Connect(function()
		remote:FireServer("FriendInvite", friend.Text)
	end)
	local function refresh()
		local root = game:GetService("ReplicatedStorage"):FindFirstChild("CombatAlpha")
		friend.Visible = root and root:GetAttribute("DistributedQueue") == true or false
		inviteFriend.Visible = friend.Visible
		open.Visible = player:GetAttribute("InLobby") == true
		if not open.Visible then
			panel.Visible = false
		end
		local leader = Players:GetPlayerByUserId(player:GetAttribute("PartyLeader") or player.UserId)
		status.Text = string.format(
			"Party • %d / 6 • %s",
			player:GetAttribute("PartySize") or 1,
			leader and leader.DisplayName or player.DisplayName
		)
		local from = player:GetAttribute("RemotePartyInvite") or player:GetAttribute("PartyInvite")
		invite.Text = from and from ~= "" and ("Invitation from " .. from) or "Invite players in this lobby"
		open.Text = from and from ~= "" and "Party invite" or "Party"
	end
	for _, attribute in { "InLobby", "PartyLeader", "PartySize", "PartyInvite", "RemotePartyInvite" } do
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	open.Activated:Connect(function()
		refresh()
		panel.Visible = not panel.Visible
	end)
	refresh()
end
]====]
modulePartyMenu.Parent = root
local modulePendingDelivery = Instance.new("ModuleScript")
modulePendingDelivery.Name = "PendingDelivery"
modulePendingDelivery.Source = [====[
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
]====]
modulePendingDelivery.Parent = root
local modulePowerMenu = Instance.new("ModuleScript")
modulePowerMenu.Name = "PowerMenu"
modulePowerMenu.Source = [====[
local P = require(script.Parent.Powers)
local Players = game:GetService("Players")
return function(gui, remote, root, training)
	local player = Players.LocalPlayer
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(0.38, 0.65)
	panel.Position = UDim2.fromScale(0.02, 0.15)
	panel.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	panel.ZIndex = 8
	panel.Parent = gui
	local function button(text, y, fn)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -16, 0, 32)
		b.Position = UDim2.new(0, 8, 0, y)
		b.Text = text
		b.TextScaled = true
		b.TextColor3 = Color3.new(1, 1, 1)
		b.BackgroundColor3 = Color3.fromRGB(40, 50, 65)
		b.Parent = panel
		b.Activated:Connect(fn)
		return b
	end
	local labels = {}
	for i, id in P.Order do
		labels[id] = button(id, (i - 1) * 35, function()
			remote:FireServer("PowerSelect", id)
		end)
		labels[id].BackgroundColor3 = Color3.fromRGB(table.unpack(P.Definitions[id].Color)):Lerp(Color3.new(), 0.65)
	end
	local details = Instance.new("TextLabel")
	details.Size = UDim2.new(1, -16, 0, 90)
	details.Position = UDim2.fromOffset(8, 285)
	details.TextWrapped = true
	details.TextSize = 14
	details.TextColor3 = Color3.new(1, 1, 1)
	details.BackgroundTransparency = 1
	details.Parent = panel
	button("LOCK POWER → WEAPON", 380, function()
		remote:FireServer("LockPower")
		panel.Visible = false
	end)
	local open = Instance.new("TextButton")
	open.Size = UDim2.fromOffset(140, 32)
	open.Position = UDim2.fromOffset(12, 62)
	open.Text = "POWERS [P]"
	open.Parent = gui
	local function toggle()
		if
			(training or player:GetAttribute("InTraining") or not root:GetAttribute("RoundActive"))
			and not player:GetAttribute("InLobby")
		then
			panel.Visible = not panel.Visible
		end
	end
	open.Activated:Connect(toggle)
	game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.P then
			toggle()
		end
	end)
	local elapsed = 1
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.12 then
			return
		end
		elapsed = 0
		local allowed = (training or player:GetAttribute("InTraining") or not root:GetAttribute("RoundActive"))
			and not player:GetAttribute("InLobby")
		open.Visible = allowed
		if not allowed then
			panel.Visible = false
		end
		player:SetAttribute("MenuOpen", panel.Visible)
		if not panel.Visible then
			return
		end
		local chosen = player:GetAttribute("Power") or "Vector"
		local d = P.Definitions[chosen]
		details.Text = d.Role
			.. "\nZ "
			.. d.Z.Name
			.. " • X "
			.. d.X.Name
			.. "\nC Manual stance • V "
			.. d.V.Name
			.. "\n"
			.. (player:GetAttribute("Storage") or "Loading presets")
		for id, label in labels do
			local owner
			for _, other in Players:GetPlayers() do
				if
					not root:GetAttribute("SoloMode")
					and other ~= player
					and other.Team == player.Team
					and other:GetAttribute("Power") == id
				then
					owner = other.DisplayName
				end
			end
			label.Text = id .. (owner and " • " .. owner or chosen == id and " • SELECTED" or "")
			label.Active = not owner
		end
	end)
end
]====]
modulePowerMenu.Parent = root
local modulePowerRuntime = Instance.new("ModuleScript")
modulePowerRuntime.Name = "PowerRuntime"
modulePowerRuntime.Source = [====[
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
			api.remote:FireAllClients(
				"AbilityFX",
				position,
				{ Power = power, Shape = shape, Duration = duration or 0.3 }
			)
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
]====]
modulePowerRuntime.Parent = root
local modulePowers = Instance.new("ModuleScript")
modulePowers.Name = "Powers"
modulePowers.Source = [====[
local P = {}
P.Order = { "Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance" }
local function ability(name, kind, damage, range, side, start)
	return { Name = name, Kind = kind, Damage = damage, Range = range, Guard = side, Startup = start or 0.28 }
end
P.Definitions = {
	Vector = {
		Color = { 55, 175, 255 },
		Role = "Momentum control",
		Z = ability("Ascension", "Launch", 8, 18, "High", 0.22),
		X = ability("Attraction", "Pull", 0, 32, "High"),
		V = ability("Repulsion", "Push", 10, 18, "Right", 0.24),
	},
	Voltage = {
		Color = { 255, 235, 65 },
		Role = "Precision tempo",
		Z = ability("Flash Step", "Step", 0, 12, "High", 0.16),
		X = ability("Lightning Grasp", "Interrupt", 10, 12, "Left", 0.24),
		V = ability("Thunderbolt", "Bolt", 18, 80, "High", 0.42),
	},
	Rupture = {
		Color = { 255, 85, 30 },
		Role = "Area pressure",
		Z = ability("Blast Uppercut", "Launch", 12, 10, "High", 0.36),
		X = ability("Detonation", "Charge", 15, 24, "Low", 0.4),
		V = ability("Meteor Impact", "Area", 20, 26, "High", 0.7),
	},
	Singularity = {
		Color = { 155, 70, 230 },
		Role = "Battlefield control",
		Z = ability("Gravity Well", "Well", 0, 28, "Low", 0.4),
		X = ability("Zero Gravity", "Float", 0, 24, "High", 0.45),
		V = ability("Collapse", "Collapse", 18, 28, "High", 0.65),
	},
	Sever = {
		Color = { 80, 245, 210 },
		Role = "Blade precision",
		Z = ability("Phantom Cut", "Bolt", 12, 45, "Left", 0.32),
		X = ability("Blade Deflection", "Deflect", 0, 0, "High", 0.12),
		V = ability("Execution Cross", "Strike", 20, 10, "Right", 0.42),
	},
	Inferno = {
		Color = { 255, 165, 35 },
		Role = "Varied pressure",
		Z = ability("Dragon Kick", "Launch", 12, 11, "High", 0.3),
		X = ability("Flame Jet", "Step", 0, 10, "Low", 0.22),
		V = ability("Solar Burst", "Heat", 18, 22, "High", 0.45),
	},
	Glitch = {
		Color = { 245, 65, 230 },
		Role = "Repositioning",
		Z = ability("Blink", "Step", 0, 10, "High", 0.2),
		X = ability("Displace", "Side", 8, 14, "Right", 0.3),
		V = ability("Rewind", "Rewind", 0, 32, "High", 0.32),
	},
	Resonance = {
		Color = { 175, 225, 255 },
		Role = "Rhythm and prediction",
		Z = ability("Sonic Palm", "Push", 10, 20, "Right", 0.3),
		X = ability("Echo", "Echo", 8, 24, "Low", 0.55),
		V = ability("Frequency Break", "Heat", 18, 26, "High", 0.44),
	},
}
P.Cooldowns = { Z = 8, X = 12, V = 18 }
function P.choose(players, player, id, allow)
	if not allow or not P.Definitions[id] then
		return false
	end
	for _, other in players do
		if other ~= player and other.Team == player.Team and other.Power == id then
			return false
		end
	end
	player.Power = id
	return true
end
function P.move(power, base, last, id, elapsed)
	local m = table.clone(base)
	if power == "Voltage" then
		m.Damage *= 0.85
		if last ~= id and elapsed >= 0.48 and elapsed <= 0.8 then
			m.Recovery *= 0.7
		end
	elseif power == "Rupture" then
		m.Startup *= 1.2
		m.Push *= 1.6
	elseif power == "Singularity" then
		m.Push *= 0.65
		m.Range += 0.5
	elseif power == "Sever" then
		m.Range += 0.4
		if last ~= id and elapsed >= 0.5 and elapsed <= 0.85 then
			m.Recovery *= 0.75
		end
	elseif power == "Inferno" then
		m.Recovery *= 1.08
	elseif power == "Glitch" then
		m.Range += 0.6
		m.Damage *= 0.85
	elseif power == "Resonance" then
		m.Push *= 0.8
	end
	return m
end
return P
]====]
modulePowers.Parent = root
local moduleProfiles = Instance.new("ModuleScript")
moduleProfiles.Name = "Profiles"
moduleProfiles.Source = [====[
local A = require(script.Parent.Arsenal)
local Profiles = {}
function Profiles.clean(data)
	if type(data) ~= "table" or (data.version ~= 1 and data.version ~= 2) or type(data.builds) ~= "table" then
		return
	end
	local result = { version = 2, builds = {} }
	for weapon, slots in pairs(data.builds) do
		if not A.Guns[weapon] or type(slots) ~= "table" then
			return
		end
		result.builds[weapon] = {}
		for key, build in pairs(slots) do
			local index = tonumber(key)
			if not index or index % 1 ~= 0 or index < 1 or index > 5 or type(build) ~= "table" then
				return
			end
			if
				type(build.name) ~= "string"
				or #build.name > 24
				or not build.name:match("^[%w _%-]+$")
				or not A.calculate(weapon, build.parts)
			then
				return
			end
			result.builds[weapon][tostring(index)] =
				{ slot = index, name = build.name, parts = table.clone(build.parts) }
		end
	end
	return result
end
function Profiles.new(store, budget, wait)
	local ds = game:GetService("DataStoreService")
	store = store or ds:GetDataStore("DeadshiftPresets_v2")
	budget = budget
		or function()
			return ds:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync) > 1
		end
	wait = wait or task.wait
	local self = { loaded = {}, pending = 0, busy = {} }
	local function request(fn)
		for attempt = 1, 3 do
			if budget() then
				local ok, value = pcall(fn)
				if ok then
					return true, value
				end
			end
			wait(attempt)
		end
		return false
	end
	function self:load(user)
		local ok, data = request(function()
			return store:UpdateAsync(tostring(user), function(old)
				return old or { version = 2, builds = {} }
			end)
		end)
		local valid = ok and Profiles.clean(data)
		self.loaded[user] = valid ~= nil and valid ~= false
		return valid
	end
	function self:saveSlot(user, weapon, build, complete)
		if not self.loaded[user] or self.busy[user] then
			complete(false)
			return
		end
		local safe = Profiles.clean({ version = 2, builds = { [weapon] = { [tostring(build.slot)] = build } } })
		if not safe then
			complete(false)
			return
		end
		self.busy[user] = true
		self.pending += 1
		task.spawn(function()
			local applied = false
			local ok = request(function()
				return store:UpdateAsync(tostring(user), function(old)
					applied = false
					local data = Profiles.clean(old)
					if not data then
						return nil
					end
					data.builds[weapon] = data.builds[weapon] or {}
					data.builds[weapon][tostring(build.slot)] = safe.builds[weapon][tostring(build.slot)]
					applied = true
					return data
				end)
			end)
			self.busy[user] = nil
			self.pending -= 1
			complete(ok and applied)
		end)
	end
	game:BindToClose(function()
		local deadline = os.clock() + 25
		while self.pending > 0 and os.clock() < deadline do
			wait(0.1)
		end
	end)
	return self
end
return Profiles
]====]
moduleProfiles.Parent = root
local moduleQueueState = Instance.new("ModuleScript")
moduleQueueState.Name = "QueueState"
moduleQueueState.Source = [====[
local Queue = {}
function Queue.prune(state, now)
	for id, entry in pairs(state.tickets) do
		if entry.expires <= now then
			state.tickets[id] = nil
		end
	end
	for id, entry in pairs(state.matches) do
		if entry.expires <= now then
			state.matches[id] = nil
		end
	end
	return state
end

function Queue.join(state, id, ticket)
	if state.tickets[id] or #ticket.users == 0 then
		return false
	end
	local users = {}
	for _, user in ticket.users do
		if users[user] then
			return false
		end
		users[user] = true
	end
	for _, match in state.matches do
		for _, member in match.roster do
			if users[member.user] then
				return false
			end
		end
	end
	local count = 0
	for _, entry in pairs(state.tickets) do
		count += 1
		for _, user in entry.users do
			if users[user] then
				return false
			end
		end
	end
	if count >= 48 then
		return false
	end
	state.tickets[id] = ticket
	return true
end

function Queue.pick(state, mode, size, now, ratingWindow)
	local tickets = {}
	for id, ticket in pairs(state.tickets) do
		if ticket.mode == mode and not ticket.match and ticket.expires > now then
			table.insert(tickets, id)
		end
	end
	table.sort(tickets, function(a, b)
		local difference = state.tickets[a].joined - state.tickets[b].joined
		return difference == 0 and a < b or difference < 0
	end)
	local first = tickets[1] and state.tickets[tickets[1]]
	if not first then
		return
	end
	local layouts = { ["0:0"] = { {}, {} } }
	for _, id in tickets do
		local ticket = state.tickets[id]
		if ratingWindow and math.abs(ticket.rating - first.rating) > ratingWindow(now - first.joined) then
			continue
		end
		local previous = table.clone(layouts)
		for _, teams in pairs(previous) do
			for side = 1, 2 do
				local counts = { 0, 0 }
				for team = 1, 2 do
					for _, key in teams[team] do
						counts[team] += #state.tickets[key].users
					end
				end
				counts[side] += #ticket.users
				if counts[side] > size then
					continue
				end
				local key = counts[1] .. ":" .. counts[2]
				if layouts[key] then
					continue
				end
				local nextTeams = table.clone(teams)
				nextTeams[side] = table.clone(teams[side])
				table.insert(nextTeams[side], id)
				layouts[key] = nextTeams
			end
		end
	end
	local chosen = layouts[size .. ":" .. size]
	if not chosen or not ratingWindow then
		return chosen
	end
	-- Repartition only the selected tickets. Eight solo entrants have 256 partitions.
	local ticketsInMatch = table.clone(chosen[1])
	for _, id in chosen[2] do
		table.insert(ticketsInMatch, id)
	end
	local best, delta = chosen, math.huge
	local sides = { {}, {} }
	local function assign(index, countA, countB, difference)
		if index > #ticketsInMatch then
			if countA == size and countB == size and math.abs(difference) < delta then
				delta = math.abs(difference)
				best = { table.clone(sides[1]), table.clone(sides[2]) }
			end
			return
		end
		local id = ticketsInMatch[index]
		local ticket = state.tickets[id]
		local n = #ticket.users
		for side = 1, 2 do
			local a = countA + (side == 1 and n or 0)
			local b = countB + (side == 2 and n or 0)
			if a <= size and b <= size then
				table.insert(sides[side], id)
				assign(index + 1, a, b, difference + (side == 1 and 1 or -1) * n * ticket.rating)
				table.remove(sides[side])
			end
		end
	end
	assign(1, 0, 0, 0)
	return best
end

function Queue.commit(state, teams, id, reservation, now)
	if state.matches[id] then
		return false
	end
	local roster, selected = {}, {}
	for side, team in ipairs(teams) do
		for _, ticket in ipairs(team) do
			local entry = state.tickets[ticket]
			if
				not entry
				or entry.match
				or entry.expires <= now
				or entry.mode ~= reservation.mode
				or entry.season ~= reservation.season
				or selected[ticket]
			then
				return false
			end
			selected[ticket] = true
			for _, user in entry.users do
				table.insert(roster, { user = user, side = side, rating = entry.rating })
			end
		end
	end
	reservation.roster = roster
	reservation.expires = now + 180 -- Arrival window. The active match server renews its own lease.
	state.matches[id] = reservation
	for ticket in selected do
		state.tickets[ticket].match = id
		state.tickets[ticket].expires = now + 120
	end
	return true
end

function Queue.admit(match, privateId, user, now)
	if not match or match.privateId ~= privateId or match.expires <= now then
		return nil
	end
	for _, member in match.roster do
		if member.user == user then
			return member.side
		end
	end
	return nil
end
return Queue
]====]
moduleQueueState.Parent = root
local moduleRanked = Instance.new("ModuleScript")
moduleRanked.Name = "Ranked"
moduleRanked.Source = [====[
local R = {
	Enabled = false,
	Season = "development",
	StartDate = nil,
	EndDate = nil,
	Placements = 5,
	LeaderboardMinimum = 20,
	PartyGap = 600,
	Queues = {
		TeamElimination = { TeamSize = 4, Wins = 7, Enabled = true },
		Duel = { TeamSize = 1, Wins = 7, Enabled = false },
		Duos = { TeamSize = 2, Wins = 7, Enabled = false },
	},
}
R.Ranks = {
	{ "Iron", 0 },
	{ "Bronze", 300 },
	{ "Silver", 600 },
	{ "Gold", 900 },
	{ "Platinum", 1200 },
	{ "Diamond", 1500 },
	{ "Master", 1800 },
	{ "Grandmaster", 2100 },
	{ "APEX", 2500 },
}
function R.rank(rp, played)
	if played < R.Placements then
		return "Unranked"
	end
	for i = #R.Ranks, 1, -1 do
		local rank = R.Ranks[i]
		if rp >= rank[2] then
			return rank[1]
				.. (i <= 7 and " " .. ({ "III", "II", "I" })[math.min(3, math.floor((rp - rank[2]) / 100) + 1)] or "")
		end
	end
	return "Iron III"
end
function R.profile(season)
	return {
		version = 1,
		season = season or R.Season,
		mmr = 1000,
		rp = 1000,
		played = 0,
		wins = 0,
		losses = 0,
		peak = 0,
		processed = {},
		history = {},
	}
end
function R.expected(rating, opponent)
	return 1 / (1 + 10 ^ ((opponent - rating) / 400))
end
function R.apply(old, result, user)
	if type(old) ~= "table" or old.version ~= 1 then
		return nil, "schema"
	end
	if type(result) ~= "table" or result.valid ~= true or result.season ~= old.season or not R.Queues[result.queue] then
		return nil, "result"
	end
	if type(result.id) ~= "string" or #result.id < 8 or type(result.members) ~= "table" then
		return nil, "identity"
	end
	local count, seen = 0, {}
	for _, id in result.members do
		if type(id) ~= "number" or seen[id] then
			return nil, "roster"
		end
		seen[id] = true
		count += 1
	end
	if count ~= R.Queues[result.queue].TeamSize * 2 or not seen[user] then
		return nil, "roster"
	end
	if result.score ~= 0 and result.score ~= 1 then
		return nil, "outcome"
	end
	if type(result.opponent) ~= "number" or result.opponent ~= result.opponent or math.abs(result.opponent) > 10000 then
		return nil, "opponent"
	end
	if old.processed[result.id] then
		return old, "duplicate"
	end
	local p = table.clone(old)
	p.processed = table.clone(old.processed)
	p.history = table.clone(old.history)
	local k = p.played < R.Placements and 120 or 48
	local delta = math.round(k * (result.score - R.expected(p.mmr, result.opponent)))
	p.mmr = math.max(0, p.mmr + delta)
	p.rp = math.max(0, p.rp + delta)
	p.played += 1
	p.wins += result.score
	p.losses += 1 - result.score
	if p.played == R.Placements then
		p.peak = p.rp
	elseif p.played > R.Placements then
		p.peak = math.max(p.peak, p.rp)
	end
	p.processed[result.id] = true
	if result.conduct == "Absent" or result.conduct == "Idle" then
		p.conductCount = (p.conductCount or 0) + 1
		p.restrictedUntil = math.max(p.restrictedUntil or 0, result.ended + math.min(1800, p.conductCount * 300))
	end
	table.insert(
		p.history,
		1,
		{ id = result.id, delta = delta, rp = p.rp, conduct = result.conduct, ended = result.ended }
	)
	if #p.history > 20 then
		table.remove(p.history)
	end
	return p
end
function R.vote(ballots, side, user, now)
	local ballot = ballots[side]
	if not ballot or now >= ballot.start + 60 then
		ballot = { start = now, votes = {} }
		ballots[side] = ballot
	end
	if now >= ballot.start + 30 or ballot.votes[user] then
		return nil
	end
	ballot.votes[user] = true
	local count = 0
	for _ in ballot.votes do
		count += 1
	end
	return count
end
function R.finish(blue, red, rounds)
	if math.max(blue, red) >= 7 and math.abs(blue - red) >= 2 then
		return blue > red and "Blue" or "Red"
	end
	if rounds >= 24 then
		if blue == red then
			return "Draw"
		end
		return blue > red and "Blue" or "Red"
	end
	return nil
end
function R.window(seconds)
	return math.min(400, 100 + math.floor(seconds / 15) * 50)
end
function R.balance(players)
	if #players ~= 8 then
		return
	end
	local sorted = table.clone(players)
	table.sort(sorted, function(a, b)
		return a.mmr > b.mmr
	end)
	local best, difference = nil, math.huge
	for mask = 0, 255 do
		local blue, red, bs, rs = {}, {}, 0, 0
		for i, p in sorted do
			if bit32.band(mask, 2 ^ (i - 1)) ~= 0 then
				table.insert(blue, p)
				bs += p.mmr
			else
				table.insert(red, p)
				rs += p.mmr
			end
		end
		if #blue == 4 and math.abs(bs - rs) < difference then
			best = { Blue = blue, Red = red }
			difference = math.abs(bs - rs)
		end
	end
	return best
end
return R
]====]
moduleRanked.Parent = root
local moduleRankedStore = Instance.new("ModuleScript")
moduleRankedStore.Name = "RankedStore"
moduleRankedStore.Source = [====[
-- Server-only entry point. No client remote can submit a ranked result.
local R = require(script.Parent.Ranked)
return function(store)
	local self = {}
	function self:apply(user, result)
		if not R.Enabled then
			return false, "Ranked development mode"
		end
		local errorMessage
		for attempt = 1, 3 do
			local ok, value = pcall(function()
				return store:UpdateAsync(R.Season .. ":" .. result.queue .. ":" .. user, function(old)
					local updated, reason = R.apply(old or R.profile(), result, user)
					errorMessage = reason
					return updated
				end)
			end)
			if ok then
				return value ~= nil and not errorMessage, value or errorMessage
			end
			task.wait(attempt)
		end
		return false, "Storage unavailable"
	end
	return self
end
]====]
moduleRankedStore.Parent = root
local moduleReceipts = Instance.new("ModuleScript")
moduleReceipts.Name = "Receipts"
moduleReceipts.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Receipts = {}
function Receipts.grant(profile, receiptId, items)
	if type(receiptId) ~= "string" or #receiptId == 0 or #receiptId > 128 or type(items) ~= "table" or #items == 0 then
		return false
	end
	for _, id in ipairs(items) do
		if not Catalog.Items[id] then
			return false
		end
	end
	profile.receipts = profile.receipts or {}
	if profile.receipts[receiptId] then
		return true
	end
	if receiptId:sub(1, 6) == "crate:" and #items == 1 and Catalog.owns(profile.owned, items[1]) then
		profile.duplicateCrates = profile.duplicateCrates or {}
		profile.duplicateCrates[receiptId] = true
	end
	for _, id in ipairs(items) do
		profile.owned[id] = true
	end
	profile.receipts[receiptId] = true
	return true
end
return Receipts
]====]
moduleReceipts.Parent = root
local moduleReleaseConfig = Instance.new("ModuleScript")
moduleReleaseConfig.Name = "ReleaseConfig"
moduleReleaseConfig.Source = [====[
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
]====]
moduleReleaseConfig.Parent = root
local moduleRemoteParty = Instance.new("ModuleScript")
moduleRemoteParty.Name = "RemoteParty"
moduleRemoteParty.Source = [====[
-- Rendezvous in the leader's lobby before joining the ordinary server-owned party.
return function(remote, eligible, accept, namespace)
	local Players = game:GetService("Players")
	local messages = game:GetService("MessagingService")
	local teleport = game:GetService("TeleportService")
	local topic = namespace .. ":party"
	local sent, received, last = {}, {}, {}
	local function notice(p, msg)
		if p.Parent == Players then
			remote:FireClient(p, "Notice", msg)
		end
	end
	task.spawn(function()
		while true do
			local ok = pcall(function()
				messages:SubscribeAsync(topic, function(msg)
					local d = msg.Data
					local p = Players:GetPlayerByUserId(d.to)
					if
						p
						and eligible(p)
						and (p:GetAttribute("PartySize") or 1) == 1
						and d.expires > os.time()
						and d.job ~= game.JobId
					then
						received[p] = d
						p:SetAttribute("RemotePartyInvite", d.name)
						task.delay(60, function()
							if received[p] == d then
								received[p] = nil
								p:SetAttribute("RemotePartyInvite", nil)
							end
						end)
					end
				end)
			end)
			if ok then
				break
			end
			task.wait(15)
		end
	end)
	remote.OnServerEvent:Connect(function(p, action, arg)
		if action ~= "FriendInvite" and action ~= "FriendRespond" then
			return
		end
		if not eligible(p) or os.clock() - (last[p] or -10) < 1 then
			return
		end
		last[p] = os.clock()
		if action == "FriendRespond" then
			local d = received[p]
			if not d then
				return
			end
			if arg == true and (p:GetAttribute("PartySize") or 1) > 1 then
				notice(p, "Leave your current party before accepting")
				return
			end
			if arg == true and d.expires > os.time() then
				local opts = Instance.new("TeleportOptions")
				opts.ServerInstanceId = d.job
				opts:SetTeleportData({ partyTicket = d.id })
				local ok = pcall(teleport.TeleportAsync, teleport, game.PlaceId, { p }, opts)
				if not ok then
					notice(p, "Lobby transfer failed. Retry while the invitation is active.")
				end
			else
				received[p] = nil
				p:SetAttribute("RemotePartyInvite", nil)
			end
		elseif type(arg) == "string" and #arg >= 3 and #arg <= 20 and arg:match("^[%w_]+$") then
			if (p:GetAttribute("PartyLeader") or p.UserId) ~= p.UserId or (p:GetAttribute("PartySize") or 1) >= 6 then
				notice(p, "Only a leader with room in the party can invite")
				return
			end
			if os.clock() - (p:GetAttribute("LastFriendInvite") or -15) < 10 then
				return
			end
			p:SetAttribute("LastFriendInvite", os.clock())
			local ok, user = pcall(Players.GetUserIdFromNameAsync, Players, arg)
			local checked, friend = false, false
			if ok then
				checked, friend = pcall(p.IsFriendsWith, p, user)
			end
			if not checked or not friend or not eligible(p) then
				notice(p, "A Roblox friend username is required")
				return
			end
			local id = game:GetService("HttpService"):GenerateGUID(false)
			local d = { id = id, from = p.UserId, name = p.Name, to = user, job = game.JobId, expires = os.time() + 60 }
			sent[id] = d
			task.delay(75, function()
				sent[id] = nil
			end)
			local published = pcall(messages.PublishAsync, messages, topic, d)
			notice(
				p,
				published and "Invitation sent to other lobbies for 60 seconds" or "Invitation service unavailable"
			)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		received[p] = nil
		last[p] = nil
	end)
	return function(p)
		local data = p:GetJoinData().TeleportData
		local key = type(data) == "table" and data.partyTicket
		local d = type(key) == "string" and sent[key]
		if not d or d.to ~= p.UserId or d.expires <= os.time() then
			return
		end
		sent[key] = nil
		local leader = Players:GetPlayerByUserId(d.from)
		if not leader or not eligible(leader) or not eligible(p) or not accept(leader, p) then
			notice(p, "The party is no longer available")
		end
	end
end
]====]
moduleRemoteParty.Parent = root
local moduleRevival = Instance.new("ModuleScript")
moduleRevival.Name = "Revival"
moduleRevival.Source = [====[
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
]====]
moduleRevival.Parent = root
local moduleSeason = Instance.new("ModuleScript")
moduleSeason.Name = "Season"
moduleSeason.Source = [====[
local Season = { Duration = 56 * 24 * 60 * 60 }
function Season.id(start, now)
	if start <= 0 or now < start then
		return nil
	end
	return ("s%d-%d"):format(start, math.floor((now - start) / Season.Duration) + 1)
end
return Season
]====]
moduleSeason.Parent = root
local moduleSettings = Instance.new("ModuleScript")
moduleSettings.Name = "Settings"
moduleSettings.Source = [====[
local Settings = {}
local function bounded(value, default, low, high)
	if value == nil then
		return default
	end
	if type(value) ~= "number" or value ~= value or value < low or value > high then
		return nil
	end
	return value
end
function Settings.clean(value)
	if
		type(value) ~= "table"
		or (value.fov ~= 75 and value.fov ~= 85 and value.fov ~= 95)
		or type(value.reduced) ~= "boolean"
	then
		return nil
	end
	local out = { fov = value.fov, reduced = value.reduced }
	for key, rule in
		{ sensitivity = { 1, 0.25, 2 }, adsSensitivity = { 0.75, 0.25, 1.5 }, touchScale = { 1, 0.8, 1.3 } }
	do
		out[key] = bounded(value[key], table.unpack(rule))
		if out[key] == nil then
			return nil
		end
	end
	if value.flashes ~= nil and type(value.flashes) ~= "boolean" then
		return nil
	end
	out.flashes = value.flashes == true
	if value.quality ~= nil and value.quality ~= "Low" and value.quality ~= "High" then
		return nil
	end
	out.quality = value.quality or "High"
	if value.volumes ~= nil and type(value.volumes) ~= "table" then
		return nil
	end
	out.volumes = {}
	for _, channel in { "Music", "Weapons", "Combat", "UI", "Announcements" } do
		out.volumes[channel] = bounded(value.volumes and value.volumes[channel], 0.65, 0, 1)
		if out.volumes[channel] == nil then
			return nil
		end
	end
	return out
end
return Settings
]====]
moduleSettings.Parent = root
local moduleShopOffers = Instance.new("ModuleScript")
moduleShopOffers.Name = "ShopOffers"
moduleShopOffers.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Offers = {}
function Offers.lookup(config, key, owned, now)
	if not config.Purchases or type(key) ~= "string" then
		return
	end
	local offer = config.Offers[key]
	if not offer or type(offer.product) ~= "number" or offer.product <= 0 then
		return
	end
	if (offer.starts and now < offer.starts) or (offer.ends and now >= offer.ends) then
		return
	end
	local items
	if Catalog.Items[key] then
		items = { key }
	else
		for _, bundle in Catalog.Bundles do
			if bundle.Name == key then
				items = bundle.Items
				break
			end
		end
	end
	local grants = config.Products[offer.product]
	if not items or not grants or #items ~= #grants then
		return
	end
	local missing = false
	for i, id in items do
		if id ~= grants[i] or id:match("^sovereign") or id == "rankedPrism" or not Catalog.Items[id] then
			return
		end
		if not Catalog.owns(owned, id) then
			missing = true
		end
	end
	return missing and offer or nil
end
return Offers
]====]
moduleShopOffers.Parent = root
local moduleTradeMenu = Instance.new("ModuleScript")
moduleTradeMenu.Name = "TradeMenu"
moduleTradeMenu.Source = [====[
local Catalog = require(script.Parent.Cosmetics)
local Exchange = require(script.Parent.Exchange)
local Players = game:GetService("Players")
return function(panel, remote, widget, preview)
	local tab = widget("TextButton", panel, "Trade / Gift", 0.56, 0.025, 0.22, 0.075)
	local box = widget("Frame", panel, "", 0.01, 0.11, 0.98, 0.88)
	box.ZIndex = 45
	box.Visible = false
	local back = widget("TextButton", box, "Back to Locker", 0.64, 0.01, 0.34, 0.1)
	local title = widget("TextLabel", box, "Exchange", 0.01, 0.01, 0.61, 0.1)
	local list = widget("ScrollingFrame", box, "", 0.02, 0.13, 0.96, 0.85)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	local state, notice
	local owned, history, blocked = {}, {}, {}
	local function names(ids)
		local t = {}
		for _, id in ids do
			table.insert(t, Catalog.Items[id] and Catalog.Items[id].Name or id)
		end
		return #t > 0 and table.concat(t, ", ") or "Nothing"
	end
	local function draw()
		list:ClearAllChildren()
		local layout = Instance.new("UIListLayout", list)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		local n = 0
		local function row(label, fn)
			local r = widget(fn and "TextButton" or "TextLabel", list, label, 0, 0, 1, 0)
			r.Size = UDim2.new(1, -12, 0, 48)
			n += 1
			r.LayoutOrder = n
			if fn then
				r.Activated:Connect(fn)
			end
		end
		if notice then
			row(notice)
		end
		local s = state
		if s then
			title.Text = "Exchange with @" .. s.peer
			if s.phase == "Invitation" then
				row(s.invited and "Incoming exchange request" or "Waiting for acceptance")
				if s.invited then
					row("Accept request", function()
						remote:FireServer("TradeAccept", s.id)
					end)
				end
			else
				row("You give • " .. names(s.mine))
				row("You receive • " .. names(s.theirs))
				for _, offer in { s.mine, s.theirs } do
					for _, id in offer do
						row("Inspect " .. Catalog.Items[id].Name, function()
							box.Visible = false
							preview(id)
						end)
					end
				end
				row(s.peerConfirmed and "Partner confirmed" or "Partner reviewing")
				for _, item in Catalog.Order do
					if owned[item.Id] and Exchange.allowed(item) then
						row(
							(table.find(s.mine, item.Id) and "Remove " or "Offer ")
								.. item.Name
								.. " • "
								.. item.Rarity,
							function()
								remote:FireServer("TradeOffer", s.id, item.Id)
							end
						)
					end
				end
				if #s.mine + #s.theirs > 0 then
					row(s.confirmed and "Confirmed" or "Review final transfer", function()
						list:ClearAllChildren()
						Instance.new("UIListLayout", list).SortOrder = Enum.SortOrder.LayoutOrder
						row("Give " .. names(s.mine) .. " to @" .. s.peer .. " • Receive " .. names(s.theirs))
						row("Confirm this exchange", function()
							remote:FireServer("TradeConfirm", s.id, s.revision)
						end)
						row("Back", draw)
					end)
				end
			end
			row("Decline / cancel", function()
				remote:FireServer("TradeCancel", s.id)
			end)
		else
			title.Text = "Trading & gifts"
			row("Choose a lobby player. Leave one offer empty to send a gift.")
			for _, p in Players:GetPlayers() do
				if p ~= Players.LocalPlayer and p:GetAttribute("InLobby") then
					if not blocked[tostring(p.UserId)] then
						row("Request @" .. p.Name, function()
							remote:FireServer("TradeRequest", p.UserId)
						end)
						row("Block requests from @" .. p.Name, function()
							remote:FireServer("TradeBlock", p.UserId, true)
						end)
					end
				end
			end
			for id in blocked do
				row("Unblock user " .. id, function()
					remote:FireServer("TradeBlock", tonumber(id), false)
				end)
			end
			row("Completed transfers")
			local entries = {}
			for _, entry in history do
				table.insert(entries, entry)
			end
			table.sort(entries, function(a, b)
				return a.time > b.time
			end)
			for _, entry in entries do
				row(
					"User "
						.. entry.peer
						.. " • Gave "
						.. names(entry.gave)
						.. " • Received "
						.. names(entry.received)
				)
			end
		end
	end
	back.Activated:Connect(function()
		box.Visible = false
	end)
	tab.Activated:Connect(function()
		box.Visible = true
		draw()
		remote:FireServer("CosmeticProfile")
	end)
	remote.OnClientEvent:Connect(function(kind, data, id)
		if kind == "CosmeticProfile" and data then
			owned = data.owned or {}
			blocked = data.blocked or {}
			history = data.transfer and data.transfer.history or {}
		elseif kind == "TradeState" then
			state, notice = data, nil
			tab.Text = data.phase == "Invitation" and data.invited and "Trade request!" or "Trade / Gift"
		elseif kind == "TradeNotice" then
			if state and id and state.id ~= id then
				return
			end
			state, notice = nil, data
			tab.Text = "Trade / Gift"
		else
			return
		end
		if box.Visible then
			draw()
		end
	end)
	return function(visible)
		tab.Visible = visible
		box.Visible = false
	end
end
]====]
moduleTradeMenu.Parent = root
local moduleTradeRuntime = Instance.new("ModuleScript")
moduleTradeRuntime.Name = "TradeRuntime"
moduleTradeRuntime.Source = [====[
local Exchange = require(script.Parent.Exchange)
local Catalog = require(script.Parent.Cosmetics)
local Players = game:GetService("Players")
return function(remote, cosmetics, refresh)
	local enabled = require(script.Parent.ReleaseConfig).Trading
	local sessions, last, invited = {}, {}, {}
	local queue
	local function tell(p, text, id)
		if p.Parent == Players then
			remote:FireClient(p, "TradeNotice", text, id)
		end
	end
	if enabled then
		local storage = game:GetService("DataStoreService"):GetDataStore("DeadshiftTransfers_v1")
		local adapter = {}
		function adapter:UpdateAsync(key, fn)
			local user = key:match("^inventory/(.+)$")
			if user then
				return cosmetics.inventoryUpdate(user, fn)
			end
			-- GUIDs and the short prefix fit the DataStore key length limit.
			return storage:UpdateAsync(key, fn)
		end
		local messaging = game:GetService("MessagingService")
		local topic = "DeadshiftTransferUpdates_v1"
		local function refreshLocal(users, id, phase)
			for _, user in users do
				local player = Players:GetPlayerByUserId(user)
				if player then
					refresh(player)
					tell(
						player,
						phase == "Done" and "Transfer complete" or "Transfer cancelled after ownership check",
						id
					)
				end
			end
		end
		if messaging then
			task.spawn(function()
				while true do
					local subscribed = pcall(function()
						messaging:SubscribeAsync(topic, function(message)
							local data = message.Data
							if data.job ~= game.JobId then
								refreshLocal(data.users, data.id, data.phase)
							end
						end)
					end)
					if subscribed then
						break
					end
					task.wait(30)
				end
			end)
		end
		local journal = require(script.Parent.TransferJournal).new(adapter, os.time)
		queue = require(script.Parent.PendingDelivery)(storage, "work:", function(id, payload)
			local a, b = unpack(payload.users)
			if not journal.begin(id, a, b, payload.offers) or not journal.recover(id) then
				return false
			end
			local tx = journal.begin(id, a, b, payload.offers)
			if not tx or (tx.phase ~= "Done" and tx.phase ~= "Aborted") then
				return false
			end
			refreshLocal(payload.users, id, tx.phase)
			if messaging then
				pcall(
					messaging.PublishAsync,
					messaging,
					topic,
					{ job = game.JobId, id = id, users = payload.users, phase = tx.phase }
				)
			end
			return true
		end)
		queue.start()
	end
	local function close(s, message)
		for _, p in s.players do
			if sessions[p] == s then
				sessions[p] = nil
				tell(p, message, s.id)
			end
		end
	end
	local function send(s)
		for i, p in s.players do
			local other = s.players[3 - i]
			remote:FireClient(p, "TradeState", {
				id = s.id,
				phase = s.phase,
				invited = i == 2,
				peer = other.Name,
				revision = s.revision,
				mine = s.offers[p.UserId],
				theirs = s.offers[other.UserId],
				confirmed = s.confirmed[p.UserId],
				peerConfirmed = s.confirmed[other.UserId],
			})
		end
	end
	Players.PlayerRemoving:Connect(function(p)
		if sessions[p] then
			close(sessions[p], "Partner disconnected")
		end
		last[p] = nil
		invited[p] = nil
	end)
	remote.OnServerEvent:Connect(function(p, action, id, value)
		if
			action ~= "TradeBlock"
			and action ~= "TradeRequest"
			and action ~= "TradeAccept"
			and action ~= "TradeCancel"
			and action ~= "TradeOffer"
			and action ~= "TradeConfirm"
		then
			return
		end
		if os.clock() - (last[p] or -10) < 0.2 then
			return
		end
		last[p] = os.clock()
		if not enabled then
			tell(p, "Trading is disabled pending published testing")
			return
		end
		local s = sessions[p]
		if action == "TradeCancel" and s and id == s.id and s.phase ~= "Locked" then
			close(s, "Exchange cancelled")
			return
		end
		if not p:GetAttribute("InLobby") then
			return
		end
		if action == "TradeBlock" then
			if
				type(id) ~= "number"
				or math.abs(id) > 1e15
				or id % 1 ~= 0
				or id == p.UserId
				or type(value) ~= "boolean"
				or s
			then
				return
			end
			if os.clock() - (invited[p] or -10) < 2 then
				return
			end
			invited[p] = os.clock()
			local profile = cosmetics.block(p.UserId, id, value)
			if profile and p.Parent == Players then
				remote:FireClient(p, "CosmeticProfile", cosmetics.view(profile), true)
			end
			tell(p, profile and "Transfer privacy updated" or "Privacy update unavailable")
			return
		end
		if action == "TradeRequest" then
			if type(id) ~= "number" or id % 1 ~= 0 or math.abs(id) > 1e15 or s then
				return
			end
			if os.clock() - (invited[p] or -10) < 5 then
				tell(p, "Wait before inviting again")
				return
			end
			invited[p] = os.clock()
			local peer = Players:GetPlayerByUserId(id)
			if not peer or peer == p or sessions[peer] or not peer:GetAttribute("InLobby") then
				tell(p, "Partner unavailable")
				return
			end
			local sender = cosmetics.load(p.UserId)
			local recipient = cosmetics.load(peer.UserId)
			if
				not sender
				or not recipient
				or (sender.blocked or {})[tostring(peer.UserId)]
				or (recipient.blocked or {})[tostring(p.UserId)]
				or sessions[p]
				or sessions[peer]
				or p.Parent ~= Players
				or peer.Parent ~= Players
			then
				tell(p, "Partner unavailable")
				return
			end
			s = Exchange.new(game:GetService("HttpService"):GenerateGUID(false), p.UserId, peer.UserId)
			s.players = { p, peer }
			s.phase = "Invitation"
			sessions[p], sessions[peer] = s, s
			task.delay(120, function()
				if sessions[p] == s and s.phase ~= "Locked" then
					close(s, "Exchange expired")
				end
			end)
		elseif not s or id ~= s.id then
			return
		elseif not s.players[1]:GetAttribute("InLobby") or not s.players[2]:GetAttribute("InLobby") then
			close(s, "Partner left the lobby")
			return
		elseif action == "TradeAccept" and s.phase == "Invitation" and s.players[2] == p then
			s.phase = "Loading"
			s.owned = {}
			for _, member in s.players do
				local ok, policy = pcall(function()
					return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(member)
				end)
				if sessions[p] ~= s then
					return
				end
				if not ok or not policy.IsPaidItemTradingAllowed then
					close(s, "Transfers unavailable for this exchange")
					return
				end
				local profile = cosmetics.load(member.UserId)
				if sessions[p] ~= s then
					return
				end
				if not profile then
					close(s, "Inventory unavailable. Try again.")
					return
				end
				s.owned[member.UserId] = profile.owned
			end
			s.phase = "Review"
		elseif action == "TradeOffer" and s.phase == "Review" then
			if
				type(value) ~= "string"
				or not s.owned[p.UserId][value]
				or not Exchange.allowed(Catalog.Items[value])
			then
				return
			end
			local offer = table.clone(s.offers[p.UserId])
			local index = table.find(offer, value)
			if index then
				table.remove(offer, index)
			else
				table.insert(offer, value)
			end
			if not Exchange.offer(s, p.UserId, offer) then
				return
			end
		elseif action == "TradeConfirm" and s.phase == "Review" and value == s.revision then
			local a, b = s.players[1].UserId, s.players[2].UserId
			if #s.offers[a] + #s.offers[b] == 0 then
				return
			end
			if Exchange.confirm(s, p.UserId, value) then
				local ok = queue.submit(s.id, { users = { a, b }, offers = { s.offers[a], s.offers[b] } })
				close(s, ok and "Transfer submitted" or "Storage unavailable • check history before retrying")
				if ok then
					task.defer(queue.retry, "work:" .. s.id)
				end
				return
			end
		else
			return
		end
		send(s)
	end)
end
]====]
moduleTradeRuntime.Parent = root
local moduleTrainingGuide = Instance.new("ModuleScript")
moduleTrainingGuide.Name = "TrainingGuide"
moduleTrainingGuide.Source = [====[
-- A local practice guide, never an authority for rewards, ranks or unlocks.
return function(gui, p, page)
	local Run = game:GetService("RunService")
	local steps = {
		{
			"Equip your primary",
			"Press 1 or tap Gun. Aim manually at a target.",
			function()
				return p:GetAttribute("Weapon") == "Gun"
			end,
		},
		{
			"Fire at a target",
			"Aim and fire. Ammo must decrease.",
			function(base)
				return (p:GetAttribute("Ammo") or 999) < base.ammo
			end,
		},
		{
			"Sprint",
			"Hold Shift or tap Sprint and move.",
			function()
				return p:GetAttribute("Sprint") == true
			end,
		},
		{
			"Slide",
			"Reach sprint speed, then Ctrl or Slide.",
			function()
				return p:GetAttribute("Sliding") == true
			end,
		},
		{
			"Slide jump",
			"Jump during a slide. Carry momentum manually.",
			function()
				return p:GetAttribute("Pose") == "SlideJump"
			end,
		},
		{
			"Equip knives",
			"Press 2 or tap Knives.",
			function()
				return p:GetAttribute("Weapon") == "Knife"
			end,
		},
		{
			"Hold and release dash",
			"Q / hold Dash: immediate burst, release to stop. 8–24 studs; 0.6s maximum.",
			function()
				return p:GetAttribute("DashStatus") == "DASHING"
			end,
		},
		{
			"Dash again without swapping",
			"Wait one second after ending; then dash again with knives.",
			function(base)
				return (p:GetAttribute("DashStart") or 0) > base.dash
			end,
		},
		{
			"Wall run",
			"Jump alongside a marked wall. Hold jump; release to wall jump.",
			function()
				return (p:GetAttribute("WallSide") or 0) ~= 0
			end,
		},
		{
			"Use a power",
			"Aim Z, X or V at a target. Each action is manual.",
			function()
				local id = p:GetAttribute("Pose") or ""
				return id:match("[ZXV]$") ~= nil
			end,
		},
		{
			"Manual martial arts",
			"C toggles stance. Use primary and secondary with movement directions.",
			function()
				return p:GetAttribute("Stance") and (p:GetAttribute("AttackDirection") or "") ~= ""
			end,
		},
		{
			"Directional guard",
			"Hold F then W/A/S/D; touch users choose a direction. Match the incoming strike.",
			function()
				return (p:GetAttribute("Guard") or "") ~= ""
			end,
		},
		{
			"Feint",
			"Begin a melee attack, then H during startup.",
			function()
				return p:GetAttribute("Pose") == "Feint"
			end,
		},
		{
			"Compare a Gunsmith build",
			"Open B / Gunsmith. Read exact ADS, movement and recoil trade-offs.",
			function()
				return page.Visible
			end,
		},
	}
	local exercises = {
		{ "Vector", "Z", "Aim at the dummy and launch it with Ascension." },
		{ "Voltage", "V", "Track the moving dummy and manually fire Thunderbolt." },
		{ "Rupture", "X", "Place Detonation on the range, then activate X again while the target is near it." },
		{ "Singularity", "V", "Lead the moving target with the delayed Collapse." },
		{ "Sever", "Z", "Line up Phantom Cut from outside melee range." },
		{ "Inferno", "V", "Land varied manual strikes, then spend heat on Solar Burst." },
		{ "Glitch", "V", "Move several studs, wait for position history, then use Rewind." },
		{ "Resonance", "X", "Land a manual strike, then Echo at the earlier impact point." },
	}
	for _, exercise in exercises do
		local power, key, hint = unpack(exercise)
		table.insert(steps, {
			power .. " practice",
			"Select " .. power .. " in Powers. " .. hint,
			function(base)
				return p:GetAttribute("PracticeCast") == power .. key
					and (p:GetAttribute("PracticeCount") or 0) > base.practice
			end,
		})
	end
	local button = Instance.new("TextButton", gui)
	button.Size = UDim2.fromOffset(150, 32)
	button.Position = UDim2.new(0, 12, 0, 190)
	button.Text = "TRAINING GUIDE"
	button.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
	button.TextColor3 = Color3.new(1, 1, 1)
	local panel = Instance.new("Frame", gui)
	panel.Size = UDim2.new(0.32, 120, 0, 176)
	panel.Position = UDim2.new(0, 12, 0.34, 0)
	panel.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
	panel.Visible = false
	local text = Instance.new("TextLabel", panel)
	text.Size = UDim2.new(1, -20, 1, -48)
	text.Position = UDim2.fromOffset(10, 6)
	text.TextWrapped = true
	text.TextSize = 16
	text.Font = Enum.Font.Gotham
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1, 1, 1)
	local index, base = 1, {}
	local function snapshot()
		base = {
			practice = p:GetAttribute("PracticeCount") or 0,
			ammo = p:GetAttribute("Ammo") or 0,
			dash = p:GetAttribute("DashStart") or 0,
		}
	end
	local function nextStep()
		index += 1
		snapshot()
	end
	local skip = Instance.new("TextButton", panel)
	skip.Size = UDim2.fromOffset(120, 30)
	skip.Position = UDim2.new(0, 8, 1, -36)
	skip.Text = "Skip practice step"
	skip.Activated:Connect(nextStep)
	local close = Instance.new("TextButton", panel)
	close.Size = UDim2.fromOffset(80, 30)
	close.Position = UDim2.new(1, -88, 1, -36)
	close.Text = "Close"
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	button.Activated:Connect(function()
		panel.Visible = not panel.Visible
		index = 1
		snapshot()
	end)
	local elapsed = 0
	Run.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then
			return
		end
		elapsed = 0
		button.Visible = p:GetAttribute("InTraining") == true
		if not button.Visible then
			panel.Visible = false
		end
		if not panel.Visible then
			return
		end
		local step = steps[index]
		if not step then
			text.Text =
				"Practice complete. In team elimination, hold E/touch by a downed ally for 3 seconds to revive at 40 HP. Once per round. K requests help; J captures/releases. No rewards or gameplay unlocks are tied to this guide."
			skip.Visible = false
			return
		end
		skip.Visible = true
		text.Text = string.format("%d / %d • %s\n\n%s", index, #steps, step[1], step[2])
		if step[3](base) then
			nextStep()
		end
	end)
end
]====]
moduleTrainingGuide.Parent = root
local moduleTransferJournal = Instance.new("ModuleScript")
moduleTransferJournal.Name = "TransferJournal"
moduleTransferJournal.Source = [====[
-- Per-profile escrow with a durable commit decision. All callers retry the same ID.
-- storage implements UpdateAsync. Profiles and journals share a store with key prefixes.
local Journal = {}
function Journal.new(storage, clock)
	local service = {}
	local function update(key, fn)
		local ok, value = pcall(function()
			return storage:UpdateAsync(key, fn)
		end)
		return ok and value or nil
	end
	function service.begin(id, a, b, offers)
		if a == b then
			return
		end
		return update("transaction/" .. id, function(old)
			if old then
				return old
			end
			return { id = id, users = { a, b }, offers = offers, phase = "Preparing", created = clock() }
		end)
	end
	function service.recover(id)
		local tx = update("transaction/" .. id, function(old)
			return old
		end)
		if not tx then
			return false
		end
		if tx.phase == "Done" or tx.phase == "Aborted" then
			return true
		end
		if tx.phase == "Preparing" then
			local valid = true
			for i, user in tx.users do
				local rejected = false
				local profile = update("inventory/" .. user, function(p)
					rejected = false
					if not p or p.version ~= 2 then
						return nil
					end
					if p.lock or p.applied[id] then
						return p
					end
					for _, serial in tx.offers[i] do
						if not p.items[serial] or not p.items[serial].tradable then
							rejected = true
							return p
						end
					end
					for _, incoming in tx.offers[3 - i] do
						if p.items[incoming] then
							rejected = true
							return p
						end
					end
					p.lock = id
					return p
				end)
				if not profile then
					return false
				end
				if rejected or profile.lock ~= id then
					valid = false
					break
				end
			end
			tx = update("transaction/" .. id, function(old)
				if old.phase == "Preparing" then
					old.phase = valid and "Committed" or "Aborting"
				end
				return old
			end)
			if not tx then
				return false
			end
		end
		-- Source escrows remain locked until BOTH destination writes are durable.
		for i, user in tx.users do
			local other = update("inventory/" .. tx.users[3 - i], function(p)
				return p
			end)
			if not other then
				return false
			end
			local profile = update("inventory/" .. user, function(p)
				if not p then
					return nil
				end
				if p.applied[id] then
					return p
				end
				if tx.phase == "Committed" then
					if p.lock ~= id or other.lock ~= id then
						return nil
					end
					for _, serial in tx.offers[3 - i] do
						local item = other.escrow and other.escrow[id] and other.escrow[id][serial]
							or other.items[serial]
						if not item then
							return nil
						end
						p.items[serial] = item
					end
					p.escrow = p.escrow or {}
					p.escrow[id] = {}
					for _, serial in tx.offers[i] do
						p.escrow[id][serial] = p.items[serial]
						p.items[serial] = nil
					end
				end
				p.applied[id] = true
				if tx.phase == "Committed" then
					p.history = p.history or {}
					p.history[id] =
						{ peer = tx.users[3 - i], gave = tx.offers[i], received = tx.offers[3 - i], time = tx.created }
				end
				return p
			end)
			if not profile or not profile.applied[id] then
				return false
			end
		end
		-- A terminal decision precedes unlocking. Recovery can repeat cleanup safely.
		tx = update("transaction/" .. id, function(old)
			old.phase = old.phase == "Committed" and "Finalizing"
				or old.phase == "Aborting" and "Releasing"
				or old.phase
			return old
		end)
		if not tx then
			return false
		end
		for _, user in tx.users do
			if
				not update("inventory/" .. user, function(p)
					if not p then
						return nil
					end
					if p.lock == id then
						p.lock = nil
					end
					if p.escrow then
						p.escrow[id] = nil
					end
					return p
				end)
			then
				return false
			end
		end
		return update("transaction/" .. id, function(old)
			if old.phase == "Finalizing" then
				old.phase = "Done"
			elseif old.phase == "Releasing" then
				old.phase = "Aborted"
			end
			return old
		end) ~= nil
	end
	return service
end
return Journal
]====]
moduleTransferJournal.Parent = root
local moduleViewRig = Instance.new("ModuleScript")
moduleViewRig.Name = "ViewRig"
moduleViewRig.Source = [====[
-- Local rigid gauntlets. A separate depth buffer keeps wall surfaces out of the rig.
local Models = require(script.Parent.Models)
local Library = require(script.Parent.MeshLibrary)
local crown = require(script.Parent.CrownTake)
local Motion = require(script.Parent.Motion)
local Arsenal = require(script.Parent.Arsenal)
local Catalog = require(script.Parent.Cosmetics)
local Moves = require(script.Parent.Moves)

local function group(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end
local function block(parent, size, center, color)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Color = color
	part.Size = size
	part.CFrame = CFrame.new(center)
	part.Parent = parent
	return part
end
local function arm(parent, side, sign)
	local glove = group(parent, side .. "Glove")
	local wrist, sleeves = Library.arm(glove, side)
	if not wrist then
		local ink = Color3.fromRGB(26, 32, 49)
		local plate = Color3.fromRGB(56, 69, 96)
		block(glove, Vector3.new(0.155, 0.315, 0.36), Vector3.new(sign * 0.16, 0, 0), plate)
		for i = 0, 3 do
			block(glove, Vector3.new(0.335, 0.108, 0.078), Vector3.new(0, -0.143, 0.138 - 0.092 * i), ink)
		end
		block(glove, Vector3.new(0.23, 0.099, 0.14), Vector3.new(0, 0.135, -0.099), ink)
		wrist = Vector3.new(0.088 * sign, 0, 0.136)
		sleeves = {
			block(glove, Vector3.new(0.376, 0.38, 1), Vector3.new(0, 0, 0.5), ink),
			block(glove, Vector3.new(0.396, 0.403, 0.09), Vector3.new(0, 0, 0.16), plate),
		}
	end
	local bars = {}
	for _, part in sleeves do
		part.Parent = parent
		table.insert(bars, { part, part.Size, part.Position.Z })
	end
	glove.WorldPivot = CFrame.identity
	return function(grip)
		glove:PivotTo(grip)
		local a = grip:PointToWorldSpace(wrist)
		local b = Vector3.new(sign * 1.01, -1.02, 0.18)
		local length = (b - a).Magnitude
		local frame = CFrame.lookAt(a, a + (a - b))
		for _, bar in bars do
			local part, size, z = table.unpack(bar)
			part.Size = Vector3.new(size.X, size.Y, size.Z * length)
			part.CFrame = frame * CFrame.new(0, 0, z * length)
		end
	end
end
local function subgroup(parent, name)
	local moving = group(parent, name .. "Motion")
	for _, part in parent:GetChildren() do
		if part.Name == name then
			part.Parent = moving
		end
	end
	moving.WorldPivot = CFrame.identity
	return moving
end
local function build(world, p, gun, kind, parts)
	local stats = Arsenal.calculate(gun, parts)
	if not stats then
		return
	end
	local rig = { kind = kind, weight = stats.Weight, arms = {}, knives = {} }
	for sign = -1, 1, 2 do
		local side = sign == 1 and "R" or "L"
		rig.arms[sign] = arm(world, side, sign)
		if kind == "Knife" then
			local model = group(world, side .. "Knife")
			local style = p:GetAttribute("Cosmetic_KnifeStyle")
			local pivot = Models.knife(model, nil, CFrame.identity, p:GetAttribute("Cosmetic_KnifeSkin"), style, side)
			local hinge = subgroup(model, "Hinge")
			model.WorldPivot = CFrame.identity
			rig.knives[sign] = { model = model, pivot = pivot, hinge = hinge }
			rig.shape = (Catalog.Items[style] or Catalog.Items[Catalog.Defaults.KnifeStyle]).Look.Shape
		end
	end
	if kind == "Gun" then
		rig.gun = group(world, "Primary")
		rig.mounts = Models.gun(rig.gun, nil, stats, parts, p:GetAttribute("Cosmetic_GunSkin"))
		rig.mag = subgroup(rig.gun, "Magazine")
		rig.gun.WorldPivot = CFrame.identity
	end
	return rig
end

local function around(point, angle)
	return CFrame.new(point) * CFrame.Angles(angle, 0, 0) * CFrame.new(-point)
end

local function draw(rig, p, now, zoom, kick, reduced, dt)
	local id, u, wind, strike = Motion.sample(p, now)
	local amount = reduced and 0.2 or 1
	local blend = 1 - math.exp(-dt * 22)
	local function smooth(key, value)
		rig[key] = (rig[key] or 0) + (value - (rig[key] or 0)) * blend
		return rig[key]
	end
	local sprint = smooth("sprint", p:GetAttribute("Sprint") and 1 or 0)
	local slide = smooth("slide", p:GetAttribute("Sliding") and 1 or 0)
	local wall = smooth("wall", p:GetAttribute("WallSide") or 0)
	local dash = smooth("dash", Motion.dash(p, now))
	local swap = id == "Equip" and Motion.ease(u) or 1 - Motion.ease((now - rig.created) / 0.14)
	local inspect = id == "Inspect" and math.sin(math.pi * u) or 0
	local bounce = amount * sprint * math.sin(now * 14)
	local lean = amount * (wall * 0.29 - slide * 0.17)
	local base = CFrame.new(bounce * 0.046, -0.68 * swap - 0.19 * slide + 0.033 * bounce, 0.09 * slide)
		* CFrame.Angles(-swap * 0.36, 0, lean)
	if rig.gun then
		local mounts = rig.mounts
		local reload = id == "Reload" and math.sin(math.pi * u) or 0
		local reach, drop = 0, 0
		if id == "Reload" then
			reach, drop = Motion.reload(u)
		end
		local pose = CFrame.new(0.52 - 0.26 * inspect, -0.64 - sprint * 0.157 + 0.12 * reload, -1.56)
			* CFrame.Angles(
				-sprint * (0.17 + 0.018 * rig.weight) + 0.12 * inspect,
				0.66 * inspect - 0.21 * sprint,
				-0.49 * reload + 0.32 * inspect
			)
		local aim = CFrame.new(0, -mounts.Sight, -1.65)
		local frame = (base * pose):Lerp(aim, Motion.ease(zoom))
			* CFrame.new(0, 0, kick * 0.047 * amount)
			* CFrame.Angles(kick * 0.008 * amount, 0, 0)
		if (p:GetAttribute("TrickUntil") or 0) > now then
			frame = CFrame.new(0, -1.05, -0.9) * CFrame.Angles(0.5, 0, 0) * frame
		end
		if p:GetAttribute("DownedUntil") then
			frame *= CFrame.new(0, -3, 0)
		end
		local lower = CFrame.new(-drop * 0.176, -drop * 0.49, drop * 0.18)
		rig.gun:PivotTo(frame)
		rig.mag:PivotTo(frame * lower)
		rig.arms[1](frame * CFrame.new(mounts.Right) * CFrame.Angles(math.pi / 2, 0, 0))
		local left = CFrame.new(mounts.Left)
			:Lerp(lower * CFrame.new(mounts.Magazine) * CFrame.Angles(math.pi / 2, 0, 0), reach)
		rig.arms[-1](frame * left)
		return
	end
	local guard = p:GetAttribute("Guard") or ""
	local move = Moves.List[id]
	for sign = -1, 1, 2 do
		local side = sign == 1 and "Right" or "Left"
		local knife = rig.knives[sign]
		local active = move
			and (
				move.Side == side
				or id == "Cross"
				or id == "Sweep"
				or (sign == 1 and (id == "Heavy" or id == "Uppercut"))
			)
		local hook = id == "LeftHook" or id == "RightHook"
		local rising = id == "Uppercut" and strike or 0
		local thrust = active and strike or 0
		local brace = guard ~= "" and (guard == side and 1 or 0.54) or 0
		local lift = guard == "High" and 0.26 or guard == "Low" and -0.16 or 0
		local frame = base
			* CFrame.new(
				sign * (0.61 + (hook and wind * 0.15 or 0) - 0.45 * thrust - 0.23 * brace + 0.084 * dash),
				-0.566
					+ rising * 0.49
					+ 0.11 * inspect
					+ 0.243 * brace
					+ lift
					+ 0.116 * dash
					- 0.08 * sprint
					+ sign * bounce * 0.05,
				-1.114 - 0.567 * thrust - 0.19 * dash + 0.11 * wind
			)
			* CFrame.Angles(
				0.24 + 0.33 * inspect - 0.26 * dash + wind * 0.55,
				sign * (0.24 + (hook and 0.87 or 0.54) * thrust - 0.28 * dash),
				sign * (0.18 + 0.54 * brace + 0.45 * dash)
			)
		local hand = frame
		if knife then
			local hinge = 0
			if inspect > 0 then
				local flick, flip, spin = Motion.inspect(rig.shape, sign, u, reduced)
				if p:GetAttribute("Cosmetic_KnifeInspect") == "sovereignKnifeInspect" then
					local frames = sign == 1 and crown.R or crown.L
					local sample = u * (#frames - 1)
					local index = math.min(math.floor(sample) + 1, #frames - 1)
					local offset = frames[index]:Lerp(frames[index + 1], sample - index + 1)
					frame *= CFrame.identity:Lerp(offset, amount)
				elseif rig.shape == 2 then
					hinge = flip
					frame *= around(knife.pivot, flick)
				elseif rig.shape == 3 and not reduced then
					frame *= around(Vector3.new(0, 0, 0.448), spin)
				else
					frame *= CFrame.Angles(0.17 * inspect, 0, sign * 1.06 * inspect * amount)
				end
			end
			knife.model:PivotTo(frame)
			knife.hinge:PivotTo(frame * around(knife.pivot, hinge))
			hand = frame
			if
				rig.shape == 3
				and inspect > 0
				and not reduced
				and p:GetAttribute("Cosmetic_KnifeInspect") ~= "sovereignKnifeInspect"
			then
				-- Keep the index finger on the ring while the blade rotates.
				hand = frame
					* around(Vector3.new(0, 0, 0.448), -sign * math.pi * 2 * Motion.ease(u))
					* CFrame.new(0, 0, 0.36 * inspect)
			end
		end
		rig.arms[sign](hand)
	end
end

return function(gui, p)
	local screen = Instance.new("ScreenGui")
	screen.Name = "DeadshiftArms"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = gui.DisplayOrder - 1
	screen.Parent = gui.Parent
	local viewport = Instance.new("ViewportFrame", screen)
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(149, 158, 188)
	viewport.LightColor = Color3.fromRGB(251, 242, 228)
	viewport.LightDirection = Vector3.new(0.3, -1, -0.45)
	local camera = Instance.new("Camera", viewport)
	camera.CFrame = CFrame.identity
	camera.FieldOfView = 69
	viewport.CurrentCamera = camera
	local world = Instance.new("WorldModel", viewport)
	local rig
	local dirty = true
	local function rebuild()
		dirty = true
	end
	for _, key in { "Weapon", "Gun", "Stance", "Cosmetic_GunSkin", "Cosmetic_KnifeSkin", "Cosmetic_KnifeStyle" } do
		p:GetAttributeChangedSignal(key):Connect(rebuild)
	end
	for _, slot in Arsenal.Slots do
		p:GetAttributeChangedSignal("Part_" .. slot):Connect(rebuild)
	end
	gui.Destroying:Connect(function()
		screen:Destroy()
	end)
	return function(visible, dt, zoom, kick, reduced)
		screen.Enabled = visible
		if not visible then
			return
		end
		local now = workspace:GetServerTimeNow()
		if dirty then
			local gun = p:GetAttribute("Gun")
			local kind = p:GetAttribute("Stance") and "Hands" or p:GetAttribute("Weapon")
			if not gun or not kind then
				return
			end
			local parts = {}
			for _, slot in Arsenal.Slots do
				parts[slot] = p:GetAttribute("Part_" .. slot)
			end
			world:ClearAllChildren()
			rig = build(world, p, gun, kind, parts)
			if not rig then
				return
			end
			rig.created = now
			dirty = false
		end
		draw(rig, p, now, zoom, kick, reduced, dt)
	end
end
]====]
moduleViewRig.Parent = root
local objects = {root, maps, server, client, preview}
for i, object in ipairs(objects) do
    object:SetAttribute("DeadshiftManaged", true)
    local parent, name = table.unpack(slots[i])
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    object.Parent = parent
end
print("Deadshift release candidate installed. Default mode: Lobby.")
