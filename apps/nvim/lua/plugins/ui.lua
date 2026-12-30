-- Visual enhancements

-- Ordered list: indent levels cycle through these colors
local rainbow = {
  { "RainbowRed", "#ff6e5e" },
  { "RainbowYellow", "#f1ff5e" },
  { "RainbowBlue", "#5ea1ff" },
  { "RainbowOrange", "#ffbd5e" },
  { "RainbowGreen", "#5eff6c" },
  { "RainbowViolet", "#bd5eff" },
  { "RainbowCyan", "#5ef1ff" },
}

return {
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>a", group = "ai (claude/codex)" },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code/conflict" },
        { "<leader>d", group = "debug" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "hunk/harpoon" },
        { "<leader>s", group = "split/search" },
        { "<leader>t", group = "toggle/todo" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "gs", group = "surround", mode = { "n", "x" } },
      },
    },
  },

  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      git = { enable = true },
      renderer = {
        highlight_git = "name",
        icons = { show = { git = true } },
      },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    opts = {
      indent = {
        highlight = vim.tbl_map(function(color)
          return color[1]
        end, rainbow),
      },
      scope = { highlight = "IblScope", show_start = true, show_end = false },
      exclude = { filetypes = { "help", "dashboard", "NvimTree", "lazy", "mason" } },
    },
    config = function(_, opts)
      local hooks = require "ibl.hooks"
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        for _, color in ipairs(rainbow) do
          vim.api.nvim_set_hl(0, color[1], { fg = color[2] })
        end
      end)
      require("ibl").setup(opts)
    end,
  },

  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "User FilePost",
    init = function()
      -- Unset keys fall back to plugin defaults
      vim.g.rainbow_delimiters = {
        strategy = { vim = "rainbow-delimiters.strategy.local" },
        query = { lua = "rainbow-blocks" },
      }
    end,
  },

  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    opts = {
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
    },
  },

  {
    "rcarriga/nvim-notify",
    opts = {
      background_colour = function()
        local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
        return bg and string.format("#%06x", bg) or "#000000"
      end,
    },
  },

  {
    "kevinhwang91/nvim-bqf",
    ft = "qf",
    opts = {
      auto_resize_height = true,
      preview = {
        win_height = 12,
        win_vheight = 12,
        delay_syntax = 80,
        border = "rounded",
      },
    },
  },
}
