local mod_path = ModPath

dofile(mod_path .. "lua/core/bootstrap.lua")

local BE = BriefingEnhanced

Hooks:Add("MenuManagerInitialize", "BriefingBuildMenu_MenuManagerInitialize", function()
	function MenuCallbackHandler:briefing_enhanced_set_briefing_background(item)
		BE.ServiceSettings:set_use_briefing_background(item:value() == "on")
	end

	MenuHelper:LoadFromJsonFile(
		BE.ModPath .. "menu/options.json",
		BE,
		BE.ServiceSettings.values
	)
end)
