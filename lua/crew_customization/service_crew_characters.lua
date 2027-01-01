BriefingEnhanced = BriefingEnhanced or BriefingBuildMenu or {}
local BE = BriefingEnhanced
local service = BE.ServiceCrewCharacters or {}
BE.ServiceCrewCharacters = service

local solo = {}

function service:context()
	local session = managers.network and managers.network:session()
	local server = session and session:server_peer()
	local local_peer = session and session:local_peer()
	local offline = Global.game_settings and Global.game_settings.single_player
	-- HostNetworkSession can leave server_peer unset; the engine role is authoritative.
	local authoritative = Network and Network:is_server() and not not (offline or local_peer)
	local identity = session or (offline and solo)
	if identity ~= self.session or server ~= self.server or authoritative ~= self.authoritative then
		self.session = identity
		self.server = server
		self.authoritative = authoritative
		self.choices_by_slot = {}
		self.remote = nil
		self.revision = 0
		self.generation = (self.generation or 0) + 1
	end
	return session, not not authoritative, server, not not offline
end

function service:can_edit()
	local _, host = self:context()
	return host
end

function service:definition(id)
	if type(id) ~= "string" or not CriminalsManager then
		return
	end
	local criminals = tweak_data.criminals and tweak_data.criminals.character_names
	for _, name in ipairs(criminals or {}) do
		local canonical = CriminalsManager.convert_new_to_old_character_workname(name)
		if canonical == id then
			local characters = tweak_data.blackmarket.characters
			local modern = CriminalsManager.convert_old_to_new_character_workname(id)
			return characters[id] or characters[modern] or (characters.locked and characters.locked[modern])
		end
	end
end

function service:available(id, slot)
	local definition = self:definition(id)
	if not definition or (definition.dlc and not managers.dlc:is_dlc_unlocked(definition.dlc)) then
		return false
	end
	local criminals = managers.criminals
	if criminals then
		local level_id = Global.game_settings and Global.game_settings.level_id
		local level_known = level_id and tweak_data.levels and tweak_data.levels[level_id]
		if criminals:character_taken_by_name(id) or (level_known and criminals:is_character_as_AI_level_blocked(id)) then
			return false
		end
	end
	local session = managers.network and managers.network:session()
	if session then
		local local_peer = session:local_peer()
		if local_peer and CriminalsManager.convert_new_to_old_character_workname(local_peer:character()) == id then
			return false
		end
		for _, peer in pairs(session:peers()) do
			if CriminalsManager.convert_new_to_old_character_workname(peer:character()) == id then
				return false
			end
		end
	elseif managers.blackmarket.get_preferred_character
		and CriminalsManager.convert_new_to_old_character_workname(managers.blackmarket:get_preferred_character()) == id then
		return false
	end
	for assigned, name in pairs(self.choices_by_slot) do
		if slot ~= assigned and name == id then
			return false
		end
	end
	return true
end

function service:set(slot, id)
	if not self:can_edit() or type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 3
		or (id ~= nil and not self:available(id, slot)) then
		return false
	end
	self.choices_by_slot[slot] = id
	self.revision = self.revision + 1
	if BE.ServiceCrewCharacterSync then
		BE.ServiceCrewCharacterSync:publish()
	end
	return true
end

function service:label(id)
	local localization = managers.localization
	if not id then
		return localization:text("bbm_crew_character_auto")
	end
	local definition = self:definition(id)
	local name_id = definition and definition.name_id or "menu_" .. id
	return localization:exists(name_id) and localization:text(name_id) or id
end

function service:current(slot)
	if not self:can_edit() and not self.remote then
		return { label = managers.localization:text("bbm_crew_character_pending") }
	end
	local id = (self.remote or self.choices_by_slot)[slot]
	return { id = id, label = self:label(id) }
end

function service:choices(slot)
	if not self:can_edit() then
		return {}
	end
	local current = self.choices_by_slot[slot]
	local choices = { { label = self:label(), unlocked = true, equipped = not current } }
	local seen = {}
	for _, name in ipairs(tweak_data.criminals.character_names) do
		local id = CriminalsManager.convert_new_to_old_character_workname(name)
		if not seen[id] and (id == current or self:available(id, slot)) then
			seen[id] = true
			table.insert(choices, { id = id, label = self:label(id), unlocked = true, equipped = id == current })
		end
	end
	return choices
end

function service:next_spawn_slot(criminals)
	for slot = 1, 3 do
		local reservation = criminals._loadout_slots and criminals._loadout_slots[slot]
		local character = reservation and criminals._characters[reservation.char_index]
		if reservation and (not character or not character.taken or not character.data.ai) then
			return slot
		end
	end
end
