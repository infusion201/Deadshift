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
	if
		value.touchLayout ~= nil
		and value.touchLayout ~= "Right"
		and value.touchLayout ~= "Left"
		and value.touchLayout ~= "Raised"
	then
		return nil
	end
	out.touchLayout = value.touchLayout or "Right"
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
