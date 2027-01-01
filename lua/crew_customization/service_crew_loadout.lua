local BE = BriefingEnhanced

BE.ServiceCrewLoadout = BE.ServiceCrewLoadout or {}
local crew = BE.ServiceCrewLoadout

crew.slot_count = 3
crew.categories = {
	{ id = "character", label = "bbm_crew_character" },
	{ id = "mask", label = "bbm_crew_mask" },
	{ id = "primary", label = "bbm_crew_primary" },
	{ id = "ability", label = "bbm_crew_ability", perk = true },
	{ id = "skill", label = "bbm_crew_boost", perk = true },
	{ id = "player_style", label = "bbm_crew_outfit" },
	{ id = "glove_id", label = "bbm_crew_gloves" }
}

local crafted_categories = { mask = "masks", primary = "primaries" }

local function text(id, fallback)
	local localization = managers.localization
	return id and localization:exists(id) and localization:text(id) or fallback
end

local function empty_choice(category)
	local is_perk = category == "ability" or category == "skill"
	return {
		label = text(is_perk and "bbm_crew_empty" or "bbm_crew_default", is_perk and "EMPTY" or "DEFAULT"),
		unlocked = true
	}
end

local function perk_definitions(category)
	local upgrades = tweak_data.upgrades
	return category == "ability" and upgrades.crew_ability_definitions or upgrades.crew_skill_definitions
end

local function crafted_choice(market, category, slot)
	local item = slot and market:get_crafted_category_slot(crafted_categories[category], slot)
	if not item then
		return
	end

	local mask = category == "mask"
	local data = mask and tweak_data.blackmarket.masks[item.mask_id] or not mask and tweak_data.weapon[item.weapon_id]
	local id = mask and item.mask_id or not mask and item.factory_id and item.factory_id .. "_npc"
	if not data or not id then
		return
	end

	local unlocked
	if mask then
		unlocked = market:crafted_mask_unlocked(slot)
	else
		unlocked = market:is_weapon_allowed_for_crew(item.weapon_id) and market:weapon_unlocked_by_crafted("primaries", slot)
	end
	return {
		id = id,
		slot = slot,
		label = item.custom_name or text(data.name_id, item.mask_id or item.weapon_id),
		unlocked = not item.invalid_unusable and not not unlocked,
		weapon_id = item.weapon_id,
		cosmetics = item.cosmetics
	}
end

local function wearable_choice(market, category, id)
	local glove = category == "glove_id"
	local definitions = glove and tweak_data.blackmarket.gloves or tweak_data.blackmarket.player_styles
	local data = definitions[id]
	if not data then
		return
	end
	local unlocked = glove and market:glove_id_unlocked(id) or not glove and market:player_style_unlocked(id)
	local default = glove and market:get_default_glove_id() or not glove and market:get_default_player_style()
	local label = id == default and text("bbm_crew_default", "DEFAULT") or text(data.name_id, id)
	return { id = id, label = label, unlocked = not not unlocked }
end

local function perk_choice(market, category, id)
	local data = perk_definitions(category)[id]
	if not data then
		return
	end
	return {
		id = id,
		label = text(data.name_id, id),
		description = data.name_id and managers.localization:exists(data.name_id .. "_desc")
			and managers.localization:text(data.name_id .. "_desc", tweak_data.upgrades.crew_descs and tweak_data.upgrades.crew_descs[id]),
		unlocked = not not market:is_crew_item_unlocked(id),
		hud_icon = data.icon
	}
end

function crew:is_available()
	local market = managers and managers.blackmarket
	return market and market.henchman_loadout and market.get_crafted_category and market.get_crafted_category_slot
		and market.crafted_mask_unlocked and market.weapon_unlocked_by_crafted and market.is_weapon_allowed_for_crew
		and market.is_crew_item_unlocked and market.player_style_unlocked and market.glove_id_unlocked
		and market.get_default_player_style and market.get_default_glove_id and market.get_suit_variation
		and market.suit_variation_unlocked and tweak_data and tweak_data.blackmarket and tweak_data.weapon
		and tweak_data.upgrades and tweak_data.upgrades.crew_ability_definitions and tweak_data.upgrades.crew_skill_definitions
end

function crew:current(index, category)
	if category.id == "character" then
		return BE.ServiceCrewCharacters:current(index)
	end
	local market = managers.blackmarket
	local loadout = market:henchman_loadout(index)
	local id = loadout[category.id]
	local choice
	if crafted_categories[category.id] then
		choice = crafted_choice(market, category.id, loadout[category.id .. "_slot"])
		if choice and choice.id ~= id then
			choice = nil
		end
	elseif category.perk then
		choice = id and perk_choice(market, category.id, id)
	else
		local default = category.id == "glove_id" and market:get_default_glove_id() or market:get_default_player_style()
		choice = wearable_choice(market, category.id, id or default)
	end
	-- The character's stock mask may not have a crafted slot.
	if not choice and category.id == "mask" then
		local stock = empty_choice(category.id)
		stock.id = id or "character_locked"
		return stock
	end
	return choice or empty_choice(category.id)
end

function crew:icon(index, category, choice)
	local market = managers.blackmarket
	local texture, rect
	if category.id == "character" then
		texture = choice.id and market:get_character_icon(choice.id)
	elseif category.perk then
		if choice.hud_icon and tweak_data.hud_icons then
			texture, rect = tweak_data.hud_icons:get_icon_data(choice.hud_icon)
		end
	elseif category.id == "mask" and choice.id and market.get_mask_icon then
		local character = BE.ServiceCrewCharacters:current(index).id
			or (market.preferred_henchmen and market:preferred_henchmen(index))
		-- Use the generic stock-mask state if no bot has an explicit character.
		if choice.id ~= "character_locked" or character then
			texture = market:get_mask_icon(choice.id, character)
		end
	elseif category.id == "primary" and choice.weapon_id and market.get_weapon_icon_path then
		texture = market:get_weapon_icon_path(choice.weapon_id, choice.cosmetics)
	elseif category.id == "player_style" and choice.id and market.get_player_style_icon then
		texture = market:get_player_style_icon(choice.id)
	elseif category.id == "glove_id" and choice.id and market.get_glove_icon then
		texture = market:get_glove_icon(choice.id)
	end
	if texture and DB:has(Idstring("texture"), Idstring(texture)) then
		return { texture, rect }
	end
end

function crew:choices(index, category)
	if category.id == "character" then
		return BE.ServiceCrewCharacters:choices(index)
	end
	local market = managers.blackmarket
	local id = category.id
	local current = self:current(index, category)
	local choices = {}
	if crafted_categories[id] then
		for slot in pairs(market:get_crafted_category(crafted_categories[id]) or {}) do
			local choice = crafted_choice(market, id, slot)
			if choice then
				table.insert(choices, choice)
			end
		end
	elseif category.perk then
		local assigned = {}
		for other = 1, self.slot_count do
			local perk = market:henchman_loadout(other)[id]
			if other ~= index and perk then
				assigned[perk] = other
			end
		end
		for perk in pairs(perk_definitions(id)) do
			local choice = perk_choice(market, id, perk)
			choice.assigned = assigned[perk]
			table.insert(choices, choice)
		end
	else
		local blackmarket = tweak_data.blackmarket
		local items = id == "glove_id" and blackmarket.glove_list or blackmarket.player_style_list
		for _, item in ipairs(items or {}) do
			local choice = wearable_choice(market, id, item)
			if choice then
				table.insert(choices, choice)
			end
		end
	end

	table.sort(choices, function(a, b)
		if a.slot then
			return a.slot < b.slot
		end
		return a.label == b.label and a.id < b.id or a.label < b.label
	end)
	if id == "primary" or category.perk then
		table.insert(choices, 1, empty_choice(id))
	end
	for _, choice in ipairs(choices) do
		choice.equipped = choice.id == current.id and choice.slot == current.slot
	end
	return choices
end

function crew:equip(index, category, selection)
	if category.id == "character" then
		return BE.ServiceCrewCharacters:set(index, selection.id)
	end
	if not self:is_available() or type(index) ~= "number" or index < 1 or index > self.slot_count or index % 1 ~= 0 then
		return false
	end

	local market = managers.blackmarket
	local id = category.id
	local choice
	if crafted_categories[id] and selection.slot then
		choice = crafted_choice(market, id, selection.slot)
	elseif category.perk and selection.id then
		choice = perk_choice(market, id, selection.id)
	elseif id == "player_style" or id == "glove_id" then
		choice = wearable_choice(market, id, selection.id)
	elseif not selection.id and (id == "primary" or category.perk) then
		choice = empty_choice(id)
	end
	if not choice or not choice.unlocked or choice.id ~= selection.id then
		return false
	end

	local loadout = market:henchman_loadout(index)
	if id == "player_style" and loadout.player_style ~= choice.id then
		local variation = market:get_suit_variation(choice.id)
		loadout.suit_variation = market:suit_variation_unlocked(choice.id, variation) and variation or "default"
	elseif crafted_categories[id] then
		loadout[id .. "_slot"] = choice.slot
	elseif category.perk and choice.id then
		for other = 1, self.slot_count do
			local other_loadout = market:henchman_loadout(other)
			if other ~= index and other_loadout[id] == choice.id then
				other_loadout[id] = nil
			end
		end
	end
	loadout[id] = choice.id
	return true
end
