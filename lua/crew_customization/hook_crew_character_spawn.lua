local script = RequiredScript:lower()
dofile(ModPath .. "lua/crew_customization/service_crew_characters.lua")
local service = BriefingEnhanced.ServiceCrewCharacters

if script == "lib/managers/group_ai_states/groupaistatebase" and not service.spawn_hook then
	service.spawn_hook = true
	local original = Hooks:GetFunction(GroupAIStateBase, "spawn_one_teamAI")
	Hooks:OverrideFunction(GroupAIStateBase, "spawn_one_teamAI", function(state, drop_in, name, ...)
		if name or not service:can_edit() or not next(service.choices_by_slot) then
			return original(state, drop_in, name, ...)
		end
		local previous = service.spawning
		service.spawning = true
		local ok, unit = pcall(original, state, drop_in, name, ...)
		service.spawning = previous
		if not ok then
			error(unit, 0)
		end
		return unit
	end)
elseif script == "lib/managers/criminalsmanager" and not service.character_hook then
	service.character_hook = true
	local original = Hooks:GetFunction(CriminalsManager, "get_free_character_name")
	Hooks:OverrideFunction(CriminalsManager, "get_free_character_name", function(criminals)
		if not service.spawning then
			return original(criminals)
		end
		local slot = service:next_spawn_slot(criminals)
		local selected = slot and service.choices_by_slot[slot]
		if selected and service:available(selected, slot) then
			return selected
		end
		local automatic = original(criminals)
		if automatic and service:available(automatic, slot) then
			return automatic
		end
		-- Do not exhaust a later slot's character during an earlier automatic spawn.
		local alternatives = {}
		for _, candidate in ipairs(CriminalsManager.character_names()) do
			local id = CriminalsManager.convert_new_to_old_character_workname(candidate)
			if service:available(id, slot) then
				table.insert(alternatives, id)
			end
		end
		return #alternatives > 0 and alternatives[math.random(#alternatives)] or automatic
	end)
end
