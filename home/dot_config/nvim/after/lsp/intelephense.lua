-- Formatting belongs to the project's Laravel Pint (conform), not intelephense.
---@type vim.lsp.Config
return {
  settings = {
    intelephense = {
      format = { enable = false },
      files = { maxSize = 5000000 },
    },
  },
}
