-- Hybrid mode: ts_ls handles TypeScript inside .vue files via @vue/typescript-plugin,
-- vue_ls (v3+) forwards its tsserver requests to this client.
-- Projects on TypeScript >= 7 are served by `tsc` instead (see configs/typescript.lua).
local ts = require "configs.typescript"

local vue_language_server = vim.fn.stdpath "data"
  .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

---@type vim.lsp.Config
return {
  init_options = {
    hostInfo = "neovim",
    plugins = {
      { name = "@vue/typescript-plugin", location = vue_language_server, languages = { "vue" } },
    },
  },
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
  },
  root_dir = function(bufnr, on_dir)
    local root = ts.root(bufnr)
    if ts.major(root) < 7 then
      on_dir(root)
    end
  end,
}
