local label_text = require("dotfiles_settings").t
return {
	{
		"delphinus/md-render.nvim",
		version = "*",
		dependencies = {
			{ "nvim-tree/nvim-web-devicons", version = "*", optional = true },
			{ "delphinus/budoux.lua", version = "*", optional = true },
		},
		ft = { "markdown", "md" },
		keys = {
			{ "<leader>mp", "<Plug>(md-render-preview)", desc = label_text("Markdown preview", "预览 Markdown") },
			{ "<leader>mt", "<Plug>(md-render-preview-tab)", desc = label_text("Markdown preview in tab", "在标签页预览 Markdown") },
		},
	},
}
