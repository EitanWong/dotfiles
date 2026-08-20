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
