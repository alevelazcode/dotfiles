-- PHP (Laravel). Formatting is done by the project's Laravel Pint through conform,
-- so intelephense's own formatter is disabled to avoid a conflicting style.
---@type vim.lsp.Config
return {
  settings = {
    intelephense = {
      format = { enable = false },
      files = { maxSize = 5000000 },
    },
  },
}
