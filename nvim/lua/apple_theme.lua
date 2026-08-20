local M = {}

local palettes = {
	dark = {
		bg = "#161617",
		surface = "#232326",
		elevated = "#2c2c2e",
		text = "#f5f5f7",
		secondary = "#a1a1a6",
		muted = "#636366",
		divider = "#48484a",
		blue = "#0a84ff",
		blue_fill = "#0a84ff",
		on_accent = "#161617",
		blue_soft = "#1d3a5f",
		cyan = "#64d2ff",
		green = "#30d158",
		green_soft = "#183d24",
		yellow = "#ffd60a",
		orange = "#ff9f0a",
		red = "#ff453a",
		red_soft = "#4a2020",
		purple = "#bf5af2",
		selection = "#304d72",
	},
	light = {
		bg = "#f5f5f7",
		surface = "#ffffff",
		elevated = "#e8e8ed",
		text = "#1d1d1f",
		secondary = "#6e6e73",
		muted = "#8e8e93",
		divider = "#d1d1d6",
		blue = "#007aff",
		blue_fill = "#0066d6",
		on_accent = "#ffffff",
		blue_soft = "#dcecff",
		cyan = "#007a8a",
		green = "#248a3d",
		green_soft = "#dff4e4",
		yellow = "#915900",
		orange = "#c93400",
		red = "#d70015",
		red_soft = "#ffe5e5",
		purple = "#8944ab",
		selection = "#b9d9ff",
	},
}

function M.palette()
	return palettes[vim.o.background]
end

function M.lualine_theme()
	local p = M.palette()
	local function mode(accent)
		return {
			a = { fg = accent, bg = p.bg, gui = "bold" },
			b = { fg = p.secondary, bg = p.bg },
			c = { fg = p.text, bg = p.bg },
		}
	end

	return {
		normal = mode(p.blue),
		insert = mode(p.green),
		visual = mode(p.purple),
		replace = mode(p.red),
		command = mode(p.orange),
		terminal = mode(p.cyan),
		inactive = mode(p.muted),
	}
end

function M.apply()
	local p = M.palette()
	vim.cmd("highlight clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end

	vim.g.colors_name = "apple-system"
	local groups = {
		Normal = { fg = p.text, bg = p.bg },
		NormalNC = { fg = p.secondary, bg = p.bg },
		NormalFloat = { fg = p.text, bg = p.surface },
		FloatBorder = { fg = p.divider, bg = p.surface },
		FloatTitle = { fg = p.blue, bg = p.surface, bold = true },
		EndOfBuffer = { fg = p.bg, bg = p.bg },
		CursorLine = { bg = p.surface },
		CursorColumn = { bg = p.surface },
		CursorLineNr = { fg = p.blue, bold = true },
		LineNr = { fg = p.muted },
		SignColumn = { bg = p.bg },
		ColorColumn = { bg = p.surface },
		Visual = { bg = p.selection },
		Search = { fg = p.bg, bg = p.yellow, bold = true },
		IncSearch = { fg = p.bg, bg = p.orange, bold = true },
		CurSearch = { link = "IncSearch" },
		MatchParen = { fg = p.blue, bold = true, underline = true },
		WinSeparator = { fg = p.divider },
		Folded = { fg = p.secondary, bg = p.surface },
		FoldColumn = { fg = p.muted, bg = p.bg },
		NonText = { fg = p.muted },
		Whitespace = { fg = p.divider },
		SpecialKey = { fg = p.muted },
		Pmenu = { fg = p.text, bg = p.surface },
		PmenuSel = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		PmenuSbar = { bg = p.elevated },
		PmenuThumb = { bg = p.muted },
		StatusLine = { fg = p.text, bg = p.bg },
		StatusLineNC = { fg = p.muted, bg = p.bg },
		TabLine = { fg = p.secondary, bg = p.surface },
		TabLineSel = { fg = p.blue, bg = p.bg, bold = true },
		TabLineFill = { bg = p.bg },
		Directory = { fg = p.blue },
		Title = { fg = p.text, bold = true },
		ErrorMsg = { fg = p.red },
		WarningMsg = { fg = p.orange },
		MoreMsg = { fg = p.green },
		Question = { fg = p.blue },

		Comment = { fg = p.secondary, italic = true },
		Constant = { fg = p.orange },
		String = { fg = p.green },
		Character = { fg = p.green },
		Number = { fg = p.orange },
		Boolean = { fg = p.orange, bold = true },
		Identifier = { fg = p.text },
		Function = { fg = p.blue },
		Statement = { fg = p.purple },
		Keyword = { fg = p.purple },
		Operator = { fg = p.secondary },
		PreProc = { fg = p.orange },
		Type = { fg = p.cyan },
		Special = { fg = p.cyan },
		Underlined = { fg = p.blue, underline = true },
		Todo = { fg = p.bg, bg = p.yellow, bold = true },
		["@markup.heading.1.delimiter.vimdoc"] = { fg = p.blue, bold = true, underdouble = true },
		["@markup.heading.2.delimiter.vimdoc"] = { fg = p.blue, bold = true, underline = true },

		DiagnosticError = { fg = p.red },
		DiagnosticWarn = { fg = p.orange },
		DiagnosticInfo = { fg = p.blue },
		DiagnosticHint = { fg = p.cyan },
		DiagnosticUnderlineError = { undercurl = true, sp = p.red },
		DiagnosticUnderlineWarn = { undercurl = true, sp = p.orange },
		DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue },
		DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan },
		LspInlayHint = { fg = p.muted, bg = p.surface, italic = true },

		DiffAdd = { bg = p.green_soft },
		DiffChange = { bg = p.blue_soft },
		DiffDelete = { bg = p.red_soft },
		DiffText = { bg = p.selection, bold = true },
		GitSignsAdd = { fg = p.green },
		GitSignsChange = { fg = p.blue },
		GitSignsDelete = { fg = p.red },

		TelescopeBorder = { fg = p.divider, bg = p.surface },
		TelescopeNormal = { fg = p.text, bg = p.surface },
		TelescopePromptNormal = { fg = p.text, bg = p.surface },
		TelescopePromptBorder = { fg = p.divider, bg = p.surface },
		TelescopeSelection = { bg = p.elevated, bold = true },
		TelescopeMatching = { fg = p.blue, bold = true },
		CmpItemAbbrMatch = { fg = p.blue, bold = true },
		CmpItemAbbrMatchFuzzy = { fg = p.blue, underline = true },
		CmpItemAbbrDeprecated = { fg = p.muted, strikethrough = true },
		NeoTreeDirectoryName = { fg = p.blue },
		NeoTreeDirectoryIcon = { fg = p.blue },
		NeoTreeRootName = { fg = p.blue, bold = true },
		NeoTreeGitAdded = { fg = p.green },
		NeoTreeGitModified = { fg = p.orange },
		NeoTreeGitDeleted = { fg = p.red },
		IblIndent = { fg = p.divider },
		IblScope = { fg = p.muted },
		TroubleNormal = { fg = p.text, bg = p.bg },
		TroubleCount = { fg = p.blue, bold = true },
		WhichKey = { fg = p.blue },
		WhichKeyDesc = { fg = p.text },
		WhichKeyGroup = { fg = p.cyan },
		LazyButtonActive = { fg = p.on_accent, bg = p.blue_fill, bold = true },
		LazyH1 = { fg = p.on_accent, bg = p.blue_fill, bold = true },
	}

	for name, spec in pairs(groups) do
		vim.api.nvim_set_hl(0, name, spec)
	end
end

function M.setup()
	M.apply()
	vim.api.nvim_create_user_command("AppleThemeRefresh", M.apply, {
		desc = "Reapply the Apple system theme after changing background",
		force = true,
	})

	local group = vim.api.nvim_create_augroup("AppleSystemTheme", { clear = true })
	local function refresh()
		vim.schedule(function()
			if vim.g.colors_name == "apple-system" then
				M.apply()
			end
		end)
	end

	vim.api.nvim_create_autocmd("OptionSet", {
		group = group,
		pattern = "background",
		callback = refresh,
	})
	vim.api.nvim_create_autocmd("TermResponse", {
		group = group,
		callback = function(args)
			local sequence = args.data and args.data.sequence or ""
			if sequence:match("^\027%]11;") then
				refresh()
			end
		end,
	})
end

return M
