local M = {}

local function show_error(job, message)
	ya.preview_widget(job, ui.Text.parse(message):area(job.area):wrap(ui.Wrap.YES))
end

function M:peek(job)
	local child, err = Command("glow")
		:arg({ "-w", tostring(job.area.w), "-s", "dark", tostring(job.file.path) })
		:env("CLICOLOR_FORCE", "1")
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()

	if not child then
		return show_error(job, "glow: " .. err)
	end

	local limit = job.area.h
	local lines, errors = {}, {}
	local count = 0
	repeat
		local line, event = child:read_line()
		if event == 1 then
			errors[#errors + 1] = line
		elseif event ~= 0 then
			break
		end

		count = count + 1
		if count > job.skip then
			lines[#lines + 1] = line
		end
	until count >= job.skip + limit

	child:start_kill()
	if #errors > 0 then
		show_error(job, table.concat(errors, ""))
	elseif job.skip > 0 and count < job.skip + limit then
		ya.emit("peek", { math.max(0, count - limit), only_if = job.file.url, upper_bound = true })
	else
		ya.preview_widget(job, ui.Text.parse(table.concat(lines, "")):area(job.area))
	end
end

function M:seek(job)
	require("code"):seek(job)
end

return M
