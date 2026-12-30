local t = require("dotfiles_settings").t

local languages = require("languages")
local python = require("python_env")

local function configure_servers()
	local capabilities = require("cmp_nvim_lsp").default_capabilities()
	vim.lsp.config("*", { capabilities = capabilities })
	vim.lsp.config("lua_ls", {
		settings = {
			Lua = {
				diagnostics = { globals = { "vim" } },
				workspace = { checkThirdParty = false },
				runtime = { version = "LuaJIT" },
				telemetry = { enable = false },
				hint = { enable = true },
				format = { enable = false },
			},
		},
	})
	vim.lsp.config("pyright", {
		root_markers = python.root_markers,
		before_init = function(_, config)
			local settings = config.settings.python
			if settings.pythonPath then
				return
			end
			settings.pythonPath = python.interpreter(python.project_venv(config.root_dir))
				or python.interpreter(vim.env.VIRTUAL_ENV)
		end,
		settings = {
			pyright = { disableOrganizeImports = true }, -- Ruff owns import sorting.
			python = {
				analysis = {
					typeCheckingMode = "basic",
					autoImportCompletions = true,
					diagnosticMode = "openFilesOnly",
					useLibraryCodeForTypes = true,
				},
			},
		},
	})
	vim.lsp.config("ruff", {
		on_attach = function(client)
			client.server_capabilities.hoverProvider = false
		end,
	})
	vim.lsp.config("gopls", {
		settings = {
			gopls = {
				gofumpt = true,
				staticcheck = true,
				analyses = { unusedparams = true },
				hints = { parameterNames = true, rangeVariableTypes = true, compositeLiteralTypes = true },
			},
		},
	})
	vim.lsp.config("rust_analyzer", {
		settings = {
			["rust-analyzer"] = {
				cargo = { allFeatures = true },
				check = { command = "clippy" },
				procMacro = { enable = true },
			},
		},
	})
	vim.lsp.config("clangd", {
		cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--completion-style=detailed",
			"--header-insertion=never",
		},
	})
	-- Vue 3's hybrid server delegates TS expressions to ts_ls and its upstream Vue plugin.
	local vue_path = vim.fn.stdpath("data") .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
	vim.lsp.config("ts_ls", {
		filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
		init_options = {
			plugins = {
				{ name = "@vue/typescript-plugin", location = vue_path, languages = { "vue" } },
			},
		},
		settings = {
			typescript = {
				inlayHints = {
					includeInlayParameterNameHints = "literals",
					includeInlayFunctionLikeReturnTypeHints = true,
				},
			},
			javascript = { inlayHints = { includeInlayParameterNameHints = "literals" } },
		},
	})
	vim.lsp.config("jsonls", {
		settings = {
			json = {
				schemas = require("schemastore").json.schemas(),
				validate = { enable = true },
			},
		},
	})
	vim.lsp.config("yamlls", {
		settings = {
			yaml = {
				schemaStore = { enable = false, url = "" },
				schemas = require("schemastore").yaml.schemas(),
				validate = true,
				customTags = { "!reference sequence" },
			},
		},
	})
	if languages.servers.jdtls then
		vim.lsp.config("jdtls", {
			-- Distinct projects can have identical folder names; keep their indexes separate.
			cmd = function(dispatchers, config)
				local root = config.root_dir or vim.fn.getcwd()
				local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.sha256(root):sub(1, 16)
				return vim.lsp.rpc.start({ "jdtls", "-data", workspace }, dispatchers, { cwd = root })
			end,
			settings = { java = { configuration = { updateBuildConfiguration = "interactive" } } },
		})
		vim.lsp.config("omnisharp", {
			cmd_env = { DOTNET_ROLL_FORWARD = "LatestMajor" },
			settings = {
				FormattingOptions = { EnableEditorConfigSupport = true },
				RoslynExtensionsOptions = { EnableAnalyzersSupport = true, EnableImportCompletion = true },
			},
		})
	end
	for name in pairs(languages.servers) do
		vim.lsp.enable(name)
	end
	if vim.fn.executable("nil") == 1 then
		vim.lsp.config("nil_ls", { settings = { ["nil"] = { formatting = { command = { "nixpkgs-fmt" } } } } })
		vim.lsp.enable("nil_ls")
	end
	-- SDK-provided servers are enabled when their toolchains are already available.
	if vim.fn.executable("dart") == 1 then
		vim.lsp.enable("dartls")
	end
	if vim.fn.executable("sourcekit-lsp") == 1 then
		vim.lsp.enable("sourcekit")
	end
end

local function attach(event)
	local client = vim.lsp.get_client_by_id(event.data.client_id)
	if not client then
		return
	end
	local function map(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
	end
	map("n", "K", vim.lsp.buf.hover, t("Symbol documentation", "符号文档"))
	map({ "n", "i" }, "<C-s>", vim.lsp.buf.signature_help, t("Function parameters", "函数参数"))
	map("n", "<leader>k", vim.lsp.buf.signature_help, t("Function parameters", "函数参数"))
	map({ "n", "x" }, "<leader>a", vim.lsp.buf.code_action, t("Code action / quick fix", "代码操作与快速修复"))
	map({ "n", "x" }, "<C-CR>", vim.lsp.buf.code_action, t("Code action / quick fix", "代码操作与快速修复"))
	map("n", "gd", vim.lsp.buf.definition, t("Go to definition", "跳到定义"))
	map("n", "gD", vim.lsp.buf.declaration, t("Go to declaration", "跳到声明"))
	map("n", "grr", vim.lsp.buf.references, t("References", "查找引用"))
	map("n", "gri", vim.lsp.buf.implementation, t("Implementations", "查找实现"))
	map("n", "gy", vim.lsp.buf.type_definition, t("Type definition", "类型定义"))
	map("n", "<leader>d", vim.diagnostic.open_float, t("Line diagnostics", "当前行诊断"))
	map("n", "[d", function()
		vim.diagnostic.jump({ count = -1, float = true })
	end, t("Previous diagnostic", "上一条诊断"))
	map("n", "]d", function()
		vim.diagnostic.jump({ count = 1, float = true })
	end, t("Next diagnostic", "下一条诊断"))
	map("n", "[e", function()
		vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR, float = true })
	end, t("Previous error", "上一个错误"))
	map("n", "]e", function()
		vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, float = true })
	end, t("Next error", "下一个错误"))
	if client:supports_method("textDocument/inlayHint") then
		vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
		map("n", "<leader>th", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
		end, t("Toggle type / parameter hints", "切换类型及参数提示"))
	end
	-- vim-illuminate owns reference highlighting and its existing navigation keys.
end

local function format_buffer()
	require("conform").format({ async = true, lsp_format = "fallback" })
end

return {
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		dependencies = {
			"mason-org/mason.nvim",
			"hrsh7th/cmp-nvim-lsp",
			"b0o/SchemaStore.nvim",
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim",
				opts = {
					ensure_installed = languages.tools,
					run_on_start = vim.env.NVIM_SKIP_TOOL_INSTALL ~= "1",
					start_delay = 3000,
					debounce_hours = 24,
					auto_update = false,
				},
			},
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("DotfilesLspAttach", { clear = true }),
				callback = attach,
			})
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("DotfilesPythonActions", { clear = true }),
				pattern = "python",
				callback = function(event)
					vim.keymap.set("n", "<leader>tR", function()
						vim.b.disable_python_fix = not vim.b.disable_python_fix
						vim.notify(t("Ruff fixes: ", "Ruff 修复：") .. (vim.b.disable_python_fix and t("off", "关闭") or t("on", "开启")))
					end, { buffer = event.buf, desc = t("Toggle Ruff fixes for file", "切换当前文件的 Ruff 修复") })
					vim.keymap.set("n", "<leader>i", function()
						require("python_import").add()
					end, { buffer = event.buf, desc = t("Add missing import for name under cursor", "添加光标下符号缺失的导入") })
					vim.keymap.set("n", "<leader>o", function()
						vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" } }, apply = true })
					end, { buffer = event.buf, desc = t("Organize imports", "整理导入") })
				end,
			})
			configure_servers()
		end,
	},
	{
		"stevearc/conform.nvim",
		cmd = { "ConformInfo" },
		event = "BufWritePre",
		keys = {
			{
				"<leader>f",
				format_buffer,
				mode = { "n", "x" },
				desc = t("Format buffer / selection", "格式化文件或选区"),
			},
			{
				"<leader>tf",
				function()
					vim.g.disable_autoformat = not vim.g.disable_autoformat
					vim.notify(t("Format on save: ", "保存时格式化：") .. (vim.g.disable_autoformat and t("off", "关闭") or t("on", "开启")))
				end,
				desc = t("Toggle format on save", "切换保存时格式化"),
			},
		},
		opts = {
			formatters_by_ft = languages.formatters,
			formatters = {
				ruff_fix = { append_args = { "--no-unsafe-fixes" }, condition = function(_, ctx)
					return not vim.b[ctx.buf].disable_python_fix
				end },
			},
			format_on_save = function(bufnr)
				if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat or vim.bo[bufnr].buftype ~= "" then
					return
				end
				return { timeout_ms = 1500, lsp_format = "fallback" }
			end,
			notify_on_error = true,
		},
	},
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = { ["yaml.ghaction"] = { "actionlint" }, sh = { "shellcheck" } }
			vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("DotfilesLint", { clear = true }),
				callback = function()
					local names = lint.linters_by_ft[vim.bo.filetype] or {}
					for _, name in ipairs(names) do
						if vim.fn.executable(name) == 1 then
							lint.try_lint(name)
						end
					end
				end,
			})
		end,
	},
	-- Preserve spelling suggestions and Git code actions.
	{
		"nvimtools/none-ls.nvim",
		dependencies = {
			{ "nvim-lua/plenary.nvim", lazy = true },
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim",
				opts = { ensure_installed = languages.tools, run_on_start = vim.env.NVIM_SKIP_TOOL_INSTALL ~= "1" },
			},
			{ "davidmh/cspell.nvim", lazy = true },
		},
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local nls = require("null-ls")
			local sources = {
				nls.builtins.code_actions.gitrebase,
				nls.builtins.code_actions.gitsigns,
			}

			if vim.fn.executable("cspell") == 1 then
				local cspell = require("cspell")
				table.insert(
					sources,
					cspell.diagnostics.with({
						diagnostics_postprocess = function(diagnostic)
							diagnostic.severity = vim.diagnostic.severity.HINT
						end,
					})
				)
				table.insert(sources, cspell.code_actions)
			end

			nls.setup({
				sources = sources,
			})
		end,
	},
}
