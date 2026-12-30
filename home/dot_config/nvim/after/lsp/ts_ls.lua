-- TypeScript <= 6 (TS 7 removed tsserver.js; those projects use after/lsp/tsc.lua).
-- Also hosts @vue/typescript-plugin so vue_ls can forward TypeScript requests (hybrid mode).
local root = require("util.root")

local vue_plugin = vim.fn.stdpath("data")
  .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

---@type vim.lsp.Config
return {
  init_options = {
    hostInfo = "neovim",
    plugins = {
      { name = "@vue/typescript-plugin", location = vue_plugin, languages = { "vue" } },
    },
  },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  settings = {
    typescript = {
      inlayHints = {
        includeInlayParameterNameHints = "literals",
        includeInlayFunctionLikeReturnTypeHints = true,
        includeInlayEnumMemberValueHints = true,
      },
    },
  },
  root_dir = function(bufnr, on_dir)
    local dir = root.js(bufnr)
    if root.typescript_major(dir) < 7 then
      on_dir(dir)
    end
  end,
}
