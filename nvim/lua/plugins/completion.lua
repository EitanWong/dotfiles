local t = require("dotfiles_settings").t
local ctrl_i_csi_u = "\27[105;5u"

local icons = {
	Keyword = "󰌋",
	Operator = "󰆕",

	Text = "",
	Value = "󰎠",
	Constant = "󰏿",

	Method = "",
	Function = "󰊕",
	Copilot = "",
	Constructor = "",

	Class = "",
	Interface = "",
	Module = "",

	Variable = "",
	Property = "󰜢",
	Field = "󰜢",

	Struct = "󰙅",
	Enum = "",
	EnumMember = "",

	Snippet = "",

	File = "",
	Folder = "",

	Reference = "󰈇",
	Event = "",
	Color = "",
	Unit = "󰑭",
	TypeParameter = "",
}

return {
	{
		"L3MON4D3/LuaSnip",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = function(_, opts)
			require("luasnip").config.setup(opts)
			require("luasnip.loaders.from_vscode").lazy_load()
		end,
		lazy = true,
		opts = {
			history = true,
			delete_check_events = "TextChanged",
		},
	},
	{
		"hrsh7th/nvim-cmp",
		event = { "InsertEnter", "CmdlineEnter" },
		keys = {
			{ "<leader><Tab>", "a<C-Space>", remap = true, desc = t("Show completions", "显示补全") },
		},
		dependencies = {
			{ "hrsh7th/cmp-nvim-lsp", lazy = true },
			{ "zbirenbaum/copilot-cmp", lazy = true, dependencies = { "zbirenbaum/copilot.lua" } },
			{ "hrsh7th/cmp-buffer", lazy = true },
			{ "hrsh7th/cmp-cmdline", lazy = true },
			{ "hrsh7th/cmp-path", lazy = true },
			{ "hrsh7th/cmp-nvim-lsp-signature-help", lazy = true },

			-- For luasnip users
			{ "saadparwaiz1/cmp_luasnip", lazy = true },
		},
		config = function()
			local cmp = require("cmp")
			require("copilot_cmp").setup()
			local function step(direction)
				return cmp.mapping(function(fallback)
					if not cmp.visible() then return fallback() end
					direction({ behavior = cmp.SelectBehavior.Select })
				end, { "i", "c" })
			end
			cmp.setup({
				preselect = cmp.PreselectMode.None,
				performance = { debounce = 45, max_view_entries = 40 },
				experimental = { ghost_text = { hl_group = "CmpGhostText" } },
				mapping = {
					["<C-Space>"] = cmp.mapping.complete(),
					[ctrl_i_csi_u] = step(cmp.select_prev_item),
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
							return
						end
						local snippets = require("luasnip")
						if snippets.expand_or_locally_jumpable() then
							snippets.expand_or_jump()
						else
							fallback()
						end
					end, { "i", "s" }),
					["<S-Tab>"] = cmp.mapping(function(fallback)
						local snippets = require("luasnip")
						if cmp.visible() then
							cmp.select_prev_item()
						elseif snippets.jumpable(-1) then
							snippets.jump(-1)
						else
							fallback()
						end
					end, { "i", "s" }),
					["<C-u>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
					["<C-e>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
					["<M-i>"] = step(cmp.select_prev_item),
					["<M-e>"] = step(cmp.select_next_item),
					["<Up>"] = step(cmp.select_prev_item),
					["<Down>"] = step(cmp.select_next_item),
					["<M-u>"] = cmp.mapping.scroll_docs(-4),
					["<M-d>"] = cmp.mapping.scroll_docs(4),
					["<CR>"] = cmp.mapping.confirm({ select = false }),
					["<S-CR>"] = cmp.mapping.confirm({ select = true, behavior = cmp.ConfirmBehavior.Replace }),
				},
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},
				completion = {
					completeopt = "menu,menuone,noinsert,noselect",
				},
				window = {
					completion = cmp.config.window.bordered({
						winhighlight = "Normal:Pmenu,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
						max_height = 10,
						scrolloff = 2,
					}),
					documentation = cmp.config.window.bordered(),
				},
				sources = {
					{ name = "copilot", priority = 1100, group_index = 1 },
					{ name = "nvim_lsp", priority = 1000 },
					{ name = "nvim_lsp_signature_help", priority = 900 },
					{ name = "path" },
					{ name = "buffer", keyword_length = 3 },
					{ name = "luasnip" },
				},
				formatting = {
					fields = { "kind", "abbr", "menu" },
					format = function(entry, item)
						item.menu = ({
							copilot = "✦ Copilot",
							nvim_lsp = "LSP",
							nvim_lsp_signature_help = "Signature",
							luasnip = "Snippet",
							path = "Path",
							buffer = "Buffer",
						})[entry.source.name]
						if vim.bo.filetype == "python" and entry.source.name == "nvim_lsp" then
							local edit = (entry.completion_item.additionalTextEdits or {})[1]
							local mod = edit and edit.newText:match("from%s+([%w_.]+)")
							item.menu = mod and ("↳ " .. vim.fn.strcharpart(mod, 0, 28)) or (edit and "Auto import" or "Pyright")
						end
						item.kind = icons[item.kind] or item.kind

						local truncated = vim.fn.strcharpart(item.abbr, 0, 30)
						if truncated ~= item.abbr then
							item.abbr = truncated .. "…"
						end

						return item
					end,
				},
			})
			cmp.setup.filetype("python", {
				sources = cmp.config.sources({
					{ name = "copilot", priority = 1100, group_index = 1 },
					{ name = "nvim_lsp_signature_help", priority = 1100 },
					{
						name = "nvim_lsp",
						priority = 1000,
						keyword_length = 1,
					},
					{ name = "luasnip" },
					{ name = "path" },
				}, {
					{ name = "buffer", keyword_length = 3 },
				}),
			})

			local mapping = {
				[ctrl_i_csi_u] = step(cmp.select_prev_item),
				["<C-e>"] = step(cmp.select_next_item),
				["<M-i>"] = step(cmp.select_prev_item),
				["<M-e>"] = step(cmp.select_next_item),
				["<Up>"] = step(cmp.select_prev_item),
				["<Down>"] = step(cmp.select_next_item),
				["<Tab>"] = cmp.mapping(function()
					if cmp.visible() then
						cmp.select_next_item()
					else
						cmp.complete()
					end
				end, { "c" }),
				["<S-Tab>"] = cmp.mapping(function()
					if cmp.visible() then
						cmp.select_prev_item()
					else
						cmp.complete()
					end
				end, { "c" }),
			}

			-- Use buffer source for `/` and `?`
			cmp.setup.cmdline({ "/", "?" }, {
				mapping = mapping,
				completion = {
					completeopt = "menu,menuone,noselect",
				},
				sources = {
					{ name = "buffer", keyword_length = 2 },
				},
			})

			-- Use cmdline & path source for ':'
			cmp.setup.cmdline(":", {
				mapping = mapping,
				completion = {
					completeopt = "menu,menuone,noselect",
				},
				sources = cmp.config.sources({
					{ name = "path", keyword_length = 2 },
				}, {
					{ name = "cmdline", keyword_length = 2 },
				}),
			})
		end,
	},

	{
		"kylechui/nvim-surround",
		event = { "BufReadPost", "BufNewFile" },
		config = true,
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {
			disable_filetype = { "TelescopePrompt", "vim" },
			check_ts = true,
			enable_check_bracket_line = true,
			fast_wrap = {
				chars = { "{", "(", "[", "<", '"', "'", "`" },
			},
		},
		-- TODO: remove this block when https://github.com/windwp/nvim-autopairs/pull/363 is merged
		config = function(_, opts)
			local autopairs = require("nvim-autopairs")
			local Rule = require("nvim-autopairs.rule")
			local cond = require("nvim-autopairs.conds")
			autopairs.setup(opts)
			require("cmp").event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
			autopairs.add_rules({
				Rule("<", ">"):with_pair(cond.before_regex("%a+")):with_move(function(o)
					return o.char == ">"
				end),
			})
		end,
		-- END TODO
	},
	{
		"nvim-mini/mini.comment",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"JoosepAlviste/nvim-ts-context-commentstring",
		},
		keys = {
			{ "<leader>c", nil, mode = { "n", "o", "x" } },
		},
		opts = {
			options = {
				ignore_blank_line = true,
			},
			mappings = {
				comment = "<leader>c",
				comment_line = "<leader>c",
				comment_visual = "<leader>c",
				textobject = "<leader>c",
			},
			hooks = {
				pre = function()
					require("ts_context_commentstring.internal").update_commentstring({})
				end,
			},
		},
	},

	{
		"mg979/vim-visual-multi",
		keys = {
			{ "<C-k>", nil, mode = { "n", "v" } },
			{ "<C-m>", nil, mode = { "n", "v" } },
			{ "<leader>V", nil, desc = t("Select all matches", "选中所有匹配项") },
			{
				"<leader>C",
				[[:VMSearch ^\s*\zs#.*$<CR>]],
				mode = "x",
				desc = t("Select existing # comments", "选中已有的 # 注释"),
			},
		},
		init = function()
			vim.g.VM_default_mappings = 0
			vim.g.VM_maps = {
				-- Select
				["Find Under"] = "<C-k>",
				["Find Subword Under"] = "<C-k>",
				["Add Cursor Down"] = "<C-m>",
				["Select All"] = "<leader>V",
				["Goto Next"] = "-",
				["Goto Prev"] = "=",
				["Skip Region"] = "q",
				["Remove Region"] = "Q",

				-- Insert mode
				["i"] = "k",
				["I"] = "<C-n>",
				["o"] = "m",
				["O"] = "M",

				-- Undo and Redo
				["Undo"] = "l",
				["Redo"] = "L",

				-- Keymap conflict
				["Find Next"] = "",
				["Find Prev"] = "",

				-- Fix the issue where the first item is skipped when pressing `<C-k>`
				-- https://github.com/mg979/vim-visual-multi/issues/243#issuecomment-1965536044
				["I BS"] = "",
			}
			vim.g.VM_custom_motions = {
				["i"] = "k",
				["e"] = "j",
				["n"] = "h",
				["N"] = "0",
				["o"] = "l",
				["O"] = "$",
				["j"] = "e",
			}
		end,
	},

	-- Switch between single-line and multiline forms of code
	{
		"Wansmer/treesj",
		keys = {
			{ "<leader>j", ":TSJSplit<CR>", silent = true, desc = t("Split code structure", "拆分代码结构") },
			{ "<leader>J", ":TSJJoin<CR>", silent = true, desc = t("Join code structure", "合并代码结构") },
		},
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			use_default_keymaps = false,
			max_join_length = 999,
		},
	},

	-- Incremental LSP renaming based on Neovim's command-preview feature
	{
		"smjonas/inc-rename.nvim",
		keys = {
			{
				"<leader>r",
				function()
					if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/rename" }) == 0 then
						vim.schedule(function()
							vim.notify(t("No language server supports rename here. Run :LspInfo to check.", "当前文件没有支持重命名的语言服务器。请用 :LspInfo 检查。"), vim.log.levels.INFO)
						end)
						return ""
					end
					return ":IncRename " .. vim.fn.expand("<cword>")
				end,
				silent = true,
				expr = true,
					desc = t("Rename symbol with preview", "预览并重命名符号"),
			},
		},
		opts = {
			preview_empty_name = true,
		},
	},

	-- Sorting plugin that supports line-wise and delimiter sorting
	{
		"sQVe/sort.nvim",
		keys = {
			{ "go", ":Sort<CR>", mode = "n", silent = true },
			{ "go", "<Esc>:Sort<CR>", mode = "v", silent = true },
		},
	},

	-- Generate sharable file permalinks (with line ranges) for git host websites
	{
		"ruifm/gitlinker.nvim",
		keys = {
			{
				"<leader>p",
				':lua require"gitlinker".get_buf_range_url("n", {action_callback = require"gitlinker.actions".copy_to_clipboard})<CR>',
				mode = "n",
				silent = true,
			},
			{
				"<leader>p",
				':lua require"gitlinker".get_buf_range_url("v", {action_callback = require"gitlinker.actions".copy_to_clipboard})<CR>',
				mode = "v",
				silent = true,
			},
		},
		config = function()
			require("gitlinker").setup({
				mappings = nil,
			})
		end,
	},
}
