local label_text = require("dotfiles_settings").t
local M = {}
local ctrl_i_csi_u = "\27[105;5u"

-- Buffers that present selectable rows but do not own their movement keys.
-- Telescope, Snacks, nvim-cmp, and Trouble configure their own picker windows.
local list_filetypes = {
  qf = true,
  lazy = true,
  mason = true,
  ["neotest-summary"] = true,
  dapui_stacks = true,
  dapui_breakpoints = true,
  dapui_scopes = true,
  dapui_watches = true,
}

function M.setup()
  local group = vim.api.nvim_create_augroup("DotfilesListNavigation", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = vim.tbl_keys(list_filetypes),
    callback = function(event)
      local opts = { buffer = event.buf, silent = true, noremap = true }
      vim.keymap.set("n", "<Up>", "k", vim.tbl_extend("force", opts, { desc = label_text("Previous list item", "上一项") }))
      vim.keymap.set("n", ctrl_i_csi_u, "k", vim.tbl_extend("force", opts, { desc = label_text("Previous list item (Ctrl-i)", "上一项（Ctrl-I）") }))
      vim.keymap.set("n", "<Down>", "j", vim.tbl_extend("force", opts, { desc = label_text("Next list item", "下一项") }))
      vim.keymap.set("n", "i", "k", vim.tbl_extend("force", opts, { desc = label_text("Previous list item (Colemak)", "上一项（Colemak）") }))
      vim.keymap.set("n", "e", "j", vim.tbl_extend("force", opts, { desc = label_text("Next list item (Colemak)", "下一项（Colemak）") }))
      vim.keymap.set("n", "<M-i>", "k", vim.tbl_extend("force", opts, { desc = label_text("Previous list item", "上一项") }))
      vim.keymap.set("n", "<M-e>", "j", vim.tbl_extend("force", opts, { desc = label_text("Next list item", "下一项") }))
      vim.keymap.set("n", "<C-e>", "j", vim.tbl_extend("force", opts, { desc = label_text("Next list item", "下一项") }))
    end,
  })
end

return M
