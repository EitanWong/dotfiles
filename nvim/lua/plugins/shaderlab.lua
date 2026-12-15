return {
	{
		"msagca/shaderlab-ls",
		lazy = false,
		dependencies = { "neovim/nvim-lspconfig" },
		build = function(plugin)
			local result = vim.system({ "sh", "build.sh" }, { cwd = plugin.dir, text = true }):wait()
			if result.code ~= 0 then
				error((result.stdout or "") .. (result.stderr or ""))
			end
		end,
		config = function()
			vim.lsp.config("shaderlab_ls", {
				-- Also provide completion when editing a shader outside a Unity project.
				root_dir = function(bufnr, on_dir)
					on_dir(
						vim.fs.root(bufnr, { "ProjectSettings", "Assets", ".git" })
							or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
					)
				end,
				before_init = function(params, config)
					params.initializationOptions = vim.deepcopy(params.initializationOptions or {})
					local options = params.initializationOptions
					options.semanticTokens = { shaderlab = false, hlsl = false, glsl = false }
					-- Unity's macOS include directory lives inside the application bundle.
					if vim.fn.has("macunix") == 1 and not options.unityEditorPath then
						local hub = "/Applications/Unity/Hub/Editor/"
						local version_file = (config.root_dir or "") .. "/ProjectSettings/ProjectVersion.txt"
						if vim.fn.filereadable(version_file) == 1 then
							for _, line in ipairs(vim.fn.readfile(version_file)) do
								local version = line:match("^m_EditorVersion:%s*(%S+)")
								local contents = version and (hub .. version .. "/Unity.app/Contents")
								if contents and vim.fn.isdirectory(contents) == 1 then
									options.unityEditorPath = contents
									break
								end
							end
						end
						if not options.unityEditorPath then
							local editors = vim.fn.glob(hub .. "*/Unity.app/Contents", false, true)
							vim.fn.sort(editors, "v")
							options.unityEditorPath = editors[#editors]
						end
					end
				end,
			})
			vim.lsp.enable("shaderlab_ls")
		end,
	},
}
