-- Statusline, tabline, icons, keymap hints, panels (outline, minimap), inactive dimming.
return {
  {
    "nvim-mini/mini.icons",
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "nordic",
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { { "filename", path = 1 }, "diagnostics" },
        lualine_x = {
          {
            function()
              return "\u{f085} "
                .. table.concat(
                  vim.tbl_map(function(c)
                    return c.name
                  end, vim.lsp.get_clients({ bufnr = 0 })),
                  " "
                )
            end,
            cond = function()
              return #vim.lsp.get_clients({ bufnr = 0 }) > 0
            end,
          },
          "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      extensions = { "lazy", "trouble", "quickfix", "man" },
    },
  },

  -- Tab bar with file icons (Zed tab_bar); <leader>1..8 jumps to the n-th tab
  {
    "nvim-mini/mini.tabline",
    event = "VeryLazy",
    opts = { show_icons = true, tabpage_section = "right" },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>a", group = "ai" },
        { "<leader>b", group = "buffers" },
        { "<leader>d", group = "debug" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "hunks", mode = { "n", "x" } },
        { "<leader>l", group = "lsp" },
        { "<leader>o", group = "open" },
        { "<leader>s", group = "search/split" },
        { "<leader>T", group = "test" },
        { "<leader>u", group = "toggle" },
        { "<leader>v", group = "split" },
        { "<leader>x", group = "diagnostics" },
        { "<leader>y", group = "yank" },
        { "gs", group = "surround" },
        { "[", group = "previous" },
        { "]", group = "next" },
      },
    },
  },

  -- Outline / symbols panel on the right (Zed outline_panel)
  {
    "stevearc/aerial.nvim",
    event = "LspAttach",
    cmd = "AerialToggle",
    opts = {
      backends = { "lsp", "treesitter", "markdown" },
      layout = { default_direction = "right", min_width = 30 },
      show_guides = false,
      filter_kind = false,
      -- Symbol jumps only in buffers aerial attached to; {/} stay paragraph motions elsewhere
      on_attach = function(bufnr)
        vim.keymap.set("n", "{", "<cmd>AerialPrev<cr>", { buffer = bufnr, desc = "Previous symbol" })
        vim.keymap.set("n", "}", "<cmd>AerialNext<cr>", { buffer = bufnr, desc = "Next symbol" })
      end,
    },
    keys = {
      { "<leader>os", "<cmd>AerialToggle! right<cr>", desc = "Outline" },
    },
  },

  -- Minimap always visible at the right edge of each code window (Zed minimap: always)
  {
    "Isrothy/neominimap.nvim",
    lazy = false,
    init = function()
      vim.g.neominimap = {
        auto_enable = true,
        layout = "float",
        float = { minimap_width = 14, window_border = "none" },
        exclude_filetypes = { "help", "snacks_dashboard", "snacks_picker_list", "lazygit", "aerial", "dap-view" },
        git = { enabled = true },
        diagnostic = { enabled = true, severity = vim.diagnostic.severity.WARN },
        search = { enabled = true },
      }
    end,
    keys = {
      { "<leader>um", "<cmd>Neominimap Toggle<cr>", desc = "Toggle minimap" },
    },
  },

  -- Fade inactive windows (Zed: inactive_opacity 0.5)
  {
    "TaDaa/vimade",
    event = "VeryLazy",
    opts = {
      recipe = { "default", { animate = false } },
      fadelevel = 0.5,
      ncmode = "windows",
      blocklist = { floats = { win_type = "popup" } },
    },
  },
}
