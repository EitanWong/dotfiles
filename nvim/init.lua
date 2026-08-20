require("core")
require("keymap")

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

require("window")
require("terminal")
require("apple_theme").setup()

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
				"health",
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

local commands = require("lazy.view.config").commands
commands.install = nil
commands.update = nil
commands.clean = nil
commands.check = nil
commands.restore.button = false
commands.help = nil

require("editconfig")
