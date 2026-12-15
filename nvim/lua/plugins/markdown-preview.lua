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
			{ "<leader>mp", "<Plug>(md-render-preview)", desc = "Markdown preview" },
			{ "<leader>mt", "<Plug>(md-render-preview-tab)", desc = "Markdown preview in tab" },
		},
	},
}
