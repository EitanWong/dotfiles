-- Editing
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true
vim.opt.winborder = "rounded"

vim.opt.clipboard = "unnamed,unnamedplus"

vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.showbreak = "↳"
vim.opt.whichwrap = "h,l,<,>"

vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.virtualedit = "block"

-- Searching
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.infercase = true
vim.opt.hlsearch = false

-- Indent
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.smartindent = true

-- Folding
vim.opt.foldlevel = 99
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- UI
vim.opt.winblend = 0
vim.opt.pumblend = 0
vim.opt.pumheight = 8

vim.opt.showmode = false
vim.opt.showcmd = false
vim.opt.cmdheight = 0
vim.opt.laststatus = 3

vim.opt.ruler = false
vim.opt.signcolumn = "yes"
vim.opt.shortmess = "fimnxsTAIcF"

-- Cache/Log file
vim.opt.swapfile = false
vim.opt.undofile = true
local nvim_state = vim.fn.stdpath("state")
vim.opt.undodir = nvim_state .. "/undo"
vim.opt.backupdir = nvim_state .. "/backup"
vim.opt.viewdir = nvim_state .. "/view"
for _, dir in ipairs({ vim.o.undodir, vim.o.backupdir, vim.o.viewdir }) do
	vim.fn.mkdir(dir, "p")
end
vim.lsp.log.set_level("warn")

-- Rendering
vim.opt.termguicolors = true

-- Misc
vim.opt.history = 1000
vim.opt.wildignorecase = true

vim.opt.ttimeoutlen = 10

vim.g.loaded_gzip = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_matchparen = 1
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1

vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0

-- Diagnostic
vim.opt.updatetime = 300  -- kept for gitsigns/treesitter CursorHold events

vim.diagnostic.config {
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = "󰌵",
		},
	},
	virtual_text = { spacing = 2, prefix = "●", source = "if_many", severity = { min = vim.diagnostic.severity.WARN } },
	underline = true,
	virtual_lines = false,
	float = { border = "rounded", source = "always", header = " Problems ", max_width = 86 },
	update_in_insert = false,
	severity_sort = true,
}

-- Restore cursor position when opening a file
-- https://github.com/neovim/neovim/issues/16339#issuecomment-1457394370
vim.api.nvim_create_autocmd("BufRead", {
	callback = function(opts)
		vim.api.nvim_create_autocmd("BufWinEnter", {
			once = true,
			buffer = opts.buf,
			callback = function()
				local ft = vim.bo[opts.buf].filetype
				local last_known_line = vim.api.nvim_buf_get_mark(opts.buf, '"')[1]
				if
					not (ft:match("commit") or ft:match("rebase"))
					and last_known_line > 1
					and last_known_line <= vim.api.nvim_buf_line_count(opts.buf)
				then
					vim.api.nvim_feedkeys('g`"', "nx", false)
				end
			end,
		})
	end,
})
