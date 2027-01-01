-- Format on save: ESLint fixes (where attached), then conform (formatters per filetype
-- from lua/langs/*). Skipped while auto-save writes, so only an explicit save reformats.
return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>lf",
        function()
          require("conform").format({ async = true })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
    },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
      vim.api.nvim_create_autocmd("User", {
        pattern = { "AutoSaveWritePre", "AutoSaveWritePost" },
        -- the saved buffer travels in data (a User event's ev.buf is just the current one)
        callback = function(ev)
          local buf = ev.data and ev.data.saved_buffer
          if buf and vim.api.nvim_buf_is_valid(buf) then
            vim.b[buf].autosaving = ev.match == "AutoSaveWritePre"
          end
        end,
      })
    end,
    opts = function()
      local formatters = require("util.langs").map("formatters")
      local fmt = require("util.format")
      return {
        default_format_opts = { lsp_format = "fallback" },
        formatters_by_ft = formatters,
        formatters = {
          prettierd = { cwd = fmt.prettier_root, require_cwd = true },
          prettier = { cwd = fmt.prettier_root, require_cwd = true },
          ["biome-check"] = { require_cwd = true },
          oxfmt = { require_cwd = true },
          sql_formatter = { prepend_args = { "-l", "postgresql" } },
        },
        format_on_save = function(buf)
          if not vim.g.autoformat or vim.b[buf].autosaving then
            return nil
          end
          fmt.eslint_fix(buf)
          return { timeout_ms = 1500 }
        end,
      }
    end,
  },
}
