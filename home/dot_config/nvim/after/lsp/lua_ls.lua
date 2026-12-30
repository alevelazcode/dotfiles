-- Library paths come from lazydev.nvim; only behaviour settings here.
---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      completion = { callSnippet = "Replace" },
      hint = { enable = true, arrayIndex = "Disable" },
      workspace = { checkThirdParty = false },
    },
  },
}
