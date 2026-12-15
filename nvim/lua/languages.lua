-- One registry drives LSP activation, Mason, Treesitter and formatting.
local M = {}
local profile_file = vim.fn.stdpath("config") .. "/language-profile"
local saved = vim.fn.filereadable(profile_file) == 1 and vim.fn.readfile(profile_file)[1] or nil
M.profile = vim.env.NVIM_LANGUAGE_PROFILE or saved or "full"
assert(M.profile == "core" or M.profile == "full", "NVIM_LANGUAGE_PROFILE must be core or full")

M.servers = {
	lua_ls = "lua-language-server",
	pyright = "pyright",
	ruff = "ruff",
	ts_ls = "typescript-language-server",
	eslint = "eslint-lsp",
	html = "html-lsp",
	cssls = "css-lsp",
	tailwindcss = "tailwindcss-language-server",
	vue_ls = "vue-language-server",
	svelte = "svelte-language-server",
	astro = "astro-language-server",
	gopls = "gopls",
	rust_analyzer = "rust-analyzer",
	clangd = "clangd",
	bashls = "bash-language-server",
	jsonls = "json-lsp",
	yamlls = "yaml-language-server",
	taplo = "taplo",
	marksman = "marksman",
	sqlls = "sqlls",
	dockerls = "dockerfile-language-server",
	docker_compose_language_service = "docker-compose-language-service",
	intelephense = "intelephense",
}
if M.profile == "full" then
	M.servers.jdtls = "jdtls"
	M.servers.omnisharp = "omnisharp"
	M.servers.solargraph = "solargraph"
	M.servers.lemminx = "lemminx"
end

M.parsers = {
	"shaderlab",
	"hlsl",
	"glsl",
	"comment",
	"fish",
	"ini",
	"latex",
	"nix",
	"pug",
	"smali",
	"zig",
	"bash",
	"c",
	"cpp",
	"c_sharp",
	"cmake",
	"css",
	"scss",
	"html",
	"javascript",
	"typescript",
	"tsx",
	"vue",
	"svelte",
	"astro",
	"graphql",
	"python",
	"go",
	"gomod",
	"gowork",
	"gosum",
	"rust",
	"java",
	"kotlin",
	"ruby",
	"php",
	"php_only",
	"dart",
	"swift",
	"lua",
	"luadoc",
	"luap",
	"json",
	"json5",
	"yaml",
	"toml",
	"xml",
	"sql",
	"dockerfile",
	"markdown",
	"markdown_inline",
	"regex",
	"make",
	"vim",
	"vimdoc",
	"gitcommit",
	"git_rebase",
	"gitignore",
	"gitattributes",
	"diff",
	"hcl",
	"terraform",
}

M.formatters = {
	lua = { "stylua" },
	luau = { "stylua" },
	python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
	go = { "goimports", "gofmt" },
	rust = { "rustfmt" },
	c = { "clang_format" },
	cpp = { "clang_format" },
	sh = { "shfmt" },
	bash = { "shfmt" },
	toml = { "taplo" },
}
for _, ft in ipairs({
	"javascript",
	"javascriptreact",
	"typescript",
	"typescriptreact",
	"vue",
	"html",
	"css",
	"scss",
	"less",
	"json",
	"jsonc",
	"json5",
	"yaml",
	"yaml.docker-compose",
	"yaml.ghaction",
	"markdown",
	"markdown.mdx",
	"graphql",
}) do
	M.formatters[ft] = { "prettier" }
end
-- Svelte/Astro and Java/C#/PHP/Ruby use their LSP formatting, avoiding missing Prettier plugins.
M.tools = { "cspell", "stylua", "prettier", "shfmt", "shellcheck", "goimports", "clang-format", "actionlint", "ty", "debugpy" }
for _, name in pairs(M.servers) do
	table.insert(M.tools, name)
end
M.tools = vim.fn.uniq(vim.fn.sort(M.tools))
M.treesitter_cli_minimum = { 0, 26, 1 }
M.treesitter_cli_fallback = "0.26.1"
return M
