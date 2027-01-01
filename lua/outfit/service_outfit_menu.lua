BriefingEnhanced = BriefingEnhanced or BriefingBuildMenu or {}

local BE = BriefingEnhanced

BE.ServiceOutfitMenu = BE.ServiceOutfitMenu or {}

local CONTEXT_MARKER = "briefing_enhanced_outfit"
local MASK_ALLOWED_ACTIONS = {
	m_equip = true,
	i_stop_move = true
}

local function create_tab(name, populate_method, category, identifier)
	return {
		name = name,
		on_create_func_name = populate_method,
		category = category,
		override_slots = { 3, 3 },
		identifier = identifier,
		[CONTEXT_MARKER] = true
	}
end

local function remove_action(item, action_name)
	for index = #item, 1, -1 do
		if item[index] == action_name then
			table.remove(item, index)
		end
	end
end

function BE.ServiceOutfitMenu:configure_grid(data, topic_id, selected_tab)
	data.topic_id = topic_id
	data.selected_tab = selected_tab or 1
	data.skip_blur = true
	data.use_bgs = true
	data.panel_grid_w_mul = 0.6
	data.is_loadout = true

	return data
end

local function apply_node_defaults(data, topic_id, selected_tab)
	data[CONTEXT_MARKER] = true
	return BE.ServiceOutfitMenu:configure_grid(data, topic_id, selected_tab)
end

local function retain_actions(item, allowed_actions)
	for index = #item, 1, -1 do
		if not allowed_actions[item[index]] then
			table.remove(item, index)
		end
	end
end

function BE.ServiceOutfitMenu:create_node_data(selected_tab)
	local data = {
		create_tab(
			"bm_menu_player_styles",
			"populate_player_styles",
			"player_styles",
			BlackMarketGui.identifiers.player_style
		),
		create_tab(
			"bm_menu_gloves",
			"populate_gloves",
			"gloves",
			BlackMarketGui.identifiers.glove
		)
	}
	data.custom_callback = {
		trd_customize = callback(
			BE.ControllerOutfit,
			BE.ControllerOutfit,
			"open_suit_variations"
		)
	}

	return apply_node_defaults(data, "bm_menu_outfits", selected_tab)
end

function BE.ServiceOutfitMenu:create_suit_variation_node_data(player_style_data)
	local tab = create_tab(
		"bm_menu_suit_variations",
		"populate_suit_variations",
		"suit_variations",
		BlackMarketGui.identifiers.suit_variation
	)
	tab.prev_node_data = player_style_data

	local data = apply_node_defaults({ tab }, "bm_menu_suit_variations", 1)
	data.hide_detection_panel = true
	data.prev_node_data = player_style_data

	return data
end

function BE.ServiceOutfitMenu:create_mask_node_data()
	local crafted_masks = managers.blackmarket:get_crafted_category("masks") or {}
	local rows = tweak_data.gui.MASK_ROWS_PER_PAGE or 3
	local columns = tweak_data.gui.MASK_COLUMNS_PER_PAGE or 3
	local max_pages = tweak_data.gui.MAX_MASK_PAGES or 8
	local items_per_page = rows * columns
	local data = {
		category = "masks"
	}
	local selected_page = 1

	for page = 1, max_pages do
		local first_slot = 1 + items_per_page * (page - 1)
		local slots = {}

		for slot = first_slot, items_per_page * page do
			table.insert(slots, slot)

			if crafted_masks[slot] and crafted_masks[slot].equipped then
				selected_page = page
			end
		end

		local tab = create_tab(
			"masks",
			"populate_masks_new",
			"masks",
			BlackMarketGui.identifiers.mask
		)
		tab.allow_preview = false
		tab.name_localized = managers.localization:to_upper_text("bm_menu_page", {
			page = tostring(page)
		})
		tab.on_create_data = slots
		tab.start_i = first_slot
		tab.override_slots = { columns, rows }

		table.insert(data, tab)
	end

	apply_node_defaults(data, "bm_menu_masks", selected_page)
	data.can_move_over_tabs = true
	data.scroll_tab_anywhere = true
	data.topic_params = {
		weapon_category = managers.localization:text("bm_menu_masks")
	}
	data.search_box_disconnect_callback_name = "on_search_item"

	return data
end

function BE.ServiceOutfitMenu:remove_unsafe_actions(data, action_names)
	if type(data) ~= "table" or not data[CONTEXT_MARKER] then
		return
	end

	for _, item in ipairs(data) do
		if type(item) == "table" then
			for _, action_name in ipairs(action_names) do
				remove_action(item, action_name)
			end
		end
	end
end

function BE.ServiceOutfitMenu:retain_mask_actions(data)
	if type(data) ~= "table" or not data[CONTEXT_MARKER] then
		return
	end

	for _, item in ipairs(data) do
		if type(item) == "table" then
			retain_actions(item, MASK_ALLOWED_ACTIONS)

			if item.empty_slot and item.mid_text then
				item.mid_text.selected_text = item.mid_text.noselected_text
				item.mid_text.selected_color = item.mid_text.noselected_color
			end
		end
	end
end

function BE.ServiceOutfitMenu:is_context(data)
	return type(data) == "table" and data[CONTEXT_MARKER] == true
end
