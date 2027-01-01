local BE = BriefingEnhanced
local controller = BE.ControllerCrewCustomization
local crew = BE.ServiceCrewLoadout
local base = MissionBriefingTabItem

if not base then
	return
end

local ViewCrewTab = class(base)
BE.ViewCrewTab = ViewCrewTab

local function add_text(panel, data)
	data.font = tweak_data.menu.pd2_small_font
	data.font_size = data.font_size or tweak_data.menu.pd2_small_font_size
	data.color = tweak_data.screen_colors.text
	data.vertical = "center"
	return panel:text(data)
end

local function add_icon(panel, icon, max_height)
	local bitmap = panel:bitmap({
		texture = icon[1],
		texture_rect = icon[2],
		layer = 2
	})
	local rect = icon[2]
	local w = math.max(1, rect and math.abs(rect[3]) or bitmap:texture_width())
	local h = math.max(1, rect and math.abs(rect[4]) or bitmap:texture_height())
	local scale = math.min((panel:w() - 10) / w, max_height / h)
	bitmap:set_size(w * scale, h * scale)
	bitmap:set_center(panel:w() / 2, max_height / 2 + 2)
end

function ViewCrewTab:draw_host_perks(panel, font_size)
	local source = BE.ServiceCrewHostPerks
	local state = source:current()
	self._host_perks_generation = source.generation
	self._host_perks_signature = source.signature
	local line_height = font_size * 0.85
	local title = state and "bbm_crew_host_perks" or "bbm_crew_host_perks_unavailable"
	add_text(panel, {
		w = panel:w(), h = line_height, font_size = font_size * 0.7,
		text = managers.localization:text(title)
	})
	if not state then
		return line_height * 3 + 8
	end
	local has_perks = false
	for slot = 1, state.count do
		has_perks = has_perks or state.slots[slot].ability or state.slots[slot].skill
	end
	if not has_perks then
		add_text(panel, {
			y = line_height, w = panel:w(), h = line_height, font_size = font_size * 0.65,
			text = managers.localization:text("bbm_crew_host_perks_empty")
		})
		return line_height * 3 + 8
	end
	for row, field in ipairs({ "ability", "skill" }) do
		local definitions = field == "ability" and tweak_data.upgrades.crew_ability_definitions
			or tweak_data.upgrades.crew_skill_definitions
		local label_width = math.min(panel:w() * 0.24, font_size * 5)
		add_text(panel, {
			y = row * line_height, w = label_width, h = line_height, font_size = font_size * 0.65,
			text = managers.localization:text(field == "ability" and "bbm_crew_ability" or "bbm_crew_boost")
		})
		for slot = 1, state.count do
			local id = state.slots[slot][field]
			local definition = id and definitions[id]
			local width = (panel:w() - label_width) / 3
			local cell = panel:panel({ x = label_width + (slot - 1) * width, y = row * line_height, w = width - 4, h = line_height })
			local name = definition and managers.localization:text(definition.name_id) or managers.localization:text("bbm_crew_empty")
			local icon = definition and crew:icon(slot, { id = field, perk = true }, { hud_icon = definition.icon })
			local icon_width = icon and line_height or 0
			if icon then
				local holder = cell:panel({ w = icon_width, h = line_height })
				add_icon(holder, icon, line_height - 4)
			end
			local label = add_text(cell, {
				x = icon_width, w = cell:w() - icon_width, h = line_height,
				font_size = font_size * 0.65, text = name
			})
			local _, _, text_width = label:text_rect()
			if text_width > label:w() then
				label:set_font_size(font_size * 0.65 * label:w() / text_width)
			end
		end
	end
	return line_height * 3 + 8
end

function ViewCrewTab:refresh()
	if not alive(self._panel) or not crew:is_available() then
		return
	end

	if alive(self._grid) then
		self._panel:remove(self._grid)
	end
	local grid = self._panel:panel({ x = 6, y = 10, w = self._panel:w() - 12, h = self._panel:h() - 14 })
	self._grid = grid
	self._cells = {}

	local font_size = tweak_data.menu.pd2_small_font_size
	local summary_height = math.ceil(font_size * 2.55 + 8)
	local focus_color = tweak_data.screen_colors.button_stage_2
	local summary = grid:panel({ name = "host_perks_frame", w = grid:w(), h = summary_height - 4 })
	summary:rect({ w = summary:w(), h = 1, color = focus_color })
	summary:rect({ y = summary:h() - 1, w = summary:w(), h = 1, color = focus_color })
	summary:rect({ w = 1, h = summary:h(), color = focus_color })
	summary:rect({ x = summary:w() - 1, w = 1, h = summary:h(), color = focus_color })
	self:draw_host_perks(summary:panel({ x = 5, y = 2, w = summary:w() - 10, h = summary:h() - 4 }), font_size)
	local title_height = math.ceil(font_size * 0.95) + 4
	add_text(grid, {
		name = "crew_configuration_title", y = summary_height,
		w = grid:w(), h = title_height, font_size = font_size * 0.8,
		text = managers.localization:text("bbm_crew_configuration_title")
	})
	local table_top = summary_height + title_height
	local header_height = math.ceil(font_size * 1.6)
	local show_warning = not BE.ServiceCrewCharacters:can_edit()
	local warning_height = show_warning and font_size * 2 or 0
	local caption_height = font_size * 1.3
	local footer_height = caption_height + warning_height
	local sync = BE.ServiceCrewCharacterSync
	self._character_generation = sync.generation
	self._character_revision = sync.last_revision
	local label_width = math.min(grid:w() * 0.16, font_size * 5)
	local gap = 5
	local cell_width = (grid:w() - label_width - gap * #crew.categories) / #crew.categories
	local row_height = math.max(5, math.floor((grid:h() - table_top - header_height - footer_height) / crew.slot_count))
	local cell_height = row_height - 4
	local focus = grid:panel({ layer = 3, w = cell_width, h = cell_height })
	focus:rect({ w = cell_width, h = 1, color = focus_color })
	focus:rect({ y = cell_height - 1, w = cell_width, h = 1, color = focus_color })
	focus:rect({ w = 1, h = cell_height, color = focus_color })
	focus:rect({ x = cell_width - 1, w = 1, h = cell_height, color = focus_color })
	self._focus_frame = focus
	grid:rect({
		name = "crew_header_separator", y = table_top + header_height - 1,
		w = grid:w(), h = 1, color = focus_color
	})

	for column, category in ipairs(crew.categories) do
		add_text(grid, {
			y = table_top,
			x = label_width + (column - 1) * (cell_width + gap),
			w = cell_width,
			h = header_height,
			align = "center",
			wrap = true,
			word_wrap = true,
			font_size = math.min(font_size, cell_width / 6),
			text = managers.localization:text(category.label)
		})
	end

	for index = 1, crew.slot_count do
		local y = table_top + header_height + (index - 1) * row_height
		add_text(grid, {
			y = y, w = label_width - gap, h = row_height,
			text = managers.localization:text("bbm_crew_slot", { SLOT = index })
		})
		local cells = {}
		for column, category in ipairs(crew.categories) do
			local panel = grid:panel({
				x = label_width + (column - 1) * (cell_width + gap),
				y = y + 2,
				w = cell_width,
				h = cell_height
			})
			local choice = crew:current(index, category)
			local icon = crew:icon(index, category, choice)
			if icon then
				add_icon(panel, icon, panel:h() - 4)
			else
				add_text(panel, {
					align = "center", wrap = true, word_wrap = true,
					font_size = math.min(font_size * 0.8, cell_width / 7, cell_height / 2),
					w = panel:w(), h = panel:h(), text = choice.label
				})
			end
			cells[column] = { panel = panel, label = choice.label }
		end
		self._cells[index] = cells
		grid:rect({
			name = "crew_row_separator_" .. index, y = y + row_height - 1,
			w = grid:w(), h = 1, color = focus_color
		})
	end

	self._caption = add_text(grid, {
		layer = 3,
		x = label_width, y = table_top + header_height + row_height * crew.slot_count,
		w = grid:w() - label_width, h = caption_height, font_size = font_size * 0.8, text = ""
	})
	if show_warning then
		add_text(grid, {
			y = grid:h() - warning_height, w = grid:w(), h = warning_height,
			font_size = math.min(font_size * 0.7, grid:w() / 30),
			wrap = true, word_wrap = true, text = managers.localization:text("bbm_crew_character_host_only")
		})
	end
	self:set_focus(self._context.be_crew_slot or 1, self._context.be_crew_column or 1)
end

function ViewCrewTab:set_focus(slot, column)
	if not self._cells then
		return
	end
	self._slot = slot
	self._column = column
	self._context.be_crew_slot = slot
	self._context.be_crew_column = column

	local cell = self._cells[slot][column]
	local category = managers.localization:text(crew.categories[column].label)
	self._focus_frame:set_position(cell.panel:x(), cell.panel:y())
	self._caption:set_text(managers.localization:text("bbm_crew_current", { CATEGORY = category, ITEM = cell.label }))
end

function ViewCrewTab:select(no_sound)
	base.select(self, no_sound)
	self:refresh()
end

function ViewCrewTab:move_up()
	self:set_focus(math.max(1, self._slot - 1), self._column)
end

function ViewCrewTab:move_down()
	self:set_focus(math.min(crew.slot_count, self._slot + 1), self._column)
end

function ViewCrewTab:move_left()
	self:set_focus(self._slot, math.max(1, self._column - 1))
end

function ViewCrewTab:move_right()
	self:set_focus(self._slot, math.min(#crew.categories, self._column + 1))
end

function ViewCrewTab:cell_at(x, y)
	for slot, cells in ipairs(self._cells or {}) do
		for column, cell in ipairs(cells) do
			if cell.panel:inside(x, y) then
				return slot, column
			end
		end
	end
end

function ViewCrewTab:open_selection(gui)
	controller:show_choices(gui, self._slot, crew.categories[self._column])
end

function ViewCrewTab.attach(gui)
	gui._be_crew_tab = nil
	controller.gui = gui
	local data = gui._node and gui._node:parameters().menu_component_data
	local restore_selection = data and data.be_crew_tab_selected
	if data then
		data.be_crew_tab_selected = nil
	end

	local items = gui._items
	if not controller:is_available() or type(items) ~= "table" or #items == 0 then
		return
	end

	-- A foreign tab after Soundtrack owns its existing index. Do not rename or reorder its panels.
	if gui._jukebox_item and items[#items] ~= gui._jukebox_item then
		return
	end

	local index = #items + 1
	local previous = items[index - 1]._tab_text
	local occupied = gui._panel:child("tab_text_" .. index)
	if not alive(previous) or (occupied and occupied ~= gui._next_page)
		or gui._panel:child("tab_text_" .. -index) then
		return
	end

	-- The vanilla controller hint already owns "tab_text_<index>". Give the
	-- final tab distinct panel names, but use the real index for navigation and layout.
	local tab = ViewCrewTab:new(gui._panel, managers.localization:text("bbm_crew_title"), -index)
	tab._index = index
	tab:update_tab_position()
	local right = alive(gui._next_page) and gui._next_page:left() - 5 or gui._panel:w()
	if gui._reduced_to_small_font or tab._tab_text:right() > right then
		tab:reduce_to_small_font()
	end
	local font_size = tweak_data.menu.pd2_small_font_size
	local warning_lines = BE.ServiceCrewCharacters:can_edit() and 0 or 2
	local title_height = math.ceil(font_size * 0.95) + 4
	local minimum_height = font_size * (2.55 + 1.6 + 1.3 + warning_lines + 2.25) + 22 + title_height
	if tab._tab_text:right() > right or tab:panel():h() < minimum_height
		or tab:panel():w() < 375 then
		tab:destroy()
		return
	end

	tab._context = data or {}
	tab._slot = 1
	tab._column = 1
	items[index] = tab
	gui._be_crew_tab = tab
	if restore_selection then
		gui:set_tab(index, true)
	elseif alive(gui._next_page) then
		gui._next_page:show()
	end
end

function ViewCrewTab.record_selection(gui)
	local tab = gui._be_crew_tab
	if tab and gui._items[tab._index] == tab then
		local data = gui._node:parameters().menu_component_data
		data.be_crew_tab_selected = gui._items[gui._selected_item] == tab or nil
	end
end

function ViewCrewTab.selected(gui)
	local tab = gui._be_crew_tab
	if tab and gui._items[gui._selected_item] == tab and gui._enabled
		and alive(gui._fullscreen_panel) and controller:can_open(gui) then
		return tab
	end
end
