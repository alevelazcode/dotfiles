-- Ruff: lint, import sorting and fixes. Pyright keeps hover/types (Ruff docs recommend
-- disabling Ruff's hover when paired with Pyright).
---@type vim.lsp.Config
return {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
