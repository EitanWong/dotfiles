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
			{ "<leader>tp", function() require("neotest").run.run(vim.fn.expand("%:p")) end, desc = "Run test file" },
			{ "<leader>tn", function() require("neotest").run.run() end, desc = "Test nearest" },
			{ "<leader>to", function() require("neotest").output_panel.toggle() end, desc = "Toggle test output" },
			{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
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
			{ "<leader>Du", function() require("dapui").toggle() end, desc = "Toggle debug panels" },
			{ "<leader>DU", function() require("dap").step_out() end, desc = "Step out" },
			{ "<leader>Db", function() require("dap").toggle_breakpoint() end, desc = "Debug breakpoint" },
			{ "<leader>Dc", function() require("dap").continue() end, desc = "Debug continue" },
			{ "<leader>Di", function() require("dap").step_into() end, desc = "Debug step into" },
			{ "<leader>Do", function() require("dap").step_over() end, desc = "Debug step over" },
			{ "<leader>Dr", function() require("dap").repl.toggle() end, desc = "Debug REPL" },
			{ "<leader>Dq", function() require("dap").terminate() end, desc = "Debug stop" },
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
				vim.notify("Install debugpy with :MasonInstall debugpy and restart", vim.log.levels.WARN)
			end
		end,
	},
}
