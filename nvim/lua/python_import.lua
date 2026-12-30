local label_text = require("dotfiles_settings").t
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
		local hint = vim.fn.executable("pyright") == 1 and label_text("Reopen the Python file.", "请重新打开 Python 文件。")
			or label_text("Run :MasonInstall pyright, then restart Neovim.", "请运行 :MasonInstall pyright 并重启 Neovim。")
		vim.notify(label_text("Python import provider is not attached. ", "Python 导入服务尚未连接。") .. hint, vim.log.levels.WARN)
		return
	end

	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local line = vim.api.nvim_get_current_line()
	local word, last = symbol_at(line, col)
	if not word then
		vim.notify(label_text("Place the cursor on the Python name to import.", "请把光标移到要导入的 Python 名称上。"), vim.log.levels.INFO)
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
			vim.notify(label_text("Buffer changed. Run Add missing import again.", "文件内容有变化，请重新添加缺失的导入。"), vim.log.levels.WARN)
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
			vim.notify(label_text("Could not look up a Python import: ", "无法查询 Python 导入：") .. err.message, vim.log.levels.WARN)
			return
		end
		local choices = {}
		for _, item in ipairs(type(result) == "table" and (result.items or result) or {}) do
			if item.label == word then
				if #(item.additionalTextEdits or {}) == 0 then
					vim.notify(word .. label_text(" is already available in this scope.", " 在当前作用域内已可用。"), vim.log.levels.INFO)
					return
				end
				table.insert(choices, item)
			end
		end
		if #choices == 0 then
			vim.notify(label_text("No import found for ", "找不到可导入的名称：") .. word .. ".", vim.log.levels.INFO)
		elseif #choices == 1 then
			apply(choices[1])
		else
			vim.ui.select(choices, {
				prompt = label_text("Import ", "导入 ") .. word .. label_text(" from:", "，请选择来源"),
				format_item = function(item)
					local detail = vim.tbl_get(item, "labelDetails", "detail") or ""
					return detail:match("^ %(import (.+)%)$")
						or vim.trim(item.additionalTextEdits[1].newText:gsub("%s+", " "))
				end,
			}, apply)
		end
	end, buf)
	if not sent then
		vim.notify(label_text("Python import provider stopped. Reopen the Python file.", "Python 导入服务已停止，请重新打开文件。"), vim.log.levels.WARN)
	end
end

return M
