local M = {
	_initialized = false,
	_lualine_refresh_pending = false,
	_syncing = false,
	_timer = nil,
}

-- The editor follows the same semantic roles as Ghostty. Surfaces are kept
-- opaque enough to remain readable when the terminal is using macOS glass.
local palettes = {
	dark = {
		bg = "#161617",
		surface = "#232326",
		elevated = "#2c2c2e",
		cursorline = "#2c2c2e",
		text = "#f5f5f7",
		secondary = "#a1a1a6",
		muted = "#8e8e93",
		divider = "#6e6e73",
		selection = "#304d72",
		selection_text = "#f5f5f7",
		blue = "#409cff",
		blue_bright = "#409cff",
		blue_fill = "#409cff",
		on_accent = "#161617",
		cyan = "#64d2ff",
		cyan_bright = "#70d7ff",
		green = "#30d158",
		yellow = "#ffd60a",
		orange = "#ff9f0a",
		red = "#ff453a",
		red_bright = "#ff6961",
		purple = "#c77dff",
		purple_bright = "#c77dff",
		added_bg = "#183d24",
		changed_bg = "#142b47",
		deleted_bg = "#4a2020",
		info_bg = "#142b47",
		warn_bg = "#5a4312",
		error_bg = "#4a2020",
		hint_bg = "#173f4a",
	},
	light = {
		bg = "#f5f5f7",
		surface = "#ffffff",
		elevated = "#e8e8ed",
		cursorline = "#ececf1",
		text = "#1d1d1f",
		secondary = "#343436",
		muted = "#343436",
		divider = "#343436",
		selection = "#b9d9ff",
		selection_text = "#1d1d1f",
		blue = "#00366b",
		blue_bright = "#002f5f",
		blue_fill = "#00366b",
		on_accent = "#ffffff",
		cyan = "#003b44",
		cyan_bright = "#003b44",
		green = "#004015",
		yellow = "#493000",
		orange = "#542400",
		red = "#73000c",
		red_bright = "#73000c",
		purple = "#49205e",
		purple_bright = "#49205e",
		added_bg = "#dcefe0",
		changed_bg = "#e5effa",
		deleted_bg = "#f9dddd",
		info_bg = "#e5effa",
		warn_bg = "#f5e8c7",
		error_bg = "#f9dddd",
		hint_bg = "#d9eff2",
	},
}

local function normalize_background(value)
	if value == "light" or value == "dark" then
		return value
	end
	return nil
end

local function environment_override()
	return normalize_background(vim.env.NVIM_THEME)
end

local function macos_background()
	if vim.fn.executable("defaults") ~= 1 then
		return nil
	end

	local result = vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }):wait()
	local output = vim.trim((result.stdout or "") .. "\n" .. (result.stderr or ""))
	if result.code == 0 then
		return output:match("Dark") and "dark" or "light"
	end

	-- macOS returns a non-zero status when the light-mode preference is absent.
	local lower_output = output:lower()
	if lower_output:match("could not find key") or lower_output:match("does not exist") then
		return "light"
	end
	return nil
end

local function terminal_background()
	local colorfgbg = vim.env.COLORFGBG or ""
	local background = colorfgbg:match(";(%d+)$")
	if background then
		return tonumber(background) >= 7 and "light" or "dark"
	end
	return normalize_background(vim.o.background) or "dark"
end

function M.detect_background()
	local override = environment_override()
	if override then
		return override
	end

	if vim.fn.has("mac") == 1 then
		return macos_background() or normalize_background(vim.o.background) or "dark"
	end
	return terminal_background()
end

function M.palette()
	return palettes[normalize_background(vim.o.background) or "dark"]
end

function M.lualine_theme()
	local p = M.palette()
	local function mode(accent)
		return {
			a = { fg = p.on_accent, bg = accent, gui = "bold" },
			b = { fg = p.secondary, bg = p.surface },
			c = { fg = p.text, bg = p.surface },
		}
	end

	return {
		normal = mode(p.blue_fill),
		insert = mode(p.green),
		visual = mode(p.purple),
		replace = mode(p.red),
		command = mode(p.orange),
		terminal = mode(p.cyan),
		inactive = {
			a = { fg = p.secondary, bg = p.surface },
			b = { fg = p.secondary, bg = p.surface },
			c = { fg = p.secondary, bg = p.surface },
		},
	}
end

local function refresh_lualine()
	if not package.loaded.lualine or M._lualine_refresh_pending then
		return
	end

	M._lualine_refresh_pending = true
	vim.schedule(function()
		M._lualine_refresh_pending = false
		if package.loaded.lualine then
			require("lualine").setup()
		end
	end)
end

function M.apply()
	local p = M.palette()
	if not M._initialized then
		vim.cmd("highlight clear")
		if vim.fn.exists("syntax_on") == 1 then
			vim.cmd("syntax reset")
		end
		M._initialized = true
	end

	vim.g.colors_name = "apple-system"
	local groups = {
		Normal = { fg = p.text, bg = "NONE" },
		NormalNC = { fg = p.secondary, bg = "NONE" },
		NormalFloat = { fg = p.text, bg = p.surface },
		FloatBorder = { fg = p.divider, bg = p.surface },
		FloatTitle = { fg = p.blue_bright, bg = p.surface, bold = true },
		FloatShadow = { bg = "NONE", blend = 20 },
		FloatShadowThrough = { bg = "NONE", blend = 30 },
		EndOfBuffer = { fg = p.muted },
		Cursor = { fg = p.bg, bg = p.blue_bright },
		lCursor = { fg = p.bg, bg = p.blue_bright },
		TermCursor = { fg = p.bg, bg = p.blue_bright },
		CursorLine = { bg = p.cursorline },
		CursorColumn = { bg = p.cursorline },
		CursorLineNr = { fg = p.blue_bright, bg = p.cursorline, bold = true },
		LineNr = { fg = p.muted },
		SignColumn = {},
		ColorColumn = { bg = p.surface },
		Visual = { fg = p.selection_text, bg = p.selection, bold = true },
		Search = { fg = p.on_accent, bg = p.orange, bold = true },
		IncSearch = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		CurSearch = { link = "IncSearch" },
		MatchParen = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		WinSeparator = { fg = p.divider },
		Folded = { fg = p.secondary, bg = p.surface, italic = true },
		FoldColumn = { fg = p.muted },
		NonText = { fg = p.muted },
		Whitespace = { fg = p.divider },
		SpecialKey = { fg = p.muted },
		Pmenu = { fg = p.text, bg = p.surface },
		PmenuSel = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		PmenuSbar = { bg = p.elevated },
		PmenuThumb = { bg = p.muted },
		StatusLine = { fg = p.text, bg = p.surface },
		StatusLineNC = { fg = p.secondary, bg = p.surface },
		WinBar = { fg = p.secondary, bg = p.surface },
		WinBarNC = { fg = p.secondary, bg = p.surface },
		TabLine = { fg = p.secondary, bg = p.surface },
		TabLineSel = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		TabLineFill = { fg = p.secondary, bg = p.surface },
		Directory = { fg = p.blue_bright },
		Title = { fg = p.text, bold = true },
		ErrorMsg = { fg = p.on_accent, bg = p.red, bold = true },
		WarningMsg = { fg = p.on_accent, bg = p.orange, bold = true },
		MoreMsg = { fg = p.on_accent, bg = p.green, bold = true },
		Question = { fg = p.blue_bright, bold = true },
		ModeMsg = { fg = p.secondary, bold = true },

		Comment = { fg = p.secondary, italic = true },
		Constant = { fg = p.orange },
		String = { fg = p.green },
		Character = { fg = p.green },
		Number = { fg = p.orange },
		Boolean = { fg = p.orange, bold = true },
		Identifier = { fg = p.text },
		Function = { fg = p.blue_bright },
		Statement = { fg = p.purple_bright },
		Keyword = { fg = p.purple_bright },
		Operator = { fg = p.secondary },
		PreProc = { fg = p.orange },
		Type = { fg = p.cyan_bright },
		Special = { fg = p.cyan_bright },
		Underlined = { fg = p.blue_bright, underline = true },
		Todo = { fg = p.bg, bg = p.yellow, bold = true },
		["@markup.heading.1.delimiter.vimdoc"] = { fg = p.blue_bright, bold = true, underdouble = true },
		["@markup.heading.2.delimiter.vimdoc"] = { fg = p.blue_bright, bold = true, underline = true },

		DiagnosticError = { fg = p.red_bright },
		DiagnosticWarn = { fg = p.orange },
		DiagnosticInfo = { fg = p.blue_bright },
		DiagnosticHint = { fg = p.cyan_bright },
		DiagnosticSignError = { fg = p.red_bright },
		DiagnosticSignWarn = { fg = p.orange },
		DiagnosticSignInfo = { fg = p.blue_bright },
		DiagnosticSignHint = { fg = p.cyan_bright },
		DiagnosticVirtualTextError = { fg = p.red_bright, bg = p.error_bg },
		DiagnosticVirtualTextWarn = { fg = p.orange, bg = p.warn_bg },
		DiagnosticVirtualTextInfo = { fg = p.blue_bright, bg = p.info_bg },
		DiagnosticVirtualTextHint = { fg = p.cyan_bright, bg = p.hint_bg },
		DiagnosticUnderlineError = { undercurl = true, sp = p.red_bright },
		DiagnosticUnderlineWarn = { undercurl = true, sp = p.orange },
		DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue_bright },
		DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan_bright },
		LspInlayHint = { fg = p.secondary, bg = p.surface, italic = true },
		LspReferenceText = { bg = p.selection },
		LspReferenceRead = { bg = p.selection },
		LspReferenceWrite = { bg = p.selection },

		DiffAdd = { fg = p.green, bg = p.added_bg },
		DiffChange = { fg = p.blue_bright, bg = p.changed_bg },
		DiffDelete = { fg = p.red_bright, bg = p.deleted_bg },
		DiffText = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		GitSignsAdd = { fg = p.green },
		GitSignsChange = { fg = p.blue_bright },
		GitSignsDelete = { fg = p.red_bright },

		TelescopeBorder = { fg = p.divider, bg = p.surface },
		TelescopeNormal = { fg = p.text, bg = p.surface },
		TelescopePromptNormal = { fg = p.text, bg = p.elevated },
		TelescopePromptBorder = { fg = p.blue_bright, bg = p.elevated },
		TelescopePromptTitle = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		TelescopeResultsTitle = { fg = p.secondary, bg = p.surface },
		TelescopePreviewTitle = { fg = p.secondary, bg = p.surface },
		TelescopeSelection = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		TelescopeSelectionCaret = { fg = p.blue_bright, bg = p.surface, bold = true },
		TelescopeMatching = { fg = p.blue_bright, bold = true },
		CmpItemAbbrMatch = { fg = p.blue_bright, bold = true },
		CmpItemAbbrMatchFuzzy = { fg = p.blue_bright, underline = true },
		CmpItemAbbrDeprecated = { fg = p.muted, strikethrough = true },
		NeoTreeDirectoryName = { fg = p.blue_bright },
		NeoTreeDirectoryIcon = { fg = p.blue_bright },
		NeoTreeRootName = { fg = p.blue_bright, bold = true },
		NeoTreeGitAdded = { fg = p.green },
		NeoTreeGitModified = { fg = p.orange },
		NeoTreeGitDeleted = { fg = p.red_bright },
		IblIndent = { fg = p.divider },
		IblScope = { fg = p.muted },
		TroubleNormal = { fg = p.text, bg = p.surface },
		TroubleCount = { fg = p.blue_bright, bold = true },
		WhichKey = { fg = p.blue_bright },
		WhichKeyDesc = { fg = p.text },
		WhichKeyGroup = { fg = p.cyan_bright },
		LazyButtonActive = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		LazyH1 = { fg = p.on_accent, bg = p.blue_fill, bold = true },

		["@comment"] = { link = "Comment" },
		["@string"] = { link = "String" },
		["@character"] = { link = "Character" },
		["@number"] = { link = "Number" },
		["@boolean"] = { link = "Boolean" },
		["@constant"] = { link = "Constant" },
		["@constant.builtin"] = { fg = p.orange, bold = true },
		["@variable"] = { fg = p.text },
		["@variable.builtin"] = { fg = p.purple_bright },
		["@parameter"] = { fg = p.orange },
		["@property"] = { fg = p.cyan_bright },
		["@field"] = { fg = p.cyan_bright },
		["@function"] = { link = "Function" },
		["@function.call"] = { fg = p.blue_bright },
		["@function.method"] = { fg = p.blue_bright },
		["@method"] = { fg = p.blue_bright },
		["@constructor"] = { fg = p.cyan_bright },
		["@keyword"] = { link = "Keyword" },
		["@keyword.return"] = { fg = p.purple_bright, bold = true },
		["@operator"] = { link = "Operator" },
		["@type"] = { link = "Type" },
		["@type.builtin"] = { fg = p.cyan_bright, italic = true },
		["@attribute"] = { fg = p.orange },
		["@punctuation.delimiter"] = { fg = p.secondary },
		["@punctuation.bracket"] = { fg = p.secondary },
		["@tag"] = { fg = p.red_bright },
		["@tag.attribute"] = { fg = p.orange },
		["@markup.heading"] = { fg = p.blue_bright, bold = true },
		["@markup.link"] = { fg = p.blue_bright, underline = true },
		["@markup.raw"] = { fg = p.green },
		["@diff.plus"] = { fg = p.green },
		["@diff.minus"] = { fg = p.red_bright },
		["@diff.delta"] = { fg = p.blue_bright },
	}

	for name, spec in pairs(groups) do
		vim.api.nvim_set_hl(0, name, spec)
	end
	refresh_lualine()
end

local function refresh_if_active()
	if not M._syncing and vim.g.colors_name == "apple-system" then
		M.apply()
	end
end

function M.set_background(background, force)
	background = normalize_background(background)
	if not background then
		return false
	end

	local changed = background ~= vim.o.background
	if changed then
		M._syncing = true
		vim.o.background = background
		M._syncing = false
	end
	if changed or force then
		M.apply()
	end
	return changed
end

function M.sync(force)
	return M.set_background(M.detect_background(), force)
end

local function sync_system_background()
	local background = M.detect_background()
	if background ~= vim.o.background then
		M.set_background(background)
	end
end

local function force_sync_system_background()
	M.sync(true)
end

function M.setup()
	if M._timer then
		vim.fn.timer_stop(M._timer)
		M._timer = nil
	end
	M.sync(true)

	vim.api.nvim_create_user_command("AppleThemeRefresh", force_sync_system_background, {
		desc = "Sync the Neovim theme with the system appearance",
		force = true,
	})

	local group = vim.api.nvim_create_augroup("AppleSystemTheme", { clear = true })
	vim.api.nvim_create_autocmd("OptionSet", {
		group = group,
		pattern = "background",
		callback = refresh_if_active,
	})
	vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained", "TermEnter" }, {
		group = group,
		callback = sync_system_background,
	})

	-- Appearance changes do not always generate a focus event on macOS. A small
	-- polling interval keeps an already-open editor in sync without a daemon.
	if vim.fn.has("mac") == 1 and not environment_override() then
		M._timer = vim.fn.timer_start(5000, sync_system_background, { ["repeat"] = 5000 })
		vim.api.nvim_create_autocmd("VimLeavePre", {
			group = group,
			callback = function()
				if M._timer then
					vim.fn.timer_stop(M._timer)
					M._timer = nil
				end
			end,
		})
	end
end

return M
