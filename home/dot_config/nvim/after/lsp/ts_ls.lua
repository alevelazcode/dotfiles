-- TypeScript <= 6 (TS 7 removed tsserver.js; those projects use after/lsp/tsc.lua).
-- Also hosts @vue/typescript-plugin so vue_ls can forward TypeScript requests (hybrid mode).
local root = require("util.root")

-- tsserver reads typescript.* for TS and javascript.* for JS/JSX
local inlay_hints = {
  includeInlayParameterNameHints = "literals",
  includeInlayFunctionLikeReturnTypeHints = true,
  includeInlayEnumMemberValueHints = true,
}

---@type vim.lsp.Config
return {
  init_options = { hostInfo = "neovim" },
  -- Resolved when the server starts (not at startup), from mise tools:
  --  * fallbackPath: tsserver for projects without node_modules/typescript (the project's
  --    own TypeScript always wins); npm:typescript is pinned to 6 in mise/conf.d/editor.toml
  --  * the Vue plugin that ships inside @vue/language-server
  before_init = function(params)
    local tools = require("util.tools")
    local ts = tools.where("npm:typescript")
    if ts then
      params.initializationOptions.tsserver = { fallbackPath = ts .. "/node_modules/typescript/lib/tsserver.js" }
    end
    local vue = tools.where("npm:@vue/language-server")
    if vue then
      params.initializationOptions.plugins = {
        {
          name = "@vue/typescript-plugin",
          location = vue .. "/node_modules/@vue/language-server",
          languages = { "vue" },
        },
      }
    end
  end,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  settings = { typescript = { inlayHints = inlay_hints }, javascript = { inlayHints = inlay_hints } },
  -- TypeScript 7 projects go to tsc.lua, once node_modules/.bin/tsc exists; until `install`
  -- runs, ts_ls (with the fallback tsserver) keeps the project served
  root_dir = function(bufnr, on_dir)
    local dir = root.js(bufnr)
    if root.typescript_major(dir) < 7 or not vim.uv.fs_stat(vim.fs.joinpath(dir, "node_modules/.bin/tsc")) then
      on_dir(dir)
    end
  end,
}
