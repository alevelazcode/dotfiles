-- JavaScript / TypeScript / React / React Native / Hono / Next.
-- ts_ls serves TypeScript <= 6, the project's native `tsc --lsp` serves TypeScript >= 7
-- (after/lsp/ts_ls.lua, after/lsp/tsc.lua). ESLint, oxlint and Biome only attach where
-- the project configures them.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "javascript", "typescript", "tsx", "jsdoc", "styled" },
  servers = { "ts_ls", "tsc", "eslint", "oxlint", "biome" },
  formatters = {
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
  },
  dap = function(dap)
    -- vscode-js-debug's DAP server (mise github tool); resolved when a session starts
    local function adapter(cb)
      local dir = require("util.tools").where("github:microsoft/vscode-js-debug")
      if dir then
        cb({
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = { command = "node", args = { dir .. "/src/dapDebugServer.js", "${port}" } },
        })
      end
    end
    for _, name in ipairs({ "pwa-node", "pwa-chrome" }) do
      dap.adapters[name] = adapter
    end
    local configs = {
      { type = "pwa-node", request = "launch", name = "Launch file", program = "${file}", cwd = "${workspaceFolder}" },
      {
        type = "pwa-node",
        request = "attach",
        name = "Attach to process",
        processId = require("dap.utils").pick_process,
        cwd = "${workspaceFolder}",
      },
      {
        type = "pwa-chrome",
        request = "launch",
        name = "Launch Chrome (localhost:3000)",
        url = "http://localhost:3000",
        webRoot = "${workspaceFolder}",
      },
    }
    for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
      dap.configurations[ft] = configs
    end
  end,
}
