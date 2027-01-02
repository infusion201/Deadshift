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
local lastPresentationShot = -math.huge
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
	local heldTouch
	button.InputBegan:Connect(function(input)
		if heldTouch or input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		heldTouch = input
		fn(Enum.UserInputState.Begin)
		local release
		release = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if
				input.UserInputState == Enum.UserInputState.End
				or input.UserInputState == Enum.UserInputState.Cancel
			then
				release:Disconnect()
				heldTouch = nil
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
local hybridWide = false
local hybridButton = Instance.new("TextButton", gui)
hybridButton.Text = "Hybrid • switch zoom [Y]"
hybridButton.Size = UDim2.fromOffset(152, 34)
hybridButton.Position = UDim2.new(0.5, -76, 0.76, 0)
hybridButton.Visible = false
local function hybrid()
	return p:GetAttribute("Weapon") == "Gun"
		and p:GetAttribute("Part_Optic") == "Gate37"
		and p:GetAttribute("Aiming") == true
end
local function toggleHybrid()
	if hybrid() then
		hybridWide = not hybridWide
	end
end
hybridButton.Activated:Connect(toggleHybrid)
UIS.InputBegan:Connect(function(input, used)
	if not used and input.KeyCode == Enum.KeyCode.Y then
		toggleHybrid()
	end
end)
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
	updateView(firstPerson, dt, zoom, recoilPitch, reducedMotion, os.clock() - lastPresentationShot)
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
	hybridButton.Visible = hybrid() and not page.Visible and not cosmeticPage.Visible
	local target = p:GetAttribute("Aiming") and 1 or 0
	local step = dt / math.max(0.01, p:GetAttribute("ADS") or 0.25)
	zoom += math.clamp(target - zoom, -step, step)
	if cam then
		cam.FieldOfView = baseFov
			+ ((baseFov - 15) / ((hybrid() and hybridWide) and 1.2 or p:GetAttribute("Zoom") or 1) - baseFov) * zoom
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
			cosmeticEffects.play(workspace, a, b, UIS.TouchEnabled or preferences.quality == "Low")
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
		lastPresentationShot = os.clock()
		local gun = p:GetAttribute("Gun")
		Audio.play(gun == "Gatehouse" and "Raptor" or gun or "Gun")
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
		require(root.PowerEffects)(
			a,
			b,
			UIS.TouchEnabled or preferences.quality == "Low",
			reducedMotion or preferences.flashes
		)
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
