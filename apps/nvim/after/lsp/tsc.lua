-- Native TypeScript 7 language server (`tsc --lsp`), only for projects on TypeScript >= 7.
-- Uses the project's own binary (node_modules/.bin/tsc), so its version always matches.
-- Settings (inlay hints, code lens) come from nvim-lspconfig's lsp/tsc.lua.
local ts = require "configs.typescript"

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local root = (config or {}).root_dir or vim.fn.getcwd()
    local bin = vim.fs.joinpath(root, "node_modules/.bin/tsc")
    if vim.fn.executable(bin) ~= 1 then
      bin = "tsc"
    end
    return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
  end,
  root_dir = function(bufnr, on_dir)
    local root = ts.root(bufnr)
    if ts.major(root) >= 7 then
      on_dir(root)
    end
  end,
}
