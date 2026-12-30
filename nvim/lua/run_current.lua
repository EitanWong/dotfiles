local label_text = require("dotfiles_settings").t
local M = {}

local function command(buf, file)
	local root, executable, env
	local ft = vim.bo[buf].filetype
	if ft == "python" then
		local python = require("python_env")
		root = vim.fs.root(file, python.root_markers)
		local venv = python.project_venv(root) or vim.env.VIRTUAL_ENV
		executable = python.interpreter(venv)
		if executable then
			local separator = vim.fn.has("win32") == 1 and ";" or ":"
			env = { VIRTUAL_ENV = venv, PATH = vim.fs.dirname(executable) .. separator .. (vim.env.PATH or "") }
		else
			executable = vim.fn.executable("python3") == 1 and "python3" or "python"
		end
	elseif ft == "sh" or ft == "bash" or ft == "zsh" then
		executable = (ft == "sh" and vim.b[buf].is_bash == 1) and "bash" or ft
	else
		return nil, label_text("No runner is configured for this filetype.", "尚未为该文件类型设置运行工具。")
	end
	if vim.fn.executable(executable) ~= 1 then
		return nil, label_text("Interpreter not found: ", "找不到解释器：") .. executable
	end
	return { executable, file }, root or vim.fs.dirname(file), env
end

local function show(buf)
	local win = vim.fn.bufwinid(buf)
	if win == -1 then
		vim.cmd("botright 12split")
		win = vim.api.nvim_get_current_win()
		vim.api.nvim_win_set_buf(win, buf)
	else
		vim.api.nvim_set_current_win(win)
	end
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	return win
end

function M.run()
	local src = vim.api.nvim_get_current_buf()
	local file = vim.api.nvim_buf_get_name(src)
	if vim.bo[src].buftype ~= "" or file == "" then
		vim.notify(label_text("Open a saved script to run it.", "请先打开已保存的脚本。"), vim.log.levels.WARN)
		return
	end
	local argv, cwd, env = command(src, file)
	if not argv then
		vim.notify(cwd, vim.log.levels.WARN)
		return
	end
	local previous = vim.t.dotfiles_run_buffer
	if previous and vim.api.nvim_buf_is_valid(previous) then
		local job = vim.b[previous].terminal_job_id
		if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
			show(previous)
			vim.cmd.startinsert()
			vim.notify(label_text("A script is still running. Press Ctrl-C to stop it.", "脚本仍在运行。按 Ctrl-C 停止。"), vim.log.levels.INFO)
			return
		end
	else
		previous = nil
	end

	local saved, err = pcall(vim.cmd, "silent update")
	if not saved or vim.fn.filereadable(file) ~= 1 then
		vim.notify(saved and label_text("Save the script before running it.", "请先保存脚本再运行。") or tostring(err), vim.log.levels.ERROR)
		return
	end

	local buf = vim.api.nvim_create_buf(false, true)
	if previous and vim.fn.bufwinid(previous) ~= -1 then
		vim.api.nvim_win_set_buf(vim.fn.bufwinid(previous), buf)
	end
	local win = show(buf)
	local title = label_text(" Run: ", " 运行：") .. vim.fs.basename(file):gsub("%%", "%%%%")
	vim.wo[win].winbar = title
	vim.bo[buf].bufhidden = "hide"
	local function hide()
		vim.api.nvim_win_hide(vim.api.nvim_get_current_win())
	end
	vim.keymap.set("n", "q", hide, { buffer = buf, desc = label_text("Close script output", "关闭脚本输出") })
	vim.keymap.set({ "n", "t" }, "<C-\\>", hide, { buffer = buf, desc = label_text("Hide script output", "隐藏脚本输出") })

	local started, job = pcall(vim.fn.jobstart, argv, {
		term = true,
		cwd = cwd,
		env = env,
		on_exit = function(_, code)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			vim.b[buf].dotfiles_run_status = code
			for _, output_win in ipairs(vim.fn.win_findbuf(buf)) do
				vim.wo[output_win].winbar = title .. label_text("   Exit ", "   退出码 ") .. code
			end
		end,
	})
	if not started or job <= 0 then
		if previous then
			vim.api.nvim_win_set_buf(win, previous)
		end
		vim.api.nvim_buf_delete(buf, { force = true })
		vim.notify(label_text("Could not start the script: ", "无法启动脚本：") .. tostring(job), vim.log.levels.ERROR)
		return
	end
	vim.t.dotfiles_run_buffer = buf
	if previous then
		vim.api.nvim_buf_delete(previous, { force = true })
	end
	vim.cmd.startinsert()
end

return M
