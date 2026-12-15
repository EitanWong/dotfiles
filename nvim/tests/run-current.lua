-- NVIM_SKIP_TOOL_INSTALL=1 nvim --headless -i NONE '+luafile nvim/tests/run-current.lua'
local root = vim.fn.tempname()

local function main()
	vim.fn.mkdir(root, "p")
	local venv = vim.fs.joinpath(root, ".venv")
	local creation = vim.system({ "python3", "-m", "venv", "--without-pip", venv }, { text = true }):wait()
	assert(creation.code == 0, creation.stderr)
	vim.fn.writefile({ "[project]", 'name = "run-test"', 'version = "0.0.0"' }, root .. "/pyproject.toml")
	local dir = root .. "/with spaces"
	vim.fn.mkdir(dir, "p")
	local file = dir .. "/current script.py"
	vim.fn.writefile({ "print('contents on disk before run')" }, file)
	vim.cmd.edit(vim.fn.fnameescape(file))
	local source_win = vim.api.nvim_get_current_win()
	local unrelated = vim.api.nvim_create_buf(true, false)
	vim.api.nvim_buf_set_lines(unrelated, 0, -1, false, { "unsaved elsewhere" })
	local function run(lines, exit, output)
		vim.api.nvim_set_current_win(source_win)
		vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
		vim.api.nvim_feedkeys(" x", "mx", false)
		local buf = vim.api.nvim_get_current_buf()
		assert(vim.bo[buf].buftype == "terminal", "Space x did not open the runner")
		assert(
			vim.wait(5000, function()
				local transcript = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
				return transcript:find(output, 1, true) and vim.b[buf].dotfiles_run_status == exit
			end),
			"Expected runner output and exit status: " .. output
		)
		local src = vim.api.nvim_win_get_buf(source_win)
		assert(vim.deep_equal(vim.fn.readfile(file), vim.api.nvim_buf_get_lines(src, 0, -1, false)), "Script not saved")
		assert(not vim.bo[src].modified, "Current script still marked modified")
		assert(vim.bo[unrelated].modified, "Another buffer was saved")
		return buf, vim.api.nvim_get_current_win()
	end
	local old, win = run({
		"import os, sys",
		"assert os.path.samefile(sys.prefix, os.environ['VIRTUAL_ENV'])",
		"assert os.path.samefile(sys.prefix, '.venv')",
		"print('Project virtualenv and working directory OK')",
	}, 0, "Project virtualenv and working directory OK")
	local new, reused = run({ "import sys", "print('Visible failure')", "sys.exit(7)" }, 7, "Visible failure")
	assert(reused == win and new ~= old and not vim.api.nvim_buf_is_valid(old), "Runner split was not reused")
	vim.api.nvim_set_current_win(source_win)
	local shell = dir .. "/shell script.sh"
	vim.fn.writefile({ "#!/bin/bash", 'words=("Shell runner OK")', 'printf "%s\n" "${words[0]}"' }, shell)
	vim.cmd.edit(vim.fn.fnameescape(shell))
	vim.api.nvim_feedkeys(" x", "mx", false)
	local shell_buf = vim.api.nvim_get_current_buf()
	assert(
		vim.wait(5000, function()
			return vim.b[shell_buf].dotfiles_run_status == 0
				and vim.tbl_contains(vim.api.nvim_buf_get_lines(shell_buf, 0, -1, false), "Shell runner OK")
		end),
		"The shell runner did not honor the Bash filetype"
	)
	print(
		"Run current: Space x, saved buffer only, project cwd and venv, paths with spaces, split reuse, exit 0 and 7, Bash OK"
	)
end

local ok, err = xpcall(main, debug.traceback)
for _, client in ipairs(vim.lsp.get_clients()) do
	client:stop(true)
end
vim.fn.delete(root, "rf")
if not ok then
	io.stderr:write(err .. "\n")
	vim.cmd("cquit 1")
end
vim.cmd("qa!")
