local M = {}
local path = vim.fn.stdpath("state") .. "/dotfiles-settings.json"
local prefs = {}
if vim.fn.filereadable(path) == 1 then
  local ok, data = pcall(function() return vim.json.decode(table.concat(vim.fn.readfile(path), "\n")) end)
  if ok and type(data) == "table" then prefs = data end
end

local shared = (vim.env.XDG_STATE_HOME or (vim.fn.expand("~") .. "/.local/state")) .. "/dotfiles/language"
local function preference()
  local ok, lines = pcall(vim.fn.readfile, shared, "", 1)
  local value = ok and lines[1] or "auto"
  return (value == "zh-CN" or value == "en") and value or "auto"
end
prefs.language = preference()
local function system_language()
  if vim.fn.has("mac") == 1 then
    local ok, result = pcall(function()
      return vim.system({ "/usr/bin/defaults", "read", "-g", "AppleLanguages" }, { text = true }):wait(500)
    end)
    if ok and result.code == 0 then
      local first = result.stdout:match('^%s*%(%s*"?([%w_-]+)')
      if first then return first end
    end
  end
  for _, name in ipairs({ "LC_ALL", "LC_MESSAGES", "LANG" }) do
    local value = vim.env[name]
    if value and value ~= "" then return value end
  end
  return "en"
end

function M.resolve(choice, system)
  if choice == "zh-CN" or choice == "en" then return choice end
  local tag = (system or ""):lower():gsub("_", "-"):match("^[^.@]+") or ""
  if tag == "zh" or tag:match("^zh%-") then return "zh-CN" end
  return "en"
end

M.language = M.resolve(prefs.language, (prefs.language == nil or prefs.language == "auto") and system_language() or nil)
function M.t(en, zh) return M.language == "zh-CN" and zh or en end

local directions = { left = "左", right = "右", up = "上", down = "下", top = "上", bottom = "下", above = "上", below = "下" }
function M.direction(name)
  return M.t(name, directions[name:lower()] or name)
end

function M.appearance()
  return (prefs.appearance == "dark" or prefs.appearance == "light") and prefs.appearance or nil
end

function M.setup()
  pcall(vim.cmd.language, { args = { "messages", M.t("C", "zh_CN.UTF-8") } })
  if type(prefs.relative_numbers) == "boolean" then vim.opt.relativenumber = prefs.relative_numbers end
end

local function save(key, value)
  local next_prefs = vim.tbl_extend("force", prefs, { [key] = value })
  local path = key == "language" and shared or path
  local ok, err = pcall(function()
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local tmp = path .. "." .. vim.fn.getpid()
    assert(vim.fn.writefile({ key == "language" and value or vim.json.encode(next_prefs) }, tmp) == 0)
    assert(vim.uv.fs_rename(tmp, path))
  end)
  if not ok then
    vim.notify(M.t("Could not save settings: ", "无法保存设置：") .. tostring(err), vim.log.levels.ERROR)
    return false
  end
  prefs = next_prefs
  return true
end

function M.open()
  prefs.language = preference()
  local t = M.t
  local function choose(key, title, choices)
    vim.ui.select(choices, { prompt = title, format_item = function(item)
      return (item[1] == (prefs[key] or "auto") and "● " or "  ") .. item[2]
    end }, function(item)
      if item and save(key, item[1]) then
        vim.notify(t("Saved. Reopen the terminal and Neovim to apply.", "已保存。重新打开终端和 Neovim 后生效。"))
      end
    end)
  end
  local rows = {
    { t("AI service", "AI 服务"), "CodeCompanion", function() require("magpie_ai").open() end },
    { t("Language", "界面语言"), (prefs.language == "zh-CN" and "简体中文") or (prefs.language == "en" and "English") or (t("Follow system", "跟随系统") .. " (" .. t("English", "简体中文") .. ")"), function()
      choose("language", t("Terminal language", "全局界面语言"), {
        { "auto", t("Follow system", "跟随系统") }, { "en", "English" }, { "zh-CN", "简体中文" },
      })
    end },
    { t("Appearance", "外观"), M.appearance() and (M.appearance() == "dark" and t("Dark", "深色") or t("Light", "浅色")) or t("Follow system", "跟随系统"), function()
      choose("appearance", t("Appearance", "外观"), {
        { "auto", t("Follow system", "跟随系统") }, { "light", t("Light", "浅色") }, { "dark", t("Dark", "深色") },
      })
    end },
    { t("Relative line numbers", "相对行号"), vim.wo.relativenumber and t("On", "开") or t("Off", "关"), function()
      local enabled = not vim.wo.relativenumber
      if save("relative_numbers", enabled) then vim.opt.relativenumber = enabled end
    end },
  }
  vim.ui.select(rows, { prompt = t("Neovim Settings", "Neovim 设置"), format_item = function(item)
    return item[1] .. "  ·  " .. item[2]
  end }, function(item) if item then item[3]() end end)
end

return M
