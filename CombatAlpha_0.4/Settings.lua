local Settings = {}
function Settings.clean(value)
	if
		type(value) ~= "table"
		or (value.fov ~= 75 and value.fov ~= 85 and value.fov ~= 95)
		or type(value.reduced) ~= "boolean"
	then
		return nil
	end
	return { fov = value.fov, reduced = value.reduced }
end
return Settings
