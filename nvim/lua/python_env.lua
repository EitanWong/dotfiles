local M = {}

M.root_markers = {
	{
		"pyrightconfig.json",
		"pyproject.toml",
		"uv.lock",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		"Pipfile",
		".venv",
	},
	".git",
}

function M.interpreter(venv)
	if venv and venv ~= "" then
		local bin = vim.fn.has("win32") == 1 and "Scripts/python.exe" or "bin/python"
		local path = vim.fs.joinpath(venv, bin)
		return vim.fn.executable(path) == 1 and path or nil
	end
end

function M.project_venv(root)
	local venv = root and vim.fs.joinpath(root, ".venv")
	if venv and vim.fn.filereadable(vim.fs.joinpath(venv, "pyvenv.cfg")) == 1 and M.interpreter(venv) then
		return venv
	end
end

function M.resolve(root)
	root = root or vim.fs.root(0, M.root_markers) or vim.fn.getcwd()
	return M.interpreter(M.project_venv(root)) or M.interpreter(vim.env.VIRTUAL_ENV)
		or (vim.fn.executable("python3") == 1 and "python3" or "python")
end

return M
