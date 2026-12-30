local action_label = require("dotfiles_settings").t
-- ===================================================================
-- Colemak 水平行键位映射 (n=←, e=↓, i=↑, o=→)
-- 设计思路:
--   Vim 原版使用 hjkl 是因为它们在 QWERTY 中排一行
--   Colemak 中排是 n e i o，物理位置完全对等
--   语义分配: n(hunt)→搜索, j(jump)→词尾, k(key-in)→插入, l(line)→新行
-- ===================================================================

-- leader key
vim.g.mapleader = " "
vim.g.maplocalleader = ","
vim.keymap.set("", "<Space>", "<Nop>")
-- Ghostty maps Ctrl-I to Up for consistent picker navigation. Keep Vim's
-- native jump-forward action available as Space + Up.
vim.keymap.set("n", "<leader><Up>", function()
  local ctrl_i = vim.api.nvim_eval([=["\<*C-I>"]=])
  vim.api.nvim_feedkeys(ctrl_i, "n", false)
end, { desc = action_label("Jump forward in location history", "前进到下一处位置") })

-- special keys
vim.keymap.set({ "n", "v" }, ";", ":")
vim.keymap.set("", "<Tab>", "<Nop>") -- will be handled in plugins

-- ═══════════════════════════════════════════════════════════════════
-- 方向键 (Colemak 中排水平行)
-- ═══════════════════════════════════════════════════════════════════
vim.keymap.set("", "n", "h", { noremap = true })    -- ← 左移
vim.keymap.set("", "e", "j", { noremap = true })    -- ↓ 下移
vim.keymap.set("", "i", "k", { noremap = true })    -- ↑ 上移
vim.keymap.set("", "o", "l", { noremap = true })    -- → 右移

-- 大方向移动 (Shift + 方向 = 该方向的极端或大跳)
vim.keymap.set("", "N", "^", { noremap = true })    -- ← 极端左 = 行首
vim.keymap.set("", "E", "5j", { noremap = true })   -- ↓ 大跳下 = 下5行
vim.keymap.set("", "I", "5k", { noremap = true })   -- ↑ 大跳上 = 上5行
vim.keymap.set("", "O", "$", { noremap = true })    -- → 极端右 = 行尾

-- Ctrl-I/E navigate lists. Move lines deliberately with Space z i/e.
vim.keymap.set("n", "<leader>zi", 'line(".")>1 ? ":m .-2<CR>" : ""', { expr = true, silent = true, desc = action_label("Move up", "向上移动") })
vim.keymap.set("n", "<leader>ze", 'line(".")<line("$") ? ":m .+1<CR>" : ""', { expr = true, silent = true, desc = action_label("Move down", "向下移动") })
vim.keymap.set("v", "<leader>zi", 'line(".")>1 ? ":m \'<-2<CR>gv" : ""', { expr = true, silent = true, desc = action_label("Move up", "向上移动") })
vim.keymap.set("v", "<leader>ze", 'line(".")<line("$") ? ":m \'>+1<CR>gv" : ""', { expr = true, silent = true, desc = action_label("Move down", "向下移动") })
vim.keymap.set("c", "<C-n>", "<Up>")
for key, arrow in pairs({ n = "Left", e = "Down", i = "Up", o = "Right" }) do
  vim.keymap.set({ "i", "c", "n", "x", "t" }, "<M-" .. key .. ">", "<" .. arrow .. ">", { silent = true })
  vim.keymap.set("n", "<C-w>" .. key, "<C-w><" .. require("dotfiles_settings").direction(arrow) .. ">", { desc = action_label("Focus ", "聚焦方向：") .. require("dotfiles_settings").direction(arrow) })
end
vim.keymap.set("c", "<C-e>", "<Down>")

-- ═══════════════════════════════════════════════════════════════════
-- 被位移的命令 → 腾出的键 (h j k l)
-- ═══════════════════════════════════════════════════════════════════
-- 原 n (next search / hunt) → h
vim.keymap.set("n", "h", "n", { noremap = true })
vim.keymap.set("n", "H", "N", { noremap = true })

-- 原 e (word end / jump + forward) → j
vim.keymap.set("", "j", "e", { noremap = true })
vim.keymap.set("", "J", "E", { noremap = true })

-- 原 i (insert mode / key in) → k
vim.keymap.set("n", "k", function()
  return #vim.fn.getline(".") == 0 and '"_cc' or "i"
end, { expr = true })
vim.keymap.set({ "x", "o" }, "k", "i", { noremap = true, desc = action_label("Inner text object", "内部文本对象") })
vim.keymap.set("v", "K", "I", { noremap = true })

-- 原 o (open line below / line) → l
vim.keymap.set("n", "l", "o", { noremap = true })
vim.keymap.set("n", "L", "O", { noremap = true })
vim.keymap.set("n", "U", "<C-r>", { noremap = true })

-- ═══════════════════════════════════════════════════════════════════
-- 原位保留的重要键 (未被位移)
-- ═══════════════════════════════════════════════════════════════════
-- u = u (撤销) — Colemak 右手上排，不变
-- U = U (恢复) — 不变
-- p, P (粘贴) — 不变
-- y, Y (复制) — 不变
-- d, D (删除) — 不变
-- c, C (修改) — 不变
-- b (词首后退) — Colemak 左手中排，不变
-- w (词首前进) — Colemak 左手食指，不变
-- f, t, ;, , (行内搜索) — 不变
-- v V (可视模式) — 不变
-- / ? (全文搜索) — 不变
-- % (匹配括号) — 不变
-- gg G (文件头/尾) — 不变
-- zz zt zb (屏幕滚动) — 不变

-- ═══════════════════════════════════════════════════════════════════
-- 搜索键 (保留原有 =/- 方案不变)
-- ═══════════════════════════════════════════════════════════════════
vim.keymap.set("n", "-", "'Nn'[v:searchforward]", { expr = true })
vim.keymap.set("x", "-", "'Nn'[v:searchforward]", { expr = true })
vim.keymap.set("o", "-", "'Nn'[v:searchforward]", { expr = true })
vim.keymap.set("n", "=", "'nN'[v:searchforward]", { expr = true })
vim.keymap.set("x", "=", "'nN'[v:searchforward]", { expr = true })
vim.keymap.set("o", "=", "'nN'[v:searchforward]", { expr = true })
vim.keymap.set("v", "-", function() require("utils").search(false) end)
vim.keymap.set("v", "=", function() require("utils").search(true) end)

-- ═══════════════════════════════════════════════════════════════════
-- 其他键
-- ═══════════════════════════════════════════════════════════════════

-- s is the window-command prefix used by window.lua.
-- r (替换) 不变 — Colemak 左手上排
-- m (标记) 不变 — Colemak 左手无名指上排

-- yank, paste 增强
vim.keymap.set("x", "p", '"_dP')
vim.keymap.set("x", "P", '"_dp')
vim.keymap.set({ "n", "v" }, "x", '"_x')

-- Tab 管理
vim.keymap.set({ "n", "v" }, "tt", ":tabe<CR>", { silent = true })
vim.keymap.set({ "n", "v" }, "tT", ":tab split<CR>", { silent = true })
vim.keymap.set({ "n", "v" }, "tn", ":-tabnext<CR>", { silent = true })
vim.keymap.set({ "n", "v" }, "to", ":+tabnext<CR>", { silent = true })
vim.keymap.set({ "n", "v" }, "tN", ":-tabmove<CR>", { silent = true })
vim.keymap.set({ "n", "v" }, "tO", ":+tabmove<CR>", { silent = true })

-- 其他常用
vim.keymap.set("n", "<C-S-M-s>", ":up<CR>", { silent = true })
vim.keymap.set("i", "<C-S-M-s>", "<Esc>:up<CR>a", { silent = true })
vim.keymap.set("v", "<C-S-M-s>", "<Esc>:up<CR>", { silent = true })

vim.keymap.set("", "<C-a>", "ggVG$")
vim.keymap.set({ "i", "v" }, "<C-a>", "<Esc>ggVG$")

vim.keymap.set("n", "<leader>td", ":filetype detect<CR>", { silent = true, desc = action_label("Detect filetype", "检测文件类型") })

vim.keymap.set("", "<C-->", "<C-a>")
vim.keymap.set({ "i", "v" }, "<C-->", "<Esc><C-a>a")
vim.keymap.set("", "<C-=>", "<C-x>")
vim.keymap.set({ "i", "v" }, "<C-=>", "<Esc><C-x>a")

vim.keymap.set("n", "<leader>`", function() require("lazy").profile() end)

vim.keymap.set("n", "<leader>tl", function()
  local current = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config { virtual_lines = not current and { current_line = true } or false }
end, { desc = action_label("Toggle expanded line diagnostics", "展开或收起行诊断") })
