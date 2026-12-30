-- JavaScript / TypeScript / React / React Native / Hono / Next.
-- ts_ls serves TypeScript <= 6, the project's native `tsc --lsp` serves TypeScript >= 7
-- (after/lsp/ts_ls.lua, after/lsp/tsc.lua). ESLint, oxlint and Biome only attach where
-- the project configures them.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "javascript", "typescript", "tsx", "jsdoc", "styled" },
  servers = { "ts_ls", "tsc", "eslint", "oxlint", "biome" },
  tools = { "typescript-language-server", "eslint-lsp", "oxlint", "biome", "prettierd", "oxfmt", "js-debug-adapter" },
  formatters = {
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
  },
  dap = function(dap)
    for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
      dap.adapters[adapter] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = { command = "js-debug-adapter", args = { "${port}" } },
      }
    end
    local configs = {
      { type = "pwa-node", request = "launch", name = "Launch file", program = "${file}", cwd = "${workspaceFolder}" },
      { type = "pwa-node", request = "attach", name = "Attach to process", processId = require("dap.utils").pick_process, cwd = "${workspaceFolder}" },
      { type = "pwa-chrome", request = "launch", name = "Launch Chrome (localhost:3000)", url = "http://localhost:3000", webRoot = "${workspaceFolder}" },
    }
    for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
      dap.configurations[ft] = configs
    end
  end,
}
