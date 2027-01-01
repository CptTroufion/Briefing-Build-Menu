local BE = BriefingEnhanced

BE.AdapterMultipleWeaponModRows = BE.AdapterMultipleWeaponModRows or {}
local adapter = BE.AdapterMultipleWeaponModRows

local function finite(value, low, high, integer)
	return type(value) == "number" and value == value and value >= low and value <= high
		and (not integer or value == math.floor(value))
end

function adapter:get_layout()
	local defaults = BE.ConstantsBriefingEnhanced
	local layout = {
		columns = defaults.WEAPON_MODIFICATION_COLUMNS, rows = defaults.WEAPON_MODIFICATION_ROWS,
		multiple_rows = false
	}
	local ok, rows, columns, height = pcall(function()
		local mods = BLT and BLT.Mods
		local mod = mods and mods:GetModByName("MultipleWeaponModRows")
		local api = BlackMarketModsRows
		if not mod or not mod:IsEnabled() or type(api) ~= "table"
			or type(api.get_rows) ~= "function" or type(api.get_cols) ~= "function"
			or type(api.get_mod_height) ~= "function" then
			return
		end
		return api:get_rows(), api:get_cols(), api:get_mod_height()
	end)
	if ok and finite(rows, 1, 12, true) and finite(columns, 4, 12, true) and finite(height, 0, 0.3) then
		layout.rows, layout.columns, layout.height_multiplier = rows, columns, height
		layout.multiple_rows = true
	end
	layout.page_size = layout.columns * layout.rows
	return layout
end

-- The native normalized height is a request, not permission to cover the footer.
-- Dense grids use compact cells; the selected item's full details remain above.
function adapter:fit(layout, width, available_height, screen_height)
	local gap = math.min(12, math.max(1, math.floor(available_height / (layout.rows * 8))))
	gap = math.min(gap, math.max(1, math.floor(width / (layout.columns * 8))))
	local requested = layout.multiple_rows
		and math.max(layout.rows * 18, (screen_height - 70) * layout.height_multiplier * layout.rows)
		or 170
	local height = math.max(1, math.min(requested, available_height))
	layout.gap = math.min(gap, height / (layout.rows * 2), width / (layout.columns * 2))
	layout.cell_width = (width - layout.gap * (layout.columns - 1)) / layout.columns
	layout.cell_height = (height - layout.gap * (layout.rows - 1)) / layout.rows
	layout.height = height
	return layout
end
