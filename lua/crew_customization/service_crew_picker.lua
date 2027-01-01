local BE = BriefingEnhanced
local crew = BE.ServiceCrewLoadout
local grid_category = "briefing_enhanced_crew"

BE.ServiceCrewPicker = BE.ServiceCrewPicker or {}
local picker = BE.ServiceCrewPicker

local function text(id, macros)
	return managers.localization:text(id, macros)
end

local function card_data(index, category, position, choice)
	if not choice then
		return {
			name = "empty", name_localized = "", category = grid_category, slot = position,
			empty_slot = true, unlocked = true, buttons = {}
		}
	end

	local icon = crew:icon(index, category, choice)
	local card = {
		name = choice.id or "briefing_enhanced_default",
		name_localized = choice.label,
		category = grid_category,
		slot = position,
		bitmap_texture = icon,
		equipped = choice.equipped,
		unlocked = choice.unlocked,
		crew_choice = choice,
		buttons = choice.unlocked and not choice.equipped and { "custom_select" } or {}
	}
	if icon and category.perk and choice.id and (choice.equipped or choice.assigned) then
		card.bitmap_color = Color(1, 0.50, 0.50, 0.50)
	end
	if not choice.unlocked then
		card.lock_texture = "guis/textures/pd2/lock_incompatible"
		if category.perk and choice.id then
			card.buttons = { "ci_unlock" }
		end
	end
	if not icon then
		card.mid_text = {
			noselected_text = choice.label,
			selected_text = choice.label,
			noselected_color = tweak_data.screen_colors.text,
			selected_color = tweak_data.screen_colors.button_stage_2,
			font = tweak_data.menu.pd2_small_font,
			font_size = tweak_data.menu.pd2_small_font_size,
			no_upper = true
		}
	end
	return card
end

local function build_page(index, category, first, capacity)
	return function(tab)
		local choices = crew:choices(index, category)
		for cell = 1, capacity do
			local position = first + cell - 1
			tab[cell] = card_data(index, category, position, choices[position])
		end
	end
end

function picker:create_node(index, category, on_select)
	local choices = crew:choices(index, category)
	local columns = category.perk and 4 or 3
	local rows = 3
	local capacity = columns * rows
	local pages = math.max(1, math.ceil(#choices / capacity))
	local selected_page = 1
	local data = {}

	for page = 1, pages do
		local first = (page - 1) * capacity + 1
		-- A neutral category keeps native player inventory actions out of these grids.
		table.insert(data, {
			name = "bbm_crew_title",
			name_localized = pages == 1 and text(category.label)
				or text("bm_menu_page", { page = tostring(page) }),
			category = grid_category,
			-- Vanilla Crew Management leaves this unset on builds whose
			-- identifiers table does not define "custom".
			identifier = BlackMarketGui.identifiers.custom,
			override_slots = { columns, rows },
			on_create_func = build_page(index, category, first, capacity)
		})
		for i = first, math.min(first + capacity - 1, #choices) do
			if choices[i].equipped then
				selected_page = page
				break
			end
		end
	end

	BE.ServiceOutfitMenu:configure_grid(data, "bbm_crew_picker_title", selected_page)
	data.topic_params = { SLOT = index, CATEGORY = text(category.label) }
	data.hide_detection_panel = true
	data.can_move_over_tabs = true
	data.scroll_tab_anywhere = true
	data.briefing_enhanced_crew = true
	data.custom_callback = {
		custom_select = function(card, gui)
			local choice = card and card.crew_choice
			if gui and gui._data and gui._data.briefing_enhanced_crew and choice and choice.unlocked then
				on_select(choice, gui)
			end
		end,
		ci_unlock = function(card, gui)
			local choice = card and card.crew_choice
			if category.perk and choice and choice.id and gui and gui._data and gui._data.briefing_enhanced_crew
				and not managers.blackmarket:is_crew_item_unlocked(choice.id) then
				gui:buy_crew_item_callback({
					name = choice.id,
					name_localized = choice.label,
					category = category.id
				})
			end
		end
	}
	data.custom_update_text_info = function(card, lines)
		local choice = card.crew_choice
		if choice then
			lines[1].text = choice.slot and text("bbm_crew_inventory_slot", { ITEM = choice.label, SLOT = choice.slot }) or choice.label
			lines[2].text = choice.description or ""
			if not choice.unlocked then
				lines[3].text = category.perk and text("menu_data_crew_item_unlock_cost", {
					cost = managers.blackmarket:crew_item_cost(choice.id)
				}) or text("bbm_crew_locked")
			elseif choice.equipped then
				lines[3].text = text("bbm_part_equipped")
			elseif choice.assigned then
				lines[3].text = text("bbm_crew_move_from", { SLOT = choice.assigned })
			end
		elseif #choices == 0 then
			lines[1].text = text("bbm_crew_not_available")
		end
	end
	return data
end
