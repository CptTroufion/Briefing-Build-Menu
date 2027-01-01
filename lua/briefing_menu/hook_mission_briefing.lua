local mod_path = ModPath

dofile(mod_path .. "lua/core/bootstrap.lua")
dofile(BriefingEnhanced.ModPath .. "lua/briefing_menu/factory_briefing_node.lua")
dofile(BriefingEnhanced.ModPath .. "lua/skill_tree/controller_skill_tree.lua")
dofile(BriefingEnhanced.ModPath .. "lua/perk_deck/controller_perk_deck.lua")
dofile(BriefingEnhanced.ModPath .. "lua/outfit/service_outfit_menu.lua")
dofile(BriefingEnhanced.ModPath .. "lua/outfit/controller_outfit.lua")
dofile(BriefingEnhanced.ModPath .. "lua/briefing_menu/controller_briefing_menu.lua")
dofile(BriefingEnhanced.ModPath .. "lua/briefing_menu/view_briefing_button.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/service_crew_characters.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/service_crew_character_sync.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/service_crew_loadout.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/service_crew_host_perks.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/service_crew_picker.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/controller_crew_customization.lua")
dofile(BriefingEnhanced.ModPath .. "lua/crew_customization/view_crew_tab.lua")

local BE = BriefingEnhanced
local crew = BE.ControllerCrewCustomization
local crew_tab = BE.ViewCrewTab

BE.HookMissionBriefing = BE.HookMissionBriefing or {}

if not BE.HookMissionBriefing.installed then
	BE.HookMissionBriefing.installed = true

	Hooks:PostHook(MissionBriefingGui, "init", "BriefingBuildMenu_MissionBriefingGui_init", function(gui)
		if BE.AdapterEhi then
			BE.AdapterEhi:install()
		end

		BE.StateBriefingSession:reset()
		BE.FactoryBriefingNode:ensure_all()
		BE.ViewBriefingButton:create(gui)
		if crew_tab then
			crew_tab.attach(gui)
		else
			crew.gui = gui
		end
	end)

	Hooks:PostHook(MissionBriefingGui, "hide", "BriefingBuildMenu_MissionBriefingGui_hide", function(gui)
		if not BE.StateBriefingSession:is_open() then
			return
		end

		if alive(gui._panel) then
			gui._panel:set_alpha(0)
		end

		if alive(gui._fullscreen_panel) then
			gui._fullscreen_panel:set_alpha(0)
		end

		local keep_background = not BE.ServiceSettings
			or BE.ServiceSettings:use_briefing_background()
		local briefing_hud = managers.hud and managers.hud._hud_mission_briefing

		if not keep_background and briefing_hud and briefing_hud._backdrop then
			briefing_hud._backdrop:hide()
		end
	end)

	Hooks:PostHook(MissionBriefingGui, "close", "BriefingBuildMenu_MissionBriefingGui_close", function(gui)
		if BE.StateBriefingSession:is_open() then
			BE.StateBriefingSession:reset()
		end
		if crew.gui == gui then
			crew.gui = nil
		end
	end)

	local original_mouse_pressed = Hooks:GetFunction(MissionBriefingGui, "mouse_pressed")

	Hooks:OverrideFunction(MissionBriefingGui, "mouse_pressed", function(gui, button, x, y)
		local tab = crew_tab and crew_tab.selected(gui)
		if tab and button == Idstring("0") then
			local slot, column = tab:cell_at(x, y)
			if slot then
				tab:set_focus(slot, column)
				tab:open_selection(gui)
				return true
			end
		end

		local build_button = BE.ViewBriefingButton:get(gui)

		if build_button and gui._enabled and not gui._displaying_asset and button == Idstring("0") and build_button:inside(x, y) then
			local state = game_state_machine and game_state_machine:current_state()

			if not (state and state.blackscreen_started and state:blackscreen_started()) then
				managers.menu_component:post_event("menu_enter")
				BE.ControllerBriefingMenu:show()
				return true
			end
		end

		return original_mouse_pressed(gui, button, x, y)
	end)

	local original_mouse_moved = Hooks:GetFunction(MissionBriefingGui, "mouse_moved")

	Hooks:OverrideFunction(MissionBriefingGui, "mouse_moved", function(gui, x, y)
		local build_button = BE.ViewBriefingButton:get(gui)
		local tab = crew_tab and crew_tab.selected(gui)
		if tab then
			local slot, column = tab:cell_at(x, y)
			if slot then
				BE.ViewBriefingButton:set_highlighted(gui, false)
				tab:set_focus(slot, column)
				return true, "link"
			end
		end

		local highlighted = build_button
			and gui._enabled
			and not gui._displaying_asset
			and build_button:inside(x, y)

		BE.ViewBriefingButton:set_highlighted(gui, highlighted == true)

		if highlighted then
			return true, "link"
		end

		return original_mouse_moved(gui, x, y)
	end)

	if crew_tab then
		Hooks:PostHook(MissionBriefingGui, "set_tab", "BriefingEnhanced_Crew_RecordSelection", crew_tab.record_selection)
		Hooks:PostHook(MissionBriefingGui, "update", "BriefingEnhanced_CrewCharactersUpdate", function(gui, t)
			local sync = BE.ServiceCrewCharacterSync
			sync:update(t)
			local perks = BE.ServiceCrewHostPerks
			perks:update(t)
			local tab = crew_tab.selected(gui)
			if tab and (tab._character_generation ~= sync.generation or tab._character_revision ~= sync.last_revision
				or tab._host_perks_generation ~= perks.generation or tab._host_perks_signature ~= perks.signature) then
				tab:refresh()
			end
		end)

		local original_confirm_pressed = Hooks:GetFunction(MissionBriefingGui, "confirm_pressed")
		Hooks:OverrideFunction(MissionBriefingGui, "confirm_pressed", function(gui)
			local tab = crew_tab.selected(gui)
			if tab then
				tab:open_selection(gui)
				return true
			end
			return original_confirm_pressed(gui)
		end)
	end
end
