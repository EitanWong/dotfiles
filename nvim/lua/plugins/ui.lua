local t = require("dotfiles_settings").t
local ctrl_i_csi_u = "\27[105;5u"

return {
	-- Status
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		opts = {
			options = {
				-- Re-evaluate the palette whenever `background` changes.
				theme = "auto",
				component_separators = "·",
				section_separators = { left = "", right = "" },
				globalstatus = true,
			},
			sections = {
				lualine_a = { { "mode", separator = { left = "" }, right_padding = 1 } },
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { { "filename", path = 1, symbols = { modified = "●", readonly = "RO" } } },
				lualine_x = {
					{ function() return t("Space · Keys", "Space · 操作") end,
					  cond = function() return vim.o.columns >= 88 and vim.fn.mode() == "n" end },
					{ function()
						local py = require("python_env").resolve()
						return vim.fn.fnamemodify(py, ":~")
					end, cond = function() return vim.bo.filetype == "python" and vim.o.columns > 115 end },
					"filetype",
				},
				lualine_y = { "progress" },
				lualine_z = {
					{
						function()
							local loc = require("lualine.components.location")()
							local sel = require("lualine.components.selectioncount")()
							if sel ~= "" then
								loc = loc .. " (" .. sel .. " sel)"
							end
							return loc
						end,
						separator = { right = "" },
						left_padding = 2,
					},
				},
			},
			extensions = { "neo-tree" },
		},
	},

	-- Command line, messages, and input prompts
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			{ "MunifTanjim/nui.nvim", lazy = true },
			{ "rcarriga/nvim-notify", lazy = true, opts = { background_colour = "#000000" } },
		},
		opts = {
			lsp = {
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
					["cmp.entry.get_documentation"] = true,
				},
			},
			presets = {
				bottom_search = true,
				command_palette = true,
				long_message_to_split = true,
				inc_rename = true,
				lsp_doc_border = true,
			},
			views = { mini = { win_options = { winblend = 0 } } },
		},
	},

	-- Intuitive confirm/close keys for vim.ui.input and vim.ui.select
	{
		"stevearc/dressing.nvim",
		lazy = true,
		init = function()
			vim.ui.select = function(...)
				require("lazy").load({ plugins = { "dressing.nvim" } })
				return vim.ui.select(...)
			end
			vim.ui.input = function(...)
				require("lazy").load({ plugins = { "dressing.nvim" } })
				return vim.ui.input(...)
			end
		end,
		opts = {
			input = {
				start_mode = "insert",
				win_options = { winblend = 0 },
				mappings = {
					n = { ["<Esc>"] = "Close", ["<CR>"] = "Confirm" },
					i = {
						["<CR>"] = "Confirm", -- Accept / execute
						["<Esc>"] = "Close", -- Cancel / close
						["<C-p>"] = "HistoryPrev", -- Familiar previous-history key
						["<C-n>"] = "HistoryNext", -- Familiar next-history key
						["<C-u>"] = "HistoryPrev", -- Keep existing compatibility keys
						["<C-e>"] = "HistoryNext",
					},
				},
			},
			select = { backend = "telescope" },
		},
	},

	-- Fuzz finder
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			{ "nvim-lua/plenary.nvim", lazy = true },
		},
		keys = function()
			local extr_args = {
				"--hidden", -- Search hidden files that are prefixed with `.`
				"--no-ignore", -- Don’t respect .gitignore
				"-g",
				"!.git/",
				"-g",
				"!node_modules/",
				"-g",
				"!.idea/",
				"-g",
				"!pnpm-lock.yaml",
				"-g",
				"!package-lock.json",
				"-g",
				"!go.sum",
				"-g",
				"!lazy-lock.json",
				"-g",
				"!.zsh_history",
			}

			return {
				{ "<leader><leader>", function() require("telescope.builtin").find_files() end, desc = t("Find files", "查找文件") },
				{ ",a", function() require("telescope.builtin").buffers() end, desc = t("Find open buffers", "查找已打开的文件") },
				{ "<leader>;", function() require("telescope.builtin").command_history() end, desc = t("Command history", "命令历史") },

				-- Search
				{ "<leader>e", function() require("telescope.builtin").find_files() end, desc = t("Find files", "查找文件") },
				{
					"<leader>E",
					function()
						require("telescope.builtin").find_files {
							find_command = { "rg", "--color=never", "--smart-case", "--files", unpack(extr_args) },
						}
					end,
				},
				{ "<leader>/", function() require("telescope.builtin").live_grep() end, desc = t("Search project", "搜索项目") },
				{ "<leader>F", function() require("telescope.builtin").live_grep { additional_args = extr_args } end },

				-- LSP
				{
					"<leader>l",
					function() require("telescope.builtin").lsp_references { initial_mode = "normal", reuse_win = true } end,
					desc = t("Find symbol references", "查找符号引用"),
				},
				{
					"<leader>b",
					function() require("telescope.builtin").lsp_definitions { initial_mode = "normal", reuse_win = true } end,
					desc = t("Find symbol definitions", "跳到符号定义"),
				},
				{
					"<leader>m",
					function() require("telescope.builtin").lsp_type_definitions { initial_mode = "normal", reuse_win = true } end,
					desc = t("Find type definitions", "查找类型定义"),
				},
				{
					"<leader>I",
					function() require("telescope.builtin").lsp_implementations { initial_mode = "normal", reuse_win = true } end,
					desc = t("Find implementations", "查找实现"),
				},
				{ "<leader>u", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, desc = t("Search workspace symbols", "搜索工作区符号") },
			}
		end,
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")
			local trouble = require("trouble.sources.telescope")

			telescope.setup {
				defaults = {
					scroll_strategy = "limit",
					sorting_strategy = "ascending",
					layout_config = { horizontal = { prompt_position = "top", preview_width = 0.52 }, width = 0.90, height = 0.82 },
					prompt_prefix = " ",
					selection_caret = " ",
					multi_icon = " ",
					mappings = {
						-- https://github.com/nvim-telescope/telescope.nvim/blob/master/lua/telescope/mappings.lua#L133
						i = {
							["<C-n>"] = false, -- disable default keybinding

							-- Colemak insert mode (Telescope)
							["<C-u>"] = actions.cycle_history_prev,
							["<C-e>"] = actions.move_selection_next,
							["<C-p>"] = actions.move_selection_previous,
							["<M-i>"] = actions.move_selection_previous,
							["<M-e>"] = actions.move_selection_next,
							["<Up>"] = actions.move_selection_previous,
							[ctrl_i_csi_u] = actions.move_selection_previous,
							["<Down>"] = actions.move_selection_next,
							["<M-n>"] = { "<Left>", type = "command" },
							["<M-o>"] = { "<Right>", type = "command" },
							["<M-u>"] = actions.preview_scrolling_up,
							["<M-d>"] = actions.preview_scrolling_down,
							["<C-h>"] = actions.select_horizontal,
							["<C-t>"] = actions.select_tab,
							["<C-q>"] = trouble.open,
						},
						n = {
							["k"] = function() vim.cmd.startinsert() end,
							["<S-Tab>"] = false, -- disable default keybinding

							["<Tab>"] = actions.toggle_selection,
							["<BS>"] = actions.delete_buffer,
							-- Colemak normal mode (Telescope)
							["i"] = actions.move_selection_previous,
							["e"] = actions.move_selection_next,
							["I"] = function(prompt_bufnr) require("telescope.actions.set").shift_selection(prompt_bufnr, -5) end,
							["E"] = function(prompt_bufnr) require("telescope.actions.set").shift_selection(prompt_bufnr, 5) end,
							["<C-u>"] = actions.cycle_history_prev,
							["<C-e>"] = actions.move_selection_next,
							["<C-p>"] = actions.move_selection_previous,
							["<M-i>"] = actions.move_selection_previous,
							["<M-e>"] = actions.move_selection_next,
							["<Up>"] = actions.move_selection_previous,
							[ctrl_i_csi_u] = actions.move_selection_previous,
							["<Down>"] = actions.move_selection_next,
							["i"] = actions.move_selection_previous,
							["e"] = actions.move_selection_next,
							["<M-n>"] = { "<Left>", type = "command" },
							["<M-o>"] = { "<Right>", type = "command" },
							["<M-u>"] = actions.preview_scrolling_up,
							["<M-d>"] = actions.preview_scrolling_down,
							["n"] = { "h", type = "command" },
							["o"] = { "l", type = "command" },
							["s"] = actions.select_vertical,
							["h"] = actions.select_horizontal,
							["t"] = actions.select_tab,
							["<C-q>"] = trouble.open,
						},
					},
				},
				pickers = {
					find_files = { previewer = false },
					live_grep = { theme = "ivy" },

					lsp_references = { theme = "ivy" },
					lsp_definitions = { theme = "ivy" },
					lsp_type_definitions = { theme = "ivy" },
					lsp_implementations = { theme = "ivy" },
					lsp_dynamic_workspace_symbols = { theme = "ivy" },
				},
			}

		end,
	},
	-- Manage LSP servers
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		opts = {
			pip = {
				upgrade_pip = true,
			},
			ui = {
				keymaps = {
					-- https://github.com/mason-org/mason.nvim/blob/main/lua/mason/settings.lua#L87
					toggle_package_expand = "<CR>",
					install_package = "k",
					update_all_packages = "K",
					uninstall_package = "x",
					cancel_installation = "<C-c>",
					apply_language_filter = "<C-f>",
					update_package = "<Nop>",
					check_package_version = "<Nop>",
					check_outdated_packages = "<Nop>",
				},
			},
		},
	},

	-- Find and replace
	{
		"MagicDuck/grug-far.nvim",
		config = true,
	},

	-- A pretty list to show diagnostics, references, and quickfix results
	{
		"folke/trouble.nvim",
		dependencies = {
			{ "nvim-tree/nvim-web-devicons", lazy = true },
		},
		cmd = { "Trouble" },
		keys = {
			{ ",e", ":Trouble diagnostics toggle<CR>", silent = true },
			{ ",E", ":Trouble diagnostics toggle filter.buf=0<CR>", silent = true },
			{ ",q", ":Trouble qflist toggle<CR>", silent = true },
			{
				"[q",
				function()
					if require("trouble").is_open() then
						require("trouble").previous { skip_groups = true, jump = true }
					else
						vim.cmd.cprev()
					end
				end,
			},
			{
				"]q",
				function()
					if require("trouble").is_open() then
						require("trouble").next { skip_groups = true, jump = true }
					else
						vim.cmd.cnext()
					end
				end,
			},
		},
		opts = {
			keys = {
				i = "prev",
				e = "next",
				["<Up>"] = "prev",
				[ctrl_i_csi_u] = "prev",
				["<C-e>"] = "next",
				["<Down>"] = "next",

				["<Tab>"] = "jump",
				["<CR>"] = "jump_close",

				s = "jump_split",
				S = "jump_vsplit",

				za = "fold_toggle",
				zr = "fold_open",
				zc = "fold_close",
			},
		},
	},

	-- Git integration for buffers
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local opts = { buffer = bufnr }
				vim.keymap.set({ "n", "v" }, "<leader>gs", gs.stage_hunk, opts)
				vim.keymap.set("n", "<leader>gS", gs.stage_buffer, opts)
				vim.keymap.set("n", "<leader>gl", gs.undo_stage_hunk, opts)

				vim.keymap.set({ "n", "v" }, "<leader>gr", gs.reset_hunk, opts)
				vim.keymap.set("n", "<leader>gR", gs.reset_buffer, opts)

				vim.keymap.set("n", "<leader>gp", gs.preview_hunk, opts)
				vim.keymap.set("n", "<leader>gb", function() gs.blame_line { full = true } end, opts)

				vim.keymap.set("n", "<leader>gd", gs.diffthis, opts)
				vim.keymap.set("n", "<leader>gD", function() gs.diffthis("~") end, opts)

				opts = { expr = true, buffer = bufnr }
				vim.keymap.set("n", "[[", function()
					if vim.wo.diff then
						return "[["
					end
					vim.schedule(function() gs.prev_hunk() end)
					return "<Ignore>"
				end, opts)

				vim.keymap.set("n", "]]", function()
					if vim.wo.diff then
						return "]]"
					end
					vim.schedule(function() gs.next_hunk() end)
					return "<Ignore>"
				end, opts)
			end,
		},
	},

	-- Highlighting other uses of the word under the cursor
	{
		"RRethy/vim-illuminate",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "neovim/nvim-lspconfig" },
		keys = { "_", "+" },
		opts = {
			providers = { "lsp", "treesitter", "regex" },
			delay = 200,
			filetypes_denylist = {
				"TelescopePrompt",
				"Trouble",
				"neo-tree",
				"neo-tree-popup",
				"DressingInput",
				"spectre_panel",
				"Outline",
				"checkhealth",
			},
			min_count_to_highlight = 2,
		},
		config = function(_, opts)
			local illuminate = require("illuminate")
			illuminate.configure(opts)

			local function map(buffer)
				vim.keymap.set("n", "_", function() illuminate.goto_next_reference(false) end, { buffer = buffer })
				vim.keymap.set("n", "+", function() illuminate.goto_prev_reference(false) end, { buffer = buffer })
			end

			map(nil)
			vim.api.nvim_create_autocmd("FileType", {
				callback = function() map(vim.api.nvim_get_current_buf()) end,
			})
		end,
	},

	-- Neovim plugin for Yazi
	{
		"mikavilpas/yazi.nvim",
		keys = {
			{ "<leader>y", ":Yazi<cr>", silent = true },
		},
		opts = {
			keymaps = {
				show_help = "~",
			},
		},
	},
}
