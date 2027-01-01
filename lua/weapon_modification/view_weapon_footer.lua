local BE = BriefingEnhanced
local Component = BE.ComponentWeaponModification
local COLORS = tweak_data.screen_colors

local function fine(text)
	local _, _, w, h = text:text_rect()
	text:set_size(w, h)
end

function Component:_style_footer_button(control, enabled, hovered)
	local palette = tweak_data.screen_colors or COLORS
	local normal = palette.button_stage_3 or palette.text or COLORS.text
	local highlight = palette.button_stage_2 or normal
	control:set_color(hovered and highlight or normal)
	control:set_alpha(1)
end

function Component:_hide_owned(object, alpha, original)
	if not alive(object) then return end
	local states = alpha and self._hidden_alpha or self._hidden_visible
	if states[object] == nil then
		states[object] = original
		if states[object] == nil then
			states[object] = alpha and object:alpha() or object:visible()
		end
	end
	if alpha then object:set_alpha(0) else object:set_visible(false) end
end

function Component:apply_presentation()
	if self._closed then return end
	local briefing = managers.menu_component and managers.menu_component._mission_briefing_gui
	local snapshot = self._briefing_snapshot or {}
	for _, panel in pairs({ briefing and briefing._panel, briefing and briefing._fullscreen_panel }) do
		self:_hide_owned(panel, true, snapshot.briefing_alpha and snapshot.briefing_alpha[panel])
	end
	if briefing then
		self._disabled_briefing = briefing
		briefing._enabled = false
	end
	if not self._keep_background then
		self:_hide_owned(Global and Global.wallet_panel, false)
		local chat = managers.menu_component and managers.menu_component._game_chat_gui
		if chat and self._footer_top then
			self._moved_chat = self._moved_chat or {}
			local button_panel = alive(chat._hud_panel) and chat._hud_panel:child("chat_button_panel")
			for _, panel in pairs({ chat._panel, button_panel }) do
				if alive(panel) then
					-- Crimenet HIDE keeps its panel visible but parks it offscreen.
					-- Moving that panel would reveal it without changing the toggle.
					local hidden_content = panel == chat._panel and chat._is_crimenet_chat
						and chat._crimenet_chat_state ~= true
					if hidden_content then
						self._moved_chat[panel] = nil
					else
						local state = self._moved_chat[panel] or { original = panel:y() }
						panel:set_world_bottom(self._panel:world_y() + self._footer_top - 6)
						state.applied = panel:y()
						self._moved_chat[panel] = state
					end
				end
			end
		end
		local hud = managers.hud and managers.hud._hud_mission_briefing
		local backdrop = hud and hud._backdrop and hud._backdrop._panel
		local original
		if backdrop == snapshot.backdrop_panel then original = snapshot.previous_backdrop_visible end
		self:_hide_owned(backdrop, false, original)
	end
end

function Component:restore_presentation()
	for panel, state in pairs(self._moved_chat or {}) do
		if alive(panel) and panel:y() == state.applied then panel:set_y(state.original) end
	end
	self._moved_chat = nil
	for object, alpha in pairs(self._hidden_alpha or {}) do
		if alive(object) and object:alpha() == 0 then object:set_alpha(alpha) end
	end
	for object, visible in pairs(self._hidden_visible or {}) do
		if alive(object) and not object:visible() then object:set_visible(visible) end
	end
	local snapshot = self._briefing_snapshot
	if snapshot and self._disabled_briefing == snapshot.briefing_gui
		and snapshot.briefing_gui and snapshot.briefing_gui._enabled == false then
		snapshot.briefing_gui._enabled = snapshot.briefing_enabled
	end
	self._disabled_briefing = nil
	self._hidden_alpha, self._hidden_visible = {}, {}
end

function Component:_draw_footer(margin, width, height)
	local no_background = not self._keep_background
	local font = no_background and tweak_data.menu.pd2_large_font or tweak_data.menu.pd2_medium_font
	local size = no_background and tweak_data.menu.pd2_large_font_size or 18
	local back_size = tweak_data.menu.pd2_large_font_size
	local pc = managers.menu:is_pc_controller()
	local back_label = managers.localization:text(pc and "bbm_weapon_back_pc" or "bbm_weapon_back")
	if not pc then
		back_label = managers.localization:get_default_macro("BTN_B") .. " " .. back_label
	end
	local function label(text, label_font, label_size, enabled)
		local control = self._panel:text({ text = text, font = label_font, font_size = label_size,
			color = COLORS.text, layer = 3 })
		self:_style_footer_button(control, enabled, false)
		fine(control)
		return control
	end
	self._back_button = label(back_label, tweak_data.menu.pd2_large_font, back_size, true)
	self._previous_page_button = label(managers.localization:text("bbm_previous_page"), font, size, self._page > 1)
	local page = label(managers.localization:text("bbm_page", { CURRENT = self._page, TOTAL = self._page_count }), font, size, true)
	page:set_color(COLORS.text)
	self._next_page_button = label(managers.localization:text("bbm_next_page"), font, size, self._page < self._page_count)
	local controls = { self._previous_page_button, page, self._next_page_button }
	local gap = no_background and 12 or 18
	local total = self._back_button:w() + gap * 4
	for _, control in ipairs(controls) do total = total + control:w() end
	local scale = math.min(1, (width - margin * 2) / total)
	for _, control in ipairs(controls) do control:set_font_size(size * scale); fine(control) end
	self._back_button:set_font_size(back_size * scale)
	fine(self._back_button)
	local bottom = no_background and height - 32 or height - 8
	self._back_button:set_right(width - margin)
	self._back_button:set_bottom(bottom)
	local x = margin
	for _, control in ipairs(controls) do
		control:set_x(x)
		control:set_center_y(self._back_button:center_y())
		x = control:right() + gap
	end
	if no_background then
		self._wallet_panel = self._panel:panel({ name = "be_weapon_wallet", x = margin,
			y = height - 27, w = width - margin * 2, h = 24, layer = 3 })
		self._wallet_signature = nil
		self:_refresh_wallet()
	else
		local cash = label(managers.experience:cash_string(managers.money:total()),
			tweak_data.menu.pd2_medium_font, 18 * scale, true)
		cash:set_color((COLORS.friend_color or COLORS.text))
		cash:set_x(x + 12)
		cash:set_center_y(self._back_button:center_y())
		if cash:right() > self._back_button:left() - gap then
			local available = self._back_button:left() - gap - cash:x()
			if available > 0 then
				cash:set_font_size(18 * scale * math.min(1, available / math.max(1, cash:w())))
				fine(cash)
			else
				-- The native wallet remains visible in background mode.
				cash:set_visible(false)
			end
		end
	end
	self._footer_top = math.min(self._back_button:top(), self._previous_page_button:top()) - 12
	return self._footer_top
end

function Component:_refresh_wallet()
	local panel = self._wallet_panel
	if not alive(panel) then return end
	local money, experience, safehouse = managers.money, managers.experience, managers.custom_safehouse
	local cash = money:total_string_no_currency()
	local coins = safehouse and safehouse:unlocked() and experience:cash_string(math.floor(safehouse:coins()), "")
	local level = tostring(experience:current_level())
	local signature = cash .. "/" .. tostring(coins) .. "/" .. level
	if signature == self._wallet_signature then return end
	self._wallet_signature = signature
	panel:clear()
	local entries = {
		{ "guis/textures/pd2/shared_wallet_symbol", cash },
		{ "guis/textures/pd2/shared_level_symbol", level }
	}
	if coins then table.insert(entries, 2, { "guis/dlcs/chill/textures/pd2/safehouse/continental_coins_symbol", coins }) end
	local x = 2
	local labels = {}
	for _, entry in ipairs(entries) do
		local icon = panel:bitmap({ texture = entry[1], x = x, w = 16, h = 16 })
		local text = panel:text({ text = entry[2], font = tweak_data.menu.pd2_small_font,
			font_size = tweak_data.menu.pd2_small_font_size, color = COLORS.text })
		fine(text)
		labels[#labels + 1] = { icon, text }
		x = x + 16 + 2 + text:w() + 10
	end
	local scale = math.min(1, panel:w() / x)
	x = 2
	for _, entry in ipairs(labels) do
		local icon, text = entry[1], entry[2]
		icon:set_size(16 * scale, 16 * scale)
		icon:set_x(x)
		icon:set_center_y(panel:h() / 2)
		text:set_font_size(tweak_data.menu.pd2_small_font_size * scale)
		fine(text)
		text:set_x(icon:right() + 2 * scale)
		text:set_center_y(panel:h() / 2)
		x = text:right() + 10 * scale
	end
end

function Component:_highlight_footer(x, y)
	local hovered
	for _, item in ipairs({
		{ self._back_button, true }, { self._previous_page_button, self._page > 1 },
		{ self._next_page_button, self._page < (self._page_count or 1) }
	}) do
		local control, enabled = item[1], item[2]
		if alive(control) then
			local inside = x ~= nil and y ~= nil and control:inside(x, y)
			self:_style_footer_button(control, enabled, inside)
			if inside then hovered = control end
		end
	end
	if hovered and hovered ~= self._footer_hover then managers.menu_component:post_event("highlight") end
	self._footer_hover = hovered
	return hovered ~= nil
end

function Component:update(t)
	if self._closed then return end
	if not self._wallet_update or t >= self._wallet_update then
		self._wallet_update = t + 0.25
		self:_refresh_wallet()
		self:apply_presentation()
	end
end
