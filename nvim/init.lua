require("core")
require("keymap")
require("list_navigation").setup()

if vim.g.vscode then
	-- Reduce command-line/status noise when Neovim is embedded in VS Code.
	-- This prevents normal actions like `y` from surfacing messages such as
	-- "4 lines yanked" in the bottom Output/Panel area.
	vim.opt.showmode = false
	vim.opt.showcmd = false
	vim.opt.ruler = false
	vim.opt.cmdheight = 0
	vim.opt.report = 9999
	vim.opt.shortmess:append("c")
	vim.opt.shortmess:append("I")
	vim.opt.shortmess:append("W")
	vim.opt.shortmess:append("F")

	require("vscode_nvim")
	require("editconfig")
	return
end

if vim.fn.has("mac") == 1 then
	-- Finder-launched terminals and editors may not inherit a login shell's PATH.
	local path = vim.split(vim.env.PATH or "", ":", { plain = true, trimempty = true })
	local arm = vim.uv.os_uname().machine == "arm64"
	for _, dir in ipairs(arm and { "/opt/homebrew/bin", "/usr/local/bin" } or { "/usr/local/bin", "/opt/homebrew/bin" }) do
		if vim.fn.isdirectory(dir) == 1 and not vim.list_contains(path, dir) then
			table.insert(path, dir)
		end
	end
	vim.env.PATH = table.concat(path, ":")
end

local settings = require("dotfiles_settings")
settings.setup()
vim.api.nvim_create_user_command("DotfilesSettings", settings.open, { desc = settings.t("Neovim settings", "Neovim 设置") })
vim.keymap.set("n", "<leader>,", settings.open, { desc = settings.t("Settings", "设置") })

require("window")
require("terminal")

local function run_current()
	require("run_current").run()
end
vim.keymap.set("n", "<leader>x", run_current, { desc = "Run current script" })
vim.api.nvim_create_user_command("RunCurrent", run_current, { desc = "Run current script" })

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local lazy_entry = lazypath .. "/lua/lazy/init.lua"
if not vim.uv.fs_stat(lazy_entry) then
	local clone_path = lazypath .. ".bootstrap-" .. vim.fn.getpid()
	local result = vim.system({
		"git",
		"clone",
		"--no-single-branch",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		clone_path,
	}, { text = true }):wait()

	if result.code ~= 0 then
		error("failed to bootstrap lazy.nvim:\n" .. (result.stderr or result.stdout or "unknown error"))
	end

	if vim.uv.fs_stat(lazypath) then
		local backup = lazypath .. ".incomplete-" .. os.date("%Y%m%d%H%M%S")
		assert(vim.uv.fs_rename(lazypath, backup))
	end
	assert(vim.uv.fs_rename(clone_path, lazypath))
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
	concurrency = 4,
	git = {
		filter = false,
		timeout = 120,
	},
	install = {
		missing = vim.env.NVIM_SKIP_PLUGIN_INSTALL ~= "1",
	},
	change_detection = {
		notify = false,
	},
	performance = {
		rtp = {
			disabled_plugins = {
				"gzip",
				"man",
				"matchit",
				"matchparen",
				"netrwPlugin",
				"nvim",
				"rplugin",
				"shada",
				"spellfile",
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})

require("editconfig")
