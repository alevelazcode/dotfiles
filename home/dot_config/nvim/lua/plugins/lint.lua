-- Linters that are not language servers (linters_by_ft from lua/langs/*). A linter with
-- `lint_markers` only runs in projects that configure it (e.g. yamllint needs
-- .yamllint.yaml), so other repos don't get its default rules.
return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    config = function()
      local lint = require("lint")
      local langs, root = require("util.langs"), require("util.root")
      lint.linters_by_ft = langs.map("linters")
      local markers = langs.map("lint_markers")

      ---@param buf integer
      local function linters_for(buf)
        local names = {}
        for _, ft in ipairs(vim.split(vim.bo[buf].filetype, ".", { plain = true })) do
          for _, name in ipairs(lint.linters_by_ft[ft] or {}) do
            if not markers[name] or root.has(buf, markers[name]) then
              table.insert(names, name)
            end
          end
        end
        return names
      end

      ---@param buf integer
      local function run(buf)
        local names = linters_for(buf)
        if #names > 0 then
          vim.api.nvim_buf_call(buf, function()
            lint.try_lint(names)
          end)
        end
      end

      -- FileType, not BufReadPost: the BufReadPost that lazy-loads this plugin runs before
      -- filetype detection, so the first buffer would have no filetype (and no linters) yet
      vim.api.nvim_create_autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
        callback = function(ev)
          run(ev.buf)
        end,
      })
    end,
  },
}
