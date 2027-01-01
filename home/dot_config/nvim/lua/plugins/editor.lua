-- Editing and navigation.
return {
  -- jk / kj leave insert mode without the usual mapping delay (Zed: jk, kj)
  {
    "max397574/better-escape.nvim",
    event = "InsertEnter",
    opts = { default_mappings = false, mappings = { i = { j = { k = "<Esc>" }, k = { j = "<Esc>" } } } },
  },

  -- Sneak-style motions (Zed: s / S)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = { modes = { search = { enabled = false } } },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter search",
      },
    },
  },

  -- Text objects; its an/in "next" variants are disabled so the built-in incremental
  -- selection (an / in, Neovim 0.12+) keeps those keys
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter-textobjects" },
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        mappings = { around_next = "", inside_next = "", around_last = "", inside_last = "" },
        custom_textobjects = {
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
          o = ai.gen_spec.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
        },
      }
    end,
  },

  {
    "nvim-mini/mini.surround",
    keys = { { "gs", mode = { "n", "x" } } },
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },

  -- Auto-pairs + rainbow brackets + matchparen in one (Zed: autoclosed brackets,
  -- colorize_brackets). v0.6+ needs blink.lib and a prebuilt native parser; the
  -- built-in matchparen is disabled in config/lazy.lua so brackets aren't drawn twice.
  {
    "saghen/blink.pairs",
    version = "*",
    dependencies = { "saghen/blink.lib" },
    build = function()
      require("blink.pairs").download():pwait(60000)
    end,
    event = { "InsertEnter", "BufReadPost" },
    opts = {},
  },

  { "windwp/nvim-ts-autotag", event = { "BufReadPost", "BufNewFile" }, opts = {} },
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },

  {
    "gbprod/yanky.nvim",
    event = "VeryLazy",
    -- Yank/put flashes come from the built-in vim.hl.hl_op() (config/autocmds.lua)
    opts = { highlight = { on_yank = false, on_put = false } },
    keys = {
      { "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank" },
      { "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Put after" },
      { "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Put before" },
      { "]y", "<Plug>(YankyCycleForward)", desc = "Cycle yank history forward" },
      { "[y", "<Plug>(YankyCycleBackward)", desc = "Cycle yank history backward" },
      { "<leader>yh", "<cmd>YankyRingHistory<cr>", desc = "Yank history" },
    },
  },

  -- Autosave 1s after the last change (Zed autosave.after_delay; the plugin's default
  -- debounce); skips formatting (plugins/format.lua) so text never jumps while typing
  {
    "okuuva/auto-save.nvim",
    event = { "InsertLeave", "TextChanged" },
    opts = {
      condition = function(buf)
        return vim.bo[buf].buftype == "" and vim.bo[buf].modifiable and vim.api.nvim_buf_get_name(buf) ~= ""
      end,
    },
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
    keys = {
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next TODO",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Previous TODO",
      },
      {
        "<leader>sT",
        function()
          Snacks.picker.todo_comments()
        end,
        desc = "TODOs",
      },
    },
  },

  -- Project-wide search & replace (Zed project search)
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    opts = {},
    keys = {
      {
        "<leader>sR",
        function()
          require("grug-far").open()
        end,
        mode = { "n", "x" },
        desc = "Search & replace",
      },
    },
  },

  -- Edit directories as buffers (bulk rename/move)
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    opts = {
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      view_options = { show_hidden = true },
      -- keep the global <C-h>/<C-l> window moves; no external opener (gx) from oil
      keymaps = { ["<C-h>"] = false, ["<C-l>"] = false, ["gx"] = false },
    },
    keys = { { "-", "<cmd>Oil<cr>", desc = "Edit parent directory" } },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = { focus = true },
    keys = {
      { "<leader>ld", "<cmd>Trouble diagnostics toggle<cr>", desc = "Project diagnostics" },
      { "<leader>xx", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
      { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location list" },
    },
  },

  -- Per-directory sessions, offered on the dashboard
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore last session",
      },
    },
  },
}
