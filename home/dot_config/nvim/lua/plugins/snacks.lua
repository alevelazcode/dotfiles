-- snacks.nvim: picker, explorer (right dock like Zed), dashboard, terminal, lazygit,
-- notifications, indent guides, statuscolumn, toggles. One plugin instead of ~10.
local function pick(source, opts)
  return function()
    Snacks.picker[source](opts)
  end
end

return {
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      notifier = { enabled = true, style = "compact" },
      input = { enabled = true },
      words = { enabled = true },
      scope = { enabled = true },
      statuscolumn = { enabled = true, folds = { open = true, git_hl = true } },
      -- Zed: fixed-color guides, the active scope highlighted
      indent = {
        enabled = true,
        indent = { char = "│", hl = "SnacksIndent" },
        scope = { char = "│", hl = "SnacksIndentScope" },
        animate = { enabled = false },
      },
      -- Needs the kitty graphics protocol: Ghostty (macOS) yes, Windows Terminal no
      image = { enabled = vim.env.TERM_PROGRAM == "ghostty" },
      terminal = { win = { position = "bottom", height = 0.3 } },
      lazygit = { configure = true },
      explorer = { replace_netrw = true },
      picker = {
        layout = { preset = "default", layout = { width = 0.9, height = 0.9 } },
        sources = {
          explorer = {
            layout = { layout = { position = "right", width = 36 }, preview = false },
            hidden = true,
            ignored = true,
            exclude = { "node_modules", ".git", ".venv", "__pycache__", "bin", "obj" },
            -- `o` opens the file here; the default ("explorer_open") hands it to the OS,
            -- which on WSL launches Windows Explorer
            win = { list = { keys = { ["o"] = "confirm" } } },
          },
          files = { hidden = true },
          grep = { hidden = true },
        },
      },
      dashboard = {
        preset = {
          keys = {
            { icon = "\u{f002} ", key = "f", desc = "Find file", action = ":lua Snacks.picker.smart()" },
            { icon = "\u{f422} ", key = "g", desc = "Search text", action = ":lua Snacks.picker.grep()" },
            { icon = "\u{f1da} ", key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
            { icon = "\u{f07c} ", key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
            { icon = "\u{e35a} ", key = "s", desc = "Restore session", section = "session" },
            { icon = "󰒲 ", key = "l", desc = "Plugins", action = ":Lazy" },
            { icon = "\u{f426} ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
    },
    keys = {
      -- Zed: space f / space e / space r / space t / space c / space q
      { "<leader>f", pick("smart"), desc = "Find file" },
      {
        "<leader>e",
        function()
          Snacks.explorer()
        end,
        desc = "Explorer",
      },
      { "<leader>r", pick("commands"), desc = "Command palette" },
      {
        "<leader>t",
        function()
          Snacks.terminal()
        end,
        desc = "Terminal",
      },
      -- From inside the terminal (<leader> would be typed text there); WT sends <C-/> as <C-_>
      {
        "<C-/>",
        function()
          Snacks.terminal()
        end,
        mode = { "n", "t" },
        desc = "Toggle terminal",
      },
      {
        "<C-_>",
        function()
          Snacks.terminal()
        end,
        mode = { "n", "t" },
        desc = "which_key_ignore",
      },
      {
        "<leader>c",
        function()
          require("util.buffers").close()
        end,
        desc = "Close buffer",
      },
      { "<leader><space>", pick("buffers"), desc = "Buffers" },
      { "<leader>op", pick("projects"), desc = "Open recent project" },
      -- Search
      { "<leader>st", pick("grep"), desc = "Search in project" },
      { "<leader>sw", pick("grep_word"), mode = { "n", "x" }, desc = "Search word" },
      { "<leader>sb", pick("lines"), desc = "Search in buffer" },
      { "<leader>sh", pick("help"), desc = "Help" },
      { "<leader>sk", pick("keymaps"), desc = "Keymaps" },
      { "<leader>sd", pick("diagnostics"), desc = "Diagnostics" },
      {
        "<leader>sn",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notifications",
      },
      { "<leader>sr", pick("resume"), desc = "Resume last search" },
      { "<leader>sy", pick("registers"), desc = "Registers" },
      -- Git
      {
        "<leader>gg",
        function()
          Snacks.lazygit()
        end,
        desc = "Git panel (lazygit)",
      },
      { "<leader>gb", pick("git_branches"), desc = "Branches" },
      { "<leader>gl", pick("git_log"), desc = "Log" },
      { "<leader>gf", pick("git_log_file"), desc = "File history" },
      { "<leader>gs", pick("git_status"), desc = "Status" },
      {
        "<leader>go",
        function()
          Snacks.gitbrowse()
        end,
        mode = { "n", "x" },
        desc = "Open in browser",
      },
      -- References under cursor (snacks.words)
      {
        "]]",
        function()
          Snacks.words.jump(vim.v.count1)
        end,
        mode = { "n", "t" },
        desc = "Next reference",
      },
      {
        "[[",
        function()
          Snacks.words.jump(-vim.v.count1)
        end,
        mode = { "n", "t" },
        desc = "Previous reference",
      },
      {
        "<leader>z",
        function()
          Snacks.zen()
        end,
        desc = "Zen mode",
      },
    },
    config = function(_, opts)
      require("snacks").setup(opts)
      -- <leader>u* toggles (shown with their state in which-key)
      Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
      Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
      Snacks.toggle.option("relativenumber", { name = "Relative numbers" }):map("<leader>uL")
      Snacks.toggle.diagnostics():map("<leader>ud")
      Snacks.toggle.inlay_hints():map("<leader>uh")
      Snacks.toggle.indent():map("<leader>ug")
      Snacks.toggle.dim():map("<leader>uD")
      Snacks.toggle.treesitter():map("<leader>uT")
      Snacks.toggle({
        name = "Format on save",
        get = function()
          return vim.g.autoformat
        end,
        set = function(state)
          vim.g.autoformat = state
        end,
      }):map("<leader>uf")
    end,
  },
}
