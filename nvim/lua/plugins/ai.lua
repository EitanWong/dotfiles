local t = require("dotfiles_settings").t

local function ask_neovim_guide()
	local entries, seen = {}, {}
	local function collect(mode, maps)
		for _, map in ipairs(maps) do
			if map.desc and map.desc ~= "" and map.lhs:sub(1, 1) == " " then
				local key = "Space " .. vim.fn.keytrans(map.lhs:sub(2))
				local entry = key .. " — " .. map.desc .. " (" .. mode .. ")"
				if not seen[entry] then
					seen[entry] = true
					table.insert(entries, entry)
				end
			end
		end
	end
	collect("Normal", vim.api.nvim_get_keymap("n"))
	collect("Visual", vim.api.nvim_get_keymap("x"))
	collect("Normal buffer", vim.api.nvim_buf_get_keymap(0, "n"))
	collect("Visual buffer", vim.api.nvim_buf_get_keymap(0, "x"))
	table.sort(entries)
	if #entries > 120 then
		for i = #entries, 121, -1 do table.remove(entries, i) end
	end
	table.insert(entries, "Space r — Rename symbol (requires an LSP attached to the current buffer)")
	table.insert(entries, "Space h — Search keymaps; Space H — Search Neovim commands")
	local system = table.concat({
		"You are a practical guide to this user's current Neovim setup.",
		"Understand the user's natural-language goal and answer in the same language.",
		"Give the exact key sequence or Ex command, mode, prerequisites, and what the user should see next.",
		"Only recommend mappings present in the live keymap catalog below or the explicit search commands. Never invent a shortcut. If no mapping fits, say so and show how to search with Space h or Space H.",
		"For rename, use Space r on a symbol when an LSP is attached. Do not edit files or run tools from this help chat; explain the action so the user can choose it.",
		"Current filetype: " .. (vim.bo.filetype ~= "" and vim.bo.filetype or "unknown"),
		"Live keymaps:\n" .. table.concat(entries, "\n"),
	}, "\n\n")
	vim.ui.input({ prompt = t("What do you want to do? ", "你想在 Neovim 里做什么？") }, function(question)
		if not question or vim.trim(question) == "" then return end
		require("codecompanion").chat({
			params = { adapter = "magpie" },
			messages = { { role = "system", content = system } },
			user_prompt = question,
			stop_context_insertion = true,
			auto_submit = true,
		})
	end)
end

return {
	{
		"zbirenbaum/copilot.lua",
		version = "v3.2.10",
		cmd = "Copilot",
		event = "InsertEnter",
		opts = {
			suggestion = { enabled = false },
			panel = { enabled = false },
		},
	},
	{
		"olimorris/codecompanion.nvim",
		version = "v20.6.0",
		cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
		keys = {
			{ "<leader>AA", "<cmd>CodeCompanionActions<cr>", mode = { "n", "x" }, desc = t("AI actions", "AI 操作") },
			{ "<leader>AC", "<cmd>CodeCompanionChat<cr>", mode = { "n", "x" }, desc = t("New Magpie chat", "新建 Magpie 对话") },
			{ "<leader>AT", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "x" }, desc = t("Resume AI chat", "继续 AI 对话") },
			{ "<leader>AH", ask_neovim_guide, mode = "n", desc = t("Ask AI how to use Neovim", "问 AI 怎么操作") },
			{ "<leader>?", ask_neovim_guide, mode = "n", desc = t("Ask AI how to use Neovim", "问 AI 怎么操作") },
			{ "<leader>AE", "<cmd>'<,'>CodeCompanion /explain<cr>", mode = "x", desc = t("AI explain selection", "AI 解释选区") },
			{ "<leader>AF", ":<C-u>'<,'>CodeCompanion Fix the selected code. Preserve existing behavior and project conventions; make the smallest safe change.<cr>", mode = "x", desc = t("AI fix selection and review diff", "AI 修复选区并审阅差异") },
			{ "<leader>AI", "<cmd>CodeCompanionChat<cr>", mode = "n", desc = t("AI ask / implement", "询问 AI 或实现功能") },
			{ "<leader>AI", ":<C-u>'<,'>CodeCompanion ", mode = "x", desc = t("AI implement selected code", "用 AI 实现选区功能") },
		},
		dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
		init = function()
			local function highlights()
				vim.api.nvim_set_hl(0, "CodeCompanionChatHeader", { link = "Title" })
				vim.api.nvim_set_hl(0, "CodeCompanionChatSeparator", { link = "FloatBorder" })
				vim.api.nvim_set_hl(0, "CodeCompanionChatTool", { link = "DiagnosticInfo" })
			end
			highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = highlights })
		end,
		opts = {
			adapters = { http = { magpie = require("magpie_ai").adapter } },
			interactions = {
				chat = { adapter = "magpie" },
				inline = { adapter = "magpie" },
			},
			display = {
				action_palette = { provider = "snacks", opts = { title = t("✦  AI actions", "✦  AI 操作"), show_preset_actions = true } },
				chat = { window = { layout = "vertical", width = 0.38, border = "rounded" } },
				inline = { diff = { enabled = true } },
			},
		},
	},
}
