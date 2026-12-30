local label_text = require("dotfiles_settings").t
return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		commit = "25a9b06a09ea4e10712bec37e7b7d9f423262b91",
		dependencies = {
			{
				"windwp/nvim-ts-autotag",
				opts = { opts = { enable_close = true, enable_rename = true } },
			},
			{
				"nvim-treesitter/nvim-treesitter-textobjects",
				branch = "main",
				commit = "5c7b0263797dfd1bd6202f2b219f3b53a80b2187",
				config = function()
					require("nvim-treesitter-textobjects").setup({
						select = {
							lookahead = true,
							include_surrounding_whitespace = true,
						},
						move = { set_jumps = true },
					})
					local select = require("nvim-treesitter-textobjects.select").select_textobject
					local move = require("nvim-treesitter-textobjects.move")
					local selections = {
						{ "af", "@function.outer" },
						{ "kf", "@function.inner" },
						{ "ab", "@block.outer" },
						{ "kb", "@block.inner" },
						{ "aa", "@parameter.outer" },
						{ "ka", "@parameter.inner" },
						{ "ac", "@comment.outer" },
					}
					for _, mapping in ipairs(selections) do
						vim.keymap.set({ "x", "o" }, mapping[1], function()
							select(mapping[2], "textobjects")
						end, { desc = label_text("Select ", "选择 ") .. mapping[2] })
					end
					local movements = {
						{ "]a", "goto_next_start", "@parameter.outer" },
						{ "]f", "goto_next_start", "@function.outer" },
						{ "]c", "goto_next_start", "@class.outer" },
						{ "]A", "goto_next_end", "@parameter.outer" },
						{ "]F", "goto_next_end", "@function.outer" },
						{ "]C", "goto_next_end", "@class.outer" },
						{ "[a", "goto_previous_start", "@parameter.outer" },
						{ "[f", "goto_previous_start", "@function.outer" },
						{ "[c", "goto_previous_start", "@class.outer" },
						{ "[A", "goto_previous_end", "@parameter.outer" },
						{ "[F", "goto_previous_end", "@function.outer" },
						{ "[C", "goto_previous_end", "@class.outer" },
					}
					for _, mapping in ipairs(movements) do
						vim.keymap.set({ "n", "x", "o" }, mapping[1], function()
							move[mapping[2]](mapping[3], "textobjects")
						end, { desc = label_text("Move to ", "跳转到 ") .. mapping[3] })
					end
				end,
			},
		},
		lazy = false,
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local function register_shaderlab()
				require("nvim-treesitter.parsers").shaderlab = {
					install_info = {
						url = "https://github.com/msagca/tree-sitter-shaderlab",
						revision = "67e8a4e67b1026889eb41709cea66ec1bcfa6ad5",
						queries = "queries",
					},
				}
			end
			vim.api.nvim_create_autocmd("User", {
				pattern = "TSUpdate",
				group = vim.api.nvim_create_augroup("dotfiles-shaderlab-parser", { clear = true }),
				callback = register_shaderlab,
			})
			register_shaderlab()
			local treesitter = require("nvim-treesitter")
			treesitter.setup({
				install_dir = vim.fn.stdpath("data") .. "/site",
			})
			vim.treesitter.language.register("json", { "jsonc" })
			local tried_python_install = false
			local function install_python()
				if tried_python_install then
					return
				end
				tried_python_install = true
				if #vim.api.nvim_get_runtime_file("parser/python.*", false) > 0 then
					vim.notify(label_text("Python parser could not start. Try :TSUpdate python.", "Python 解析器启动失败，请尝试 :TSUpdate python。"), vim.log.levels.WARN)
					return
				end
				treesitter.install({ "python" }):await(vim.schedule_wrap(function(err, installed)
					if err or not installed then
						vim.notify(
							label_text("Python parser not installed. Check :messages, then run :TSInstall python.", "未安装 Python 解析器。请查看 :messages，再运行 :TSInstall python。"),
							vim.log.levels.WARN
						)
						return
					end
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						if
							vim.api.nvim_buf_is_loaded(buf)
							and vim.bo[buf].filetype == "python"
							and vim.api.nvim_buf_line_count(buf) <= 5000
						then
							pcall(vim.treesitter.start, buf, "python")
						end
					end
				end))
			end
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("dotfiles-treesitter", { clear = true }),
				callback = function(args)
					if vim.api.nvim_buf_line_count(args.buf) > 5000 then
						return
					end
					local filetype = vim.bo[args.buf].filetype
					local lang = vim.treesitter.language.get_lang(filetype)
					if filetype == "python" then
						if not pcall(vim.treesitter.start, args.buf, "python") then
							install_python()
						end
					elseif lang and vim.treesitter.language.add(lang) then
						vim.treesitter.start(args.buf, lang)
						if filetype ~= "yaml" then
							vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
						end
					end
				end,
			})
			vim.keymap.set("n", "<CR>", "v_an", { desc = label_text("Select syntax node", "选择语法节点") })
			vim.keymap.set("x", "<CR>", "an", { desc = label_text("Expand syntax selection", "扩大语法选区") })
			vim.keymap.set("x", "<S-CR>", "in", { desc = label_text("Shrink syntax selection", "缩小语法选区") })
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		event = { "BufReadPost", "BufNewFile" },
		config = true,
	},

	{
		"HiPhish/rainbow-delimiters.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local rainbow = require("rainbow-delimiters")

			vim.g.rainbow_delimiters = {
				query = {
					[""] = "rainbow-delimiters",
					lua = "rainbow-blocks",
					html = "rainbow-tags",
					javascript = "rainbow-delimiters-react",
				},
				strategy = {
					[""] = rainbow.strategy["global"],
					vim = rainbow.strategy["local"],
				},
			}
		end,
	},
}
