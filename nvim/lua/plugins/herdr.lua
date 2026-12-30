local label_text = require("dotfiles_settings").t
return {
	{ "ChmaraX/herdr-nvim", lazy = false, pin = true, opts = {} },
	{
		"lmilojevicc/herdr-splits.nvim",
		lazy = false,
		pin = true,
		cond = function()
			-- The sidebar daemon receives its pane ID after Neovim starts.
			return vim.env.HERDR_ENV == "1"
		end,
		config = function()
			local splits = require("herdr-splits")
			-- Herdr forwards a single chord after consuming the Colemak prefix.
			local nav = {}
			for key, arrow in pairs({ n = "Left", e = "Down", i = "Up", o = "Right" }) do
				local dir = arrow:lower()
				local move = splits["move_cursor_" .. dir]
				local opts = { desc = label_text("Focus split or Herdr pane ", "切换分屏或 Herdr 窗格：") .. require("dotfiles_settings").direction(dir) }
				nav[dir] = "<M-" .. arrow .. ">"
				vim.keymap.set({ "n", "i", "t", "x" }, nav[dir], move, opts)
				vim.keymap.set("n", "<C-w>" .. key, move, opts)
			end
			splits.setup({ nav_keys = nav, at_edge = "stop", nav_at_edge = "stop" })
		end,
	},
}
