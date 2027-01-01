BriefingEnhanced = BriefingEnhanced or BriefingBuildMenu or {}

local BE = BriefingEnhanced

BE.ServiceSettings = BE.ServiceSettings or {}

local DEFAULTS = {
	use_briefing_background = true
}

function BE.ServiceSettings:load()
	if self._loaded then
		return
	end

	self._loaded = true
	self.values = {}

	for key, value in pairs(DEFAULTS) do
		self.values[key] = value
	end

	local path = SavePath and SavePath .. "briefing_enhanced.json"
	local settings_file = path and io.open(path, "r")

	if not settings_file then
		return
	end

	local content = settings_file:read("*all")
	settings_file:close()

	local success, saved_values = pcall(json.decode, content)

	if success and type(saved_values) == "table" then
		for key, default_value in pairs(DEFAULTS) do
			if type(saved_values[key]) == type(default_value) then
				self.values[key] = saved_values[key]
			end
		end
	end
end

function BE.ServiceSettings:save()
	if not SavePath then
		return false
	end

	local settings_file = io.open(SavePath .. "briefing_enhanced.json", "w+")

	if not settings_file then
		return false
	end

	settings_file:write(json.encode(self.values))
	settings_file:close()

	return true
end

function BE.ServiceSettings:set_use_briefing_background(enabled)
	self:load()
	self.values.use_briefing_background = enabled == true
	self:save()
end

function BE.ServiceSettings:use_briefing_background()
	self:load()

	return self.values.use_briefing_background ~= false
end
