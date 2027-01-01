local BE = BriefingEnhanced
local crew = BE.ServiceCrewLoadout

BE.ControllerCrewCustomization = BE.ControllerCrewCustomization or {}
local controller = BE.ControllerCrewCustomization

local function text(id, macros)
	return managers.localization:text(id, macros)
end

local function crew_intro()
	return text(BE.ServiceCrewCharacters:can_edit() and "bbm_crew_intro" or "bbm_crew_character_host_only")
end

local function add_back(options, callback_func)
	table.insert(options, {
		text = text("bbm_crew_back"),
		callback = callback_func,
		is_cancel_button = true
	})
end

function controller:is_available()
	local gui = self.gui
	return gui and alive(gui._panel) and QuickMenu and managers.system_menu and crew:is_available()
end

local function in_briefing()
	local state = game_state_machine and game_state_machine:current_state()
	local menu = managers.menu and managers.menu:active_menu()
	return menu and menu.id == "kit_menu"
		and not (state and state.blackscreen_started and state:blackscreen_started())
end

function controller:can_open(gui)
	return gui == self.gui and self:is_available() and not gui._displaying_asset and in_briefing()
end

function controller:show_slots(gui)
	if not self:can_open(gui) then
		return
	end
	local options = {}
	for index = 1, crew.slot_count do
		local slot = index
		table.insert(options, {
			text = text("bbm_crew_slot", { SLOT = slot }),
			is_focused_button = self.fallback_slot == slot,
			callback = function()
				self:show_slot(gui, slot)
			end
		})
	end
	add_back(options)
	QuickMenu:new(text("bbm_crew_title"), crew_intro(), options, true)
end

function controller:show_slot(gui, slot)
	if not self:can_open(gui) then
		return
	end
	local options = {}
	self.fallback_slot = slot
	for _, category in ipairs(crew.categories) do
		local selected_category = category
		table.insert(options, {
			text = text("bbm_crew_current", {
				CATEGORY = text(category.label),
				ITEM = crew:current(slot, category).label
			}),
			is_focused_button = self.fallback_category == category,
			callback = function()
				self.fallback_category = selected_category
				self:show_choices(gui, slot, selected_category)
			end
		})
	end
	add_back(options, function()
		self:show_slots(gui)
	end)
	QuickMenu:new(text("bbm_crew_slot", { SLOT = slot }), crew_intro(), options, true)
end

function controller:show_choices(gui, slot, category)
	if not self:can_open(gui) then
		return
	end
	if category.id == "character" and not BE.ServiceCrewCharacters:can_edit() then
		return
	end
	if not BlackMarketGui or not BlackMarketGui.identifiers then
		BE.ServiceDialog:show_error("bbm_open_error", text("bbm_crew_picker_unavailable"))
		return
	end

	local data = BE.ServiceCrewPicker:create_node(slot, category, function(choice, grid)
		if not in_briefing() or managers.menu_component._blackmarket_gui ~= grid then
			return
		end
		if crew:equip(slot, category, choice) then
			managers.menu:back(true)
		else
			BE.ServiceDialog:show_error("bbm_open_error", text("bbm_crew_not_available"))
		end
	end)
	BE.ControllerOutfit:open_node_data(data)
end
