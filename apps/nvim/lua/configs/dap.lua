-- Debug adapters are installed by :MasonInstallAll (chadrc.lua) and resolved from
-- Mason's bin dir, which NvChad prepends to PATH.
local dap = require "dap"

-- Signs & highlights
local signs = {
  DapBreakpoint = { text = "●", fg = "#ff6e5e" },
  DapBreakpointCondition = { text = "●", fg = "#f1ff5e" },
  DapLogPoint = { text = "◆", fg = "#5ea1ff" },
  DapStopped = { text = "▶", fg = "#5eff6c", bg = "#1e2124", linehl = true },
  DapBreakpointRejected = { text = "○", fg = "#7b8496" },
}

for name, sign in pairs(signs) do
  vim.api.nvim_set_hl(0, name, { fg = sign.fg, bg = sign.bg })
  vim.fn.sign_define(name, {
    text = sign.text,
    texthl = name,
    linehl = sign.linehl and name or "",
    numhl = sign.linehl and name or "",
  })
end

-- Go (delve)
dap.adapters.delve = {
  type = "server",
  port = "${port}",
  executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
}
dap.configurations.go = {
  { type = "delve", name = "Debug", request = "launch", program = "${file}" },
  { type = "delve", name = "Debug Package", request = "launch", program = "${fileDirname}" },
  { type = "delve", name = "Debug test", request = "launch", mode = "test", program = "${file}" },
  {
    type = "delve",
    name = "Debug test (go.mod)",
    request = "launch",
    mode = "test",
    program = "./${relativeFileDirname}",
  },
}

-- Python (debugpy)
local function python_path()
  local venv = vim.env.VIRTUAL_ENV
  return venv and venv .. "/bin/python" or "python3"
end

dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
dap.configurations.python = {
  { type = "python", request = "launch", name = "Launch file", program = "${file}", pythonPath = python_path },
  {
    type = "python",
    request = "launch",
    name = "Launch file with args",
    program = "${file}",
    args = function()
      return require("dap.utils").splitstr(vim.fn.input "Arguments: ")
    end,
    pythonPath = python_path,
  },
}

-- JavaScript / TypeScript (js-debug)
dap.adapters["pwa-node"] = {
  type = "server",
  host = "localhost",
  port = "${port}",
  executable = { command = "js-debug-adapter", args = { "${port}" } },
}
dap.configurations.javascript = {
  { type = "pwa-node", request = "launch", name = "Launch file", program = "${file}", cwd = "${workspaceFolder}" },
}
dap.configurations.typescript = dap.configurations.javascript

-- Rust (codelldb)
dap.adapters.codelldb = {
  type = "server",
  port = "${port}",
  executable = { command = "codelldb", args = { "--port", "${port}" } },
}
dap.configurations.rust = {
  {
    name = "Launch",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  },
}
