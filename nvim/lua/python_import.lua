local M = {}

local function symbol_at(line, col)
	local offset = 0
	while offset <= col do
		local word, first, last = unpack(vim.fn.matchstrpos(line, [[\k\+]], offset))
		if first < 0 or first > col then
			return
		end
		if last > col then
			return word, last
		end
		offset = last
	end
end

function M.add()
	local buf = vim.api.nvim_get_current_buf()
	local client = vim.lsp.get_clients({ bufnr = buf, name = "pyright" })[1]
	if not client then
		local hint = vim.fn.executable("pyright") == 1 and "Reopen the Python file."
			or "Run :MasonInstall pyright, then restart Neovim."
		vim.notify("Python import provider is not attached. " .. hint, vim.log.levels.WARN)
		return
	end

	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local line = vim.api.nvim_get_current_line()
	local word, last = symbol_at(line, col)
	if not word then
		vim.notify("Place the cursor on the Python name to import.", vim.log.levels.INFO)
		return
	end

	local encoding = client.offset_encoding
	local tick = vim.api.nvim_buf_get_changedtick(buf)
	local function current()
		return vim.api.nvim_get_current_buf() == buf
			and vim.api.nvim_buf_is_loaded(buf)
			and vim.bo[buf].modifiable
			and vim.api.nvim_buf_get_changedtick(buf) == tick
	end
	local function apply(item)
		if not item then
			return
		end
		if not current() then
			vim.notify("Buffer changed. Run Add missing import again.", vim.log.levels.WARN)
			return
		end
		vim.lsp.util.apply_text_edits(item.additionalTextEdits, buf, encoding)
	end

	local sent = client:request("textDocument/completion", {
		textDocument = vim.lsp.util.make_text_document_params(buf),
		position = { line = row - 1, character = vim.str_utfindex(line, encoding, last) },
		context = { triggerKind = 1 },
	}, function(err, result)
		if not current() then
			return
		end
		if err then
			vim.notify("Could not look up a Python import: " .. err.message, vim.log.levels.WARN)
			return
		end
		local choices = {}
		for _, item in ipairs(type(result) == "table" and (result.items or result) or {}) do
			if item.label == word then
				if #(item.additionalTextEdits or {}) == 0 then
					vim.notify(word .. " is already available in this scope.", vim.log.levels.INFO)
					return
				end
				table.insert(choices, item)
			end
		end
		if #choices == 0 then
			vim.notify("No import found for " .. word .. ".", vim.log.levels.INFO)
		elseif #choices == 1 then
			apply(choices[1])
		else
			vim.ui.select(choices, {
				prompt = "Import " .. word .. " from:",
				format_item = function(item)
					local detail = vim.tbl_get(item, "labelDetails", "detail") or ""
					return detail:match("^ %(import (.+)%)$")
						or vim.trim(item.additionalTextEdits[1].newText:gsub("%s+", " "))
				end,
			}, apply)
		end
	end, buf)
	if not sent then
		vim.notify("Python import provider stopped. Reopen the Python file.", vim.log.levels.WARN)
	end
end

return M
