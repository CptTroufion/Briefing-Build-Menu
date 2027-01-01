dofile(ModPath .. "lua/core/bootstrap.lua")

local BE = BriefingEnhanced

if BE.inventory_background_hooks_installed then
	return
end
BE.inventory_background_hooks_installed = true

local function restore_background(component)
	local state = component._be_inventory_background
	if not state then
		return
	end
	component._be_inventory_background = nil

	for panel, alpha in pairs(state.panel_alpha) do
		if alive(panel) and panel:alpha() == 0 then
			panel:set_alpha(alpha)
		end
	end
	if state.backdrop and state.backdrop._panel == state.backdrop_panel and alive(state.backdrop_panel) then
		state.backdrop:show()
	end
end

local function is_target_inventory(data)
	if type(data) ~= "table" then
		return false
	end
	local category = data.category or (data.buying_weapon and data[1] and data[1].category)
	return data.briefing_enhanced_outfit or data.briefing_enhanced_crew
		or category == "primaries" or category == "secondaries"
end

local function hide_panel(state, panel)
	if alive(panel) and panel:alpha() ~= 0 then
		state.panel_alpha[panel] = panel:alpha()
		panel:set_alpha(0)
	end
end

-- Restore before the new screen takes ownership of the briefing, then apply
-- after vanilla has dimmed the briefing and initialized the inventory.
Hooks:PreHook(MenuComponentManager, "set_active_components", "BriefingEnhanced_RestoreInventoryBackground", restore_background)

Hooks:PostHook(MenuComponentManager, "set_active_components", "BriefingEnhanced_HideInventoryBackground", function(component)
	local menu = managers.menu and managers.menu:active_menu()
	local inventory = component._blackmarket_gui
	local briefing = component._mission_briefing_gui
	if not menu or menu.id ~= "kit_menu" or not briefing or briefing._enabled
		or BE.ServiceSettings:use_briefing_background()
		or not inventory or not is_target_inventory(inventory._data) then
		return
	end

	local state = { panel_alpha = {} }
	component._be_inventory_background = state
	hide_panel(state, briefing._panel)
	hide_panel(state, briefing._fullscreen_panel)

	local hud = managers.hud and managers.hud._hud_mission_briefing
	local backdrop = hud and hud._backdrop
	local panel = backdrop and backdrop._panel
	if alive(panel) and panel:visible() then
		state.backdrop = backdrop
		state.backdrop_panel = panel
		backdrop:hide()
	end
end)

Hooks:PostHook(MenuComponentManager, "close_blackmarket_gui", "BriefingEnhanced_CloseInventoryBackground", restore_background)
