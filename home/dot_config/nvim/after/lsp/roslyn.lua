-- Roslyn's Razor layer sends some diagnostics with range = null (e.g. RZ10011), which makes
-- vim.diagnostic throw on every refresh. Drop those before they reach it.
local function ranged(items)
  return vim.tbl_filter(function(d)
    return type(d.range) == "table"
  end, items or {})
end

---@type vim.lsp.Config
return {
  handlers = {
    ["textDocument/diagnostic"] = function(err, result, ctx)
      if result and result.items then
        result.items = ranged(result.items)
      end
      return vim.lsp.diagnostic.on_diagnostic(err, result, ctx)
    end,
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result then
        result.diagnostics = ranged(result.diagnostics)
      end
      return vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
}
