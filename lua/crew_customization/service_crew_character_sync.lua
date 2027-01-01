local BE = BriefingEnhanced
local characters = BE.ServiceCrewCharacters
local sync = BE.ServiceCrewCharacterSync or {}
BE.ServiceCrewCharacterSync = sync

local request = "BE_BotCharacters_Request_1"
local snapshot = "BE_BotCharacters_State_1"

function sync:context()
	local session, host, server, offline = characters:context()
	if self.generation ~= characters.generation then
		self.generation = characters.generation
		self.peers = {}
		self.last_revision = -1
		self.next_retry = nil
		self.nonce = tostring(os.time()) .. "_" .. tostring(self.generation)
	end
	return not offline and session, host, server
end

function sync:send(peer_id, nonce)
	local slots = characters.choices_by_slot
	local payload = table.concat({ nonce, characters.revision, slots[1] or "-", slots[2] or "-", slots[3] or "-" }, ",")
	LuaNetworking:SendToPeer(peer_id, snapshot, payload)
end

function sync:publish()
	local session, host = self:context()
	if not session or not host or not LuaNetworking then
		return
	end
	for id, entry in pairs(self.peers) do
		if session:peer(id) == entry.peer then
			self:send(id, entry.nonce)
		else
			self.peers[id] = nil
		end
	end
end

function sync:update(t)
	local session, host, server = self:context()
	if session and not host and server and LuaNetworking and not characters.remote
		and (not self.next_retry or t >= self.next_retry) then
		self.next_retry = t + 5
		-- A client probes only its server; hosts send state only to peers that answer the version contract.
		LuaNetworking:SendToPeer(server:id(), request, self.nonce)
	end
end

function sync:receive(sender, message, data)
	if (message ~= request and message ~= snapshot) or type(data) ~= "string" or #data > 180 or not LuaNetworking then
		return
	end
	local session, host, server = self:context()
	local id = tonumber(sender)
	if not session or not id then
		return
	end
	if message == request then
		local peer = host and session:peer(id)
		if peer and data:match("^%d+_%d+$") and #data <= 32 then
			self.peers[id] = { peer = peer, nonce = data }
			self:send(id, data)
		end
	elseif not host and server and id == server:id() then
		local nonce, revision, a, b, c = data:match("^(%d+_%d+),(%d+),([%w_%-]+),([%w_%-]+),([%w_%-]+)$")
		revision = tonumber(revision)
		if nonce ~= self.nonce or not revision or revision <= self.last_revision or revision > 2147483647 then
			return
		end
		local choices, seen = {}, {}
		for slot, value in ipairs({ a, b, c }) do
			if value ~= "-" then
				if seen[value] or not characters:definition(value) then
					return
				end
				choices[slot] = value
				seen[value] = true
			end
		end
		characters.remote = choices
		self.last_revision = revision
	end
end

if not sync.installed then
	sync.installed = true
	Hooks:Add("NetworkReceivedData", "BriefingEnhanced_CrewCharactersSync", function(sender, message, data)
		sync:receive(sender, message, data)
	end)
end
