local BE = BriefingEnhanced
local service = BE.ServiceCrewHostPerks or {}
BE.ServiceCrewHostPerks = service

local request = "BE_HostCrewPerks_Request_1"
local snapshot = "BE_HostCrewPerks_State_1"
local fields = { "ability", "skill" }

local function definitions(field)
	local upgrades = tweak_data and tweak_data.upgrades
	return upgrades and (field == "ability" and upgrades.crew_ability_definitions or upgrades.crew_skill_definitions)
end

local function encode(state)
	local values = { tostring(state.count) }
	for slot = 1, 3 do
		local perks = state.slots[slot] or {}
		for _, field in ipairs(fields) do
			table.insert(values, perks[field] or "-")
		end
	end
	return table.concat(values, ",")
end

function service:context()
	local session, host, server, offline = BE.ServiceCrewCharacters:context()
	local generation = BE.ServiceCrewCharacters.generation
	local level_id = Global.game_settings and Global.game_settings.level_id
	local world = managers.criminals
	local group_state = managers.groupai and managers.groupai:state()
	if self.generation ~= generation or self.level_id ~= level_id or self.world ~= world or self.group_state ~= group_state then
		self.generation = generation
		self.level_id = level_id
		self.world = world
		self.group_state = group_state
		self.native_seen = nil
		self.state = nil
		self.signature = nil
		self.remote_state = nil
		self.remote_signature = nil
		self.next_poll = nil
		self.next_refresh = nil
		self.received_at = nil
		self.sequence = 0
		self.last_sequence = 0
		self.epoch = (self.epoch or 0) + 1
		self.nonce = tostring(os.time()) .. "_" .. tostring(self.epoch)
	end
	return session, host, server, offline
end

function service:capture(session, offline)
	local settings = Global.game_settings
	local level = settings and tweak_data.levels and tweak_data.levels[settings.level_id]
	local market = managers.blackmarket
	if not settings or settings.team_ai == nil or not market or not market.henchman_loadout then
		return
	end
	local players = offline and 1 or session and session:amount_of_players()
	if type(players) ~= "number" or players < 1 or players > 4 then
		return
	end
	local count = settings.team_ai and not (level and level.team_ai_off) and math.min(3, 4 - players) or 0
	local state = { count = count, slots = {} }
	for slot = 1, 3 do
		local loadout = slot <= count and market:henchman_loadout(slot, true) or {}
		local perks = {}
		for _, field in ipairs(fields) do
			local id = loadout[field]
			local known = definitions(field)
			if id and (not known or not known[id]) then
				return
			end
			perks[field] = id
		end
		state.slots[slot] = perks
	end
	return state, encode(state)
end

function service:capture_native()
	local name = game_state_machine and game_state_machine:current_state_name()
	local filters = GameStateFilters
	if not filters or not filters.any_ingame or not filters.any_ingame[name] then
		self.native_seen = nil
		return
	end
	local criminals = managers.criminals
	local characters = criminals and criminals.characters and criminals:characters()
	if type(characters) ~= "table" then
		return nil, nil, self.native_seen
	end
	local entries = {}
	local seen_unit = false
	for index, character in pairs(characters) do
		if character.taken and character.data and character.data.ai then
			local unit = character.unit
			if not alive(unit) then
				return nil, nil, true
			end
			seen_unit = true
			local damage = unit.character_damage and unit:character_damage()
			if not (damage and damage.dead and damage:dead()) then
				local base = unit.base and unit:base()
				local loadout = base and base._loadout
				if type(loadout) ~= "table" then
					return nil, nil, true
				end
				local perks = {}
				for _, field in ipairs(fields) do
					local id = loadout[field]
					local known = definitions(field)
					if id and (not known or not known[id]) then
						return nil, nil, true
					end
					perks[field] = id
				end
				table.insert(entries, { key = tostring(character.name or index), perks = perks })
			end
		end
	end
	if #entries > 3 then
		return nil, nil, true
	end
	local playing = filters.any_ingame_playing and filters.any_ingame_playing[name]
	if #entries == 0 and not self.native_seen and not playing and not seen_unit then
		return
	end
	self.native_seen = true
	table.sort(entries, function(a, b) return a.key < b.key end)
	local state = { count = #entries, slots = {} }
	for slot, entry in ipairs(entries) do
		state.slots[slot] = entry.perks
	end
	return state, encode(state), true
end

function service:refresh_state(session, host, offline)
	if self.received_at and (self.clock or 0) - self.received_at > 8 then
		self.remote_state = nil
		self.remote_signature = nil
	end
	local state, signature, observed
	if session or offline then
		state, signature, observed = self:capture_native()
	end
	if observed then
		self.state = state
		self.signature = signature and "native:" .. signature
	elseif host then
		self.state, signature = self:capture(session, offline)
		self.signature = signature and "host:" .. signature
	else
		self.state = self.remote_state
		self.signature = self.remote_signature and "remote:" .. self.remote_signature
	end
	return observed
end

function service:current()
	local session, host, _, offline = self:context()
	self:refresh_state(session, host, offline)
	return self.state
end

function service:update(t)
	local session, host, server, offline = self:context()
	self.clock = t
	if not self.next_refresh or t >= self.next_refresh then
		self.next_refresh = t + 0.5
		self:refresh_state(session, host, offline)
	end
	if host or (self.signature and self.signature:sub(1, 7) == "native:")
		or (self.next_poll and t < self.next_poll) then
		return
	end
	self.next_poll = t + 2
	if session and server and LuaNetworking then
		self.sequence = self.sequence + 1
		LuaNetworking:SendToPeer(server:id(), request, self.nonce .. "," .. self.sequence)
	end
end

function service:receive(sender, message, data)
	if (message ~= request and message ~= snapshot) or type(data) ~= "string" or #data > 512 or not LuaNetworking then
		return
	end
	local session, host, server = self:context()
	local id = tonumber(sender)
	if not session or not id then
		return
	end
	if message == request then
		local nonce, sequence = data:match("^(%d+_%d+),(%d+)$")
		if host and session:peer(id) and nonce and #nonce <= 32 and #sequence <= 10 then
			local _, payload, observed = self:capture_native()
			if not observed then
				_, payload = self:capture(session, false)
			end
			if payload then
				LuaNetworking:SendToPeer(id, snapshot, nonce .. "," .. sequence .. "," .. payload)
			end
		end
		return
	end
	if host or not server or id ~= server:id() then
		return
	end
	local nonce, sequence, payload = data:match("^(%d+_%d+),(%d+),(.+)$")
	sequence = tonumber(sequence)
	if nonce ~= self.nonce or not sequence or sequence <= self.last_sequence or sequence > self.sequence then
		return
	end
	local count, a, b, c, d, e, f = payload:match("^([0-3]),([%w_%-]+),([%w_%-]+),([%w_%-]+),([%w_%-]+),([%w_%-]+),([%w_%-]+)$")
	if not count then
		return
	end
	local state = { count = tonumber(count), slots = {} }
	local values = { a, b, c, d, e, f }
	for slot = 1, 3 do
		local perks = {}
		for column, field in ipairs(fields) do
			local value = values[(slot - 1) * 2 + column]
			if value ~= "-" then
				local known = definitions(field)
				if slot > state.count or not known or not known[value] then
					return
				end
				perks[field] = value
			end
		end
		state.slots[slot] = perks
	end
	self.remote_state = state
	self.remote_signature = payload
	self.last_sequence = sequence
	self.received_at = self.clock or 0
	self:refresh_state(session, false, false)
end

if not service.installed then
	service.installed = true
	Hooks:Add("NetworkReceivedData", "BriefingEnhanced_HostCrewPerks", function(sender, message, data)
		service:receive(sender, message, data)
	end)
end
