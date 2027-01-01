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
