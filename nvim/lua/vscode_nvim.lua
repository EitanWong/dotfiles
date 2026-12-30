local label_text = require("dotfiles_settings").t
local ok, vscode = pcall(require, "vscode")
if not ok then
	return
end

if vim.g.vscode_clipboard then
	vim.g.clipboard = vim.g.vscode_clipboard
end

local map = vim.keymap.set

local function action(command, opts)
	return function()
		vscode.action(command, opts or {})
	end
end

-- In VSCode, use native editor groups and tabs while keeping Colemak motions.
map({ "n", "v" }, "tt", action("workbench.action.files.newUntitledFile"), { silent = true })
map({ "n", "v" }, "tT", action("workbench.action.splitEditorRight"), { silent = true })
map({ "n", "v" }, "tn", action("workbench.action.previousEditorInGroup"), { silent = true })
map({ "n", "v" }, "to", action("workbench.action.nextEditorInGroup"), { silent = true })
map({ "n", "v" }, "tN", action("workbench.action.moveEditorLeftInGroup"), { silent = true })
map({ "n", "v" }, "tO", action("workbench.action.moveEditorRightInGroup"), { silent = true })

map("n", "si", action("workbench.action.splitEditorUp"), { silent = true })
map("n", "se", action("workbench.action.splitEditorDown"), { silent = true })
map("n", "sn", action("workbench.action.splitEditorLeft"), { silent = true })
map("n", "so", action("workbench.action.splitEditorRight"), { silent = true })

map("n", "<C-w>i", action("workbench.action.focusAboveGroup"), { silent = true })
map("n", "<C-w>e", action("workbench.action.focusBelowGroup"), { silent = true })
map("n", "<C-w>n", action("workbench.action.focusLeftGroup"), { silent = true })
map("n", "<C-w>o", action("workbench.action.focusRightGroup"), { silent = true })

map("n", "<C-w>I", action("workbench.action.moveEditorToAboveGroup"), { silent = true })
map("n", "<C-w>E", action("workbench.action.moveEditorToBelowGroup"), { silent = true })
map("n", "<C-w>N", action("workbench.action.moveEditorToLeftGroup"), { silent = true })
map("n", "<C-w>O", action("workbench.action.moveEditorToRightGroup"), { silent = true })

map("n", "<C-w>=", action("workbench.action.evenEditorWidths"), { silent = true })
map("n", "<C-w>_", action("workbench.action.toggleEditorWidths"), { silent = true })
map("n", "<C-w>+", action("workbench.action.increaseViewHeight"), { silent = true })
map("n", "<C-w>-", action("workbench.action.decreaseViewHeight"), { silent = true })
map("n", "<C-w><", action("workbench.action.decreaseViewWidth"), { silent = true })
map("n", "<C-w>>", action("workbench.action.increaseViewWidth"), { silent = true })

-- Use the same chords as window.lua and terminal.lua, operating on VS Code UI.
local directions = {
	i = { "Above", "increaseViewHeight" },
	e = { "Below", "decreaseViewHeight" },
	n = { "Left", "decreaseViewWidth" },
	o = { "Right", "increaseViewWidth" },
}
local editor_modes = { "n", "x", "i" }
local prefix = "<C-S-M-w>"
for key, commands in pairs(directions) do
	local side, resize = unpack(commands)
	local focus = action("workbench.action.focus" .. side .. "Group")
	map("n", "<leader>w" .. key, focus, { silent = true, desc = label_text("Focus group ", "聚焦编辑组：") .. require("dotfiles_settings").direction(side) })
	map(editor_modes, prefix .. "j" .. key, focus, { silent = true })
	map(editor_modes, prefix .. "m" .. key, action("workbench.action.moveEditorTo" .. side .. "Group"), { silent = true })
	map(editor_modes, prefix .. "r" .. key, action("workbench.action." .. resize), { silent = true })
end
map(editor_modes, prefix .. "c", action("workbench.action.closeActiveEditor"), { silent = true })
map(editor_modes, prefix .. "q", action("workbench.action.closeAllEditors"), { silent = true })
map(editor_modes, "<C-S-M-s>", action("workbench.action.files.save"), { silent = true })
map(editor_modes, "<C-\\>", action("workbench.action.terminal.toggleTerminal"), { silent = true })

-- The standalone Telescope and LSP plugins aren't loaded in the embedded host.
local features = {
	{ "<leader><leader>", "workbench.action.quickOpen" },
	{ "<leader>e", "workbench.action.quickOpen" },
	{ ",a", "workbench.action.showAllEditors" },
	{ "<leader>;", "workbench.action.showCommands" },
	{ "<leader>/", "workbench.action.findInFiles" },
	{ "<leader>b", "editor.action.revealDefinition" },
	{ "<leader>l", "editor.action.referenceSearch.trigger" },
	{ "<leader>I", "editor.action.goToImplementation" },
	{ "<leader>m", "editor.action.goToTypeDefinition" },
	{ "<leader>u", "workbench.action.showAllSymbols" },
	{ "gd", "editor.action.revealDefinition" },
	{ "gD", "editor.action.revealDeclaration" },
	{ "grr", "editor.action.referenceSearch.trigger" },
	{ "gri", "editor.action.goToImplementation" },
	{ "gy", "editor.action.goToTypeDefinition" },
	{ "K", "editor.action.showHover" },
	{ "<leader>d", "editor.action.showHover" },
	{ "[d", "editor.action.marker.prev" },
	{ "]d", "editor.action.marker.next" },
	{ "<leader><Tab>", "editor.action.triggerSuggest" },
	{ "<leader>f", "editor.action.formatDocument" },
	{ "<leader>i", "editor.action.quickFix" },
	{ "<leader>k", "editor.action.triggerParameterHints" },
	{ "<leader>o", "editor.action.organizeImports" },
}
for _, feature in ipairs(features) do
	map("n", feature[1], action(feature[2]), { silent = true })
end
map(editor_modes, "<C-s>", action("editor.action.triggerParameterHints"), { silent = true })
map({ "n", "x" }, "<leader>a", action("editor.action.quickFix"), { silent = true })
map({ "n", "x" }, "<C-CR>", action("editor.action.quickFix"), { silent = true })
