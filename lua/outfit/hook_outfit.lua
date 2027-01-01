local mod_path = ModPath

dofile(mod_path .. "lua/core/bootstrap.lua")
dofile(BriefingEnhanced.ModPath .. "lua/outfit/service_outfit_menu.lua")
dofile(BriefingEnhanced.ModPath .. "lua/outfit/controller_outfit.lua")

local BE = BriefingEnhanced
local Service = BE.ServiceOutfitMenu

BE.HookOutfit = BE.HookOutfit or {}

if not BE.HookOutfit.installed then
	BE.HookOutfit.installed = true

	Hooks:PostHook(BlackMarketGui, "_setup", "BriefingEnhanced_CrewSingleTitle", function(gui)
		if not gui._data or not gui._data.briefing_enhanced_crew
			or not alive(gui._title_text) or not alive(gui._fullscreen_panel) then
			return
		end
		local title = gui._title_text:text()
		for _, child in ipairs(gui._fullscreen_panel:children()) do
			if child.font_size and child:text() == title then
				child:stop()
				child:hide()
			end
		end
	end)

	Hooks:PostHook(BlackMarketGui, "populate_player_styles", "BriefingBuildMenu_BlackMarketGui_populate_player_styles", function(_, data)
		Service:remove_unsafe_actions(data, { "trd_preview" })
	end)

	Hooks:PostHook(BlackMarketGui, "populate_gloves", "BriefingBuildMenu_BlackMarketGui_populate_gloves", function(_, data)
		Service:remove_unsafe_actions(data, { "hnd_preview", "hnd_customize" })
	end)

	Hooks:PostHook(BlackMarketGui, "populate_suit_variations", "BriefingBuildMenu_BlackMarketGui_populate_suit_variations", function(_, data)
		Service:remove_unsafe_actions(data, { "trd_mod_preview" })
	end)

	Hooks:PostHook(BlackMarketGui, "populate_masks_new", "BriefingBuildMenu_BlackMarketGui_populate_masks_new", function(_, data)
		Service:retain_mask_actions(data)
	end)

end
