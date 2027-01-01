-- Debugging: nvim-dap + nvim-dap-view. Adapters/configurations come from lua/langs/*
-- (`dap` field); adapter binaries are mise tools (mise/conf.d/editor.toml).
local function dap(method, ...)
  local args = { ... }
  return function()
    require("dap")[method](unpack(args))
  end
end

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      -- auto_toggle: opens on session start, closes when it ends
      { "igorlfs/nvim-dap-view", opts = { auto_toggle = true, winbar = { controls = { enabled = true } } } },
    },
    config = function()
      local d = require("dap")
      local signs = {
        DapBreakpoint = "●",
        DapBreakpointCondition = "◆",
        DapLogPoint = "◉",
        DapStopped = "▶",
        DapBreakpointRejected = "○",
      }
      for name, text in pairs(signs) do
        vim.fn.sign_define(name, { text = text, texthl = name == "DapStopped" and "DiagnosticOk" or "DiagnosticError" })
      end
      require("util.langs").each("dap", d)
    end,
    keys = {
      { "<leader>db", dap("toggle_breakpoint"), desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Condition: "))
        end,
        desc = "Conditional breakpoint",
      },
      { "<leader>dc", dap("continue"), desc = "Continue / start" },
      { "<leader>di", dap("step_into"), desc = "Step into" },
      { "<leader>do", dap("step_over"), desc = "Step over" },
      { "<leader>dO", dap("step_out"), desc = "Step out" },
      { "<leader>dr", dap("run_last"), desc = "Run last" },
      { "<leader>dt", dap("terminate"), desc = "Terminate" },
      { "<leader>dv", "<cmd>DapViewToggle<cr>", desc = "Debug view" },
      { "<leader>dw", "<cmd>DapViewWatch<cr>", mode = { "n", "x" }, desc = "Watch expression" },
    },
  },
}
