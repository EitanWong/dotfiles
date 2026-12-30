local t = require("dotfiles_settings").t
local M = {}
local uv = vim.uv
local dir = vim.fn.stdpath("state") .. "/dotfiles-ai"
local default_endpoint = "http://127.0.0.1:3425/v1"
local default_model = "lunflux-deepseek/deepseek-flash"
local function read(name)
  local fd = uv.fs_open(dir .. "/" .. name, "r", 0)
  if not fd then return end
  local stat = uv.fs_fstat(fd)
  local data = stat and stat.size < 8192 and uv.fs_read(fd, stat.size, 0)
  uv.fs_close(fd)
  return data and data ~= "" and data or nil
end

local function write(name, value)
  if not uv.fs_stat(dir) and not uv.fs_mkdir(dir, 448) then return false end
  local fd, tmp = uv.fs_mkstemp(dir .. "/.tmp-XXXXXX") -- owner-only (0600)
  if not fd then return false end
  local n = uv.fs_write(fd, value, 0)
  local closed = uv.fs_close(fd)
  if closed and n == #value and uv.fs_rename(tmp, dir .. "/" .. name) then return true end
  uv.fs_unlink(tmp)
  return false
end

local function endpoint_info(value)
  local scheme, authority, path = value:match("^(https?)://([^/]+)(.*)$")
  if not scheme or value:find("[%s%z?#@\\]") then return end
  local host = authority:match("^([^:]+):?%d*$") or authority:match("^(%[::1%]):?%d*$")
  if not host then return end
  local local_only = host == "127.0.0.1" or host == "localhost" or host == "[::1]"
  if scheme ~= "https" and not local_only then return end
  local route = (path or ""):gsub("/+$", "")
  if route == "" then
    route = "/v1"
  elseif route:match("/chat/completions$") then
    route = route:gsub("/chat/completions$", "")
  end
  local origin = scheme .. "://" .. authority
  return origin .. route, local_only, origin, route .. "/chat/completions", route .. "/models"
end

local function saved_key(endpoint)
  local raw = read("api-key")
  if not raw then return end
  local ok, data = pcall(vim.json.decode, raw)
  if ok and type(data) == "table" and data.endpoint == endpoint and type(data.key) == "string" then
    return data.key
  end
end

function M.adapter()
  local endpoint = read("endpoint") or default_endpoint
  local base, local_only, origin, chat_url, models_endpoint = endpoint_info(endpoint)
  assert(base, "Invalid CodeCompanion endpoint; open :DotfilesSettings to correct it")
  local model = read("model") or default_model
  local key = saved_key(base) or (base == default_endpoint and (vim.env.MAGPIE_GATEWAY_KEY or "magpie"))
  assert(not key or not key:find("[%c]"), "Invalid CodeCompanion API key; reset it in :DotfilesSettings")
  return require("codecompanion.adapters").extend("openai_compatible", {
    name = "magpie",
    formatted_name = local_only and t("Magpie (local)", "Magpie（本机）") or t("Custom AI service", "自定义 AI 服务"),
    raw = local_only and { "--noproxy", "*", "--max-redirs", "0" } or { "--max-redirs", "0" },
    env = {
      url = origin,
      api_key = function() return key end,
      chat_url = chat_url,
      models_endpoint = models_endpoint,
    },
    schema = { model = { default = model, choices = { model } } },
  })
end

function M.open()
  local endpoint = read("endpoint") or default_endpoint
  local function save(name, value)
    vim.notify(write(name, value)
      and t("Saved. Open a new CodeCompanion chat to apply.", "已保存。新开一个 CodeCompanion 对话即可生效。")
      or t("Could not save AI settings.", "无法保存 AI 设置。"))
  end
  local rows = {
    { t("API endpoint", "API 端点"), endpoint, function()
      vim.ui.input({ prompt = t("OpenAI-compatible API URL: ", "OpenAI 兼容 API 地址："), default = endpoint }, function(value)
        if not value then return end
        value = vim.trim(value)
        local normalized = endpoint_info(value ~= "" and value or default_endpoint)
        if not normalized then
          vim.notify(t("Use HTTPS, or HTTP on loopback only.", "请使用 HTTPS；只有本机回环地址可使用 HTTP。"), vim.log.levels.ERROR)
          return
        end
        -- Require the key to be re-entered when changing the destination.
        if normalized ~= endpoint then
          local _, _, code = uv.fs_unlink(dir .. "/api-key")
          if code and code ~= "ENOENT" then
            vim.notify(t("Could not clear the previous endpoint's key.", "无法清除旧端点的密钥。"), vim.log.levels.ERROR)
            return
          end
          save("endpoint", normalized)
        end
      end)
    end },
    { t("Model", "模型"), read("model") or default_model, function()
      vim.ui.input({ prompt = t("Exact model ID: ", "完整模型 ID："), default = read("model") or default_model }, function(value)
        if value then save("model", vim.trim(value)) end
      end)
    end },
    { t("API key", "API 密钥"), saved_key(endpoint) and t("Set", "已设置") or t("Default / unset", "默认或未设置"), function()
      local key = vim.fn.inputsecret(t("New API key (empty keeps current): ", "新 API 密钥（留空不修改）："))
      if key ~= "" and #key <= 4096 and not key:find("[%c]") then save("api-key", vim.json.encode({ endpoint = endpoint, key = key })) end
    end },
    { t("Clear API key", "清除 API 密钥"), "", function() save("api-key", "") end },
  }
  vim.ui.select(rows, {
    prompt = t("CodeCompanion AI service", "CodeCompanion AI 服务"),
    format_item = function(row) return row[1] .. (row[2] == "" and "" or "  ·  " .. row[2]) end,
  }, function(row) if row then row[3]() end end)
end

return M
