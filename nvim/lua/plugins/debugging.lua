local label_text = require("dotfiles_settings").t
return {
	-- An extensible framework for interacting with tests within NeoVim
	{
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-neotest/nvim-nio",
			"nvim-lua/plenary.nvim",
			"antoinemadec/FixCursorHold.nvim",
			"nvim-treesitter/nvim-treesitter",
			"nvim-neotest/neotest-plenary",
			"rouge8/neotest-rust",
			"nvim-neotest/neotest-python",
		},
		keys = {
			{ "<leader>s", function() require("neotest").run.run() end },
			{ "<leader>S", function() require("neotest").output.open { enter = true } end },
			{ "<leader>tp", function() require("neotest").run.run(vim.fn.expand("%:p")) end, desc = label_text("Run test file", "运行当前文件的测试") },
			{ "<leader>tn", function() require("neotest").run.run() end, desc = label_text("Test nearest", "运行最近的测试") },
			{ "<leader>to", function() require("neotest").output_panel.toggle() end, desc = label_text("Toggle test output", "切换测试输出") },
			{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = label_text("Toggle test summary", "切换测试摘要") },
		},
		config = function()
			require("neotest").setup {
				summary = { mappings = { expand = { "<Tab>", "l" }, output = "v", next_failed = "]t", prev_failed = "[t" } },
				adapters = {
					require("neotest-plenary"),
					require("neotest-rust") {
						args = { "--no-capture" },
					},
					require("neotest-python") { python = function(root) return { require("python_env").resolve(root) } end },
				},
			}
		end,
	},
	{
		"mfussenegger/nvim-dap",
		dependencies = { "rcarriga/nvim-dap-ui", "nvim-neotest/nvim-nio", "mfussenegger/nvim-dap-python" },
		keys = {
			{ "<leader>Du", function() require("dapui").toggle() end, desc = label_text("Toggle debug panels", "切换调试面板") },
			{ "<leader>DU", function() require("dap").step_out() end, desc = label_text("Step out", "单步跳出") },
			{ "<leader>Db", function() require("dap").toggle_breakpoint() end, desc = label_text("Debug breakpoint", "切换断点") },
			{ "<leader>Dc", function() require("dap").continue() end, desc = label_text("Debug continue", "继续调试") },
			{ "<leader>Di", function() require("dap").step_into() end, desc = label_text("Debug step into", "单步进入") },
			{ "<leader>Do", function() require("dap").step_over() end, desc = label_text("Debug step over", "单步跳过") },
			{ "<leader>Dr", function() require("dap").repl.toggle() end, desc = label_text("Debug REPL", "调试控制台") },
			{ "<leader>Dq", function() require("dap").terminate() end, desc = label_text("Debug stop", "停止调试") },
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")
			dapui.setup({ floating = { border = "rounded" }, controls = { enabled = true } })
			vim.fn.sign_define("DapBreakpoint", { text = "", texthl = "DiagnosticError" })
			vim.fn.sign_define("DapStopped", { text = "", texthl = "DiagnosticWarn", linehl = "Visual" })
			dap.listeners.after.event_initialized["dotfiles"] = function() dapui.open() end
			dap.listeners.before.event_terminated["dotfiles"] = function() dapui.close() end
			dap.listeners.before.event_exited["dotfiles"] = function() dapui.close() end
			local python = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
			local adapter = require("dap-python")
			adapter.resolve_python = function() return require("python_env").resolve() end
			if vim.fn.executable(python) == 1 then
				adapter.setup(python)
			elseif vim.fn.executable("uv") == 1 then
				adapter.setup("uv")
			else
				vim.notify(label_text("Install debugpy with :MasonInstall debugpy and restart", "请运行 :MasonInstall debugpy 并重启 Neovim"), vim.log.levels.WARN)
			end
		end,
	},
}
