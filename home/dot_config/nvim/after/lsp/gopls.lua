---@type vim.lsp.Config
return {
  settings = {
    gopls = {
      staticcheck = true,
      usePlaceholders = true,
      semanticTokens = true,
      analyses = { unusedparams = true, unusedwrite = true },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
    },
  },
}
