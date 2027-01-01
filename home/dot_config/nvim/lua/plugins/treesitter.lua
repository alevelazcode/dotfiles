-- nvim-treesitter `main`: only parser installation; highlighting, indent and folds use
-- Neovim's own treesitter API. Parsers come from lua/langs/*.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      -- Native Windows has no cc: `tree-sitter build` compiles parsers with zig (winget zig.zig).
      -- The CLI targets windows-msvc, which zig can't link without MSVC, hence the gnu target;
      -- it also defines NDEBUG there, which scanners like tree-sitter-just refuse (-UNDEBUG).
      if vim.fn.has("win32") == 1 and not vim.env.CC and vim.fn.executable("zig") == 1 then
        vim.env.CC = "zig cc"
        vim.env.CFLAGS = "-target x86_64-windows-gnu -UNDEBUG"
      end
      local parsers = require("util.langs").list("parsers")
      require("nvim-treesitter").install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(ev)
          if not pcall(vim.treesitter.start, ev.buf) then
            return
          end
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main", lazy = true },

  -- Sticky scroll (Zed sticky_scroll)
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { max_lines = 3, multiline_threshold = 1 },
    keys = {
      {
        "[x",
        function()
          require("treesitter-context").go_to_context(vim.v.count1)
        end,
        desc = "Go to context",
      },
    },
  },
}
