local t = require("dotfiles_settings").t

return {
  {
    "folke/snacks.nvim", priority = 1000, lazy = false,
    opts = {
      picker = {
        ui_select = true,
        -- Ctrl-i and Tab are the same terminal keycode. Make the shared
        -- selection action move upward consistently across picker windows.
        win = {
          input = {
            keys = {
              ["<C-i>"] = { "list_up", mode = { "i", "n" } },
            },
          },
        },
      },
      indent = { enabled = true, animate = { enabled = false }, scope = { enabled = true } },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 3000, style = "compact" },
      dashboard = {
        enabled = true,
        preset = {
          header = t("◉   Workspace     /     Neovim", "◉   工作区     /     Neovim"),
          keys = {
            { key = "f", desc = t("Find files", "查找文件"), action = ":Telescope find_files" },
            { key = "r", desc = t("Recent files", "最近文件"), action = ":Telescope oldfiles" },
            { key = "/", desc = t("Search project", "搜索项目"), action = ":Telescope live_grep" },
            { key = "k", desc = t("Keyboard shortcuts", "快捷键"), action = ":Telescope keymaps" },
            { key = "c", desc = t("Commands", "命令"), action = ":Telescope commands" },
            { key = "a", desc = t("New file", "新建文件"), action = ":enew" },
            { key = "q", desc = t("Quit", "退出"), action = ":qa" },
          },
        },
      },
    },
  },
  {
    "catppuccin/nvim", name = "catppuccin", lazy = false, priority = 1000,
    config = function() require("apple_theme").setup() end,
  },
  {
    "f-person/auto-dark-mode.nvim", event = "VimEnter",
    cond = function()
      local system = vim.uv.os_uname().sysname
      return not require("apple_theme").override() and not vim.env.SSH_CONNECTION
        and (system ~= "Linux" or vim.fn.executable("dbus-send") == 1)
        and (vim.fn.has("win32") == 1 or vim.uv.getuid() ~= 0)
    end,
    opts = { update_interval = 3000, fallback = "dark" },
  },
  {
    "folke/which-key.nvim", event = "VeryLazy",
    opts = {
      preset = "helix", delay = 175,
      win = { border = "rounded", padding = { 1, 2 }, title = true },
      show_help = true, show_keys = true,
      sort = {
        "local", "order", function(item)
          return ({ h = 0, H = 1, ["?"] = 2, r = 3 })[item.key] or 4
        end,
        "group", "alphanum", "mod",
      },
      spec = {
        { "<leader>w", group = t("Windows · n/e/i/o", "窗口 · n/e/i/o") },
        { "<leader>g", group = "Git" },
        { "<leader>t", group = t("Tests & preferences", "测试与偏好") },
        { "<leader>D", group = t("Debug", "调试") },
        { "<leader>e", desc = t("Find files", "查找文件") },
        { "<leader>/", desc = t("Search project", "搜索项目") },
        { "<leader>y", desc = t("Yazi file manager", "Yazi 文件管理器") },
        { "<leader>c", desc = t("Comment", "注释") },
        { "<leader>A", group = t("AI assistant", "AI 助手") },
        { "<leader>s", desc = t("Run nearest test", "运行最近的测试") },
      },
    },
    keys = {
      { "<F1>", function() require("which-key").show { keys = "<leader>" } end,
        desc = t("Show Neovim shortcut menu", "显示 Neovim 快捷键菜单") },
      { "<leader>H", function() require("telescope.builtin").commands() end,
        desc = t("Search commands", "搜索命令") },
      { "<leader>h", function() require("telescope.builtin").keymaps { prompt_title = t("Neovim Keymaps", "Neovim 快捷键") } end,
        desc = t("Search shortcuts", "搜索快捷键") },
    },
  },
}
