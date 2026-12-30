-- Ruff handles lint, fixes and import sorting; hover stays with the type checker.
---@type vim.lsp.Config
return {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
