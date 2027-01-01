-- Native TypeScript 7 server (`tsc --lsp`) for projects on TypeScript >= 7, run from the
-- project's own node_modules so the editor and the build always agree.
-- Inlay hint / code lens settings come from nvim-lspconfig's lsp/tsc.lua.
local root = require("util.root")

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local bin = vim.fs.joinpath((config or {}).root_dir or vim.fn.getcwd(), "node_modules/.bin/tsc")
    return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
  end,
  root_dir = function(bufnr, on_dir)
    local dir = root.js(bufnr)
    -- declared but not installed yet (no node_modules/.bin/tsc): ts_ls.lua takes it
    if root.typescript_major(dir) >= 7 and vim.uv.fs_stat(vim.fs.joinpath(dir, "node_modules/.bin/tsc")) then
      on_dir(dir)
    end
  end,
}
