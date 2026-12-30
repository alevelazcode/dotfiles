-- Debugging (DAP). Adapters/configurations: configs/dap.lua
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
      {
        "rcarriga/nvim-dap-ui",
        dependencies = "nvim-neotest/nvim-nio",
        opts = {
          icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
          layouts = {
            {
              elements = {
                { id = "scopes", size = 0.25 },
                { id = "breakpoints", size = 0.25 },
                { id = "stacks", size = 0.25 },
                { id = "watches", size = 0.25 },
              },
              size = 40,
              position = "left",
            },
            {
              elements = {
                { id = "repl", size = 0.5 },
                { id = "console", size = 0.5 },
              },
              size = 10,
              position = "bottom",
            },
          },
        },
        config = function(_, opts)
          local dapui = require "dapui"
          dapui.setup(opts)

          local open, close =
            function()
              dapui.open()
            end, function()
              dapui.close()
            end
          local listeners = require("dap").listeners
          listeners.after.event_initialized.dapui_config = open
          listeners.before.event_terminated.dapui_config = close
          listeners.before.event_exited.dapui_config = close
        end,
      },
      { "theHamsta/nvim-dap-virtual-text", opts = {} },
    },
    config = function()
      require "configs.dap"
    end,
    keys = {
      { "<leader>db", dap "toggle_breakpoint", desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input "Breakpoint condition: ")
        end,
        desc = "Conditional breakpoint",
      },
      {
        "<leader>dl",
        function()
          require("dap").set_breakpoint(nil, nil, vim.fn.input "Log point message: ")
        end,
        desc = "Log point",
      },
      { "<leader>dc", dap "continue", desc = "Continue" },
      { "<leader>di", dap "step_into", desc = "Step into" },
      { "<leader>do", dap "step_over", desc = "Step over" },
      { "<leader>dO", dap "step_out", desc = "Step out" },
      {
        "<leader>dr",
        function()
          require("dap").repl.toggle()
        end,
        desc = "Toggle REPL",
      },
      { "<leader>dt", dap "terminate", desc = "Terminate" },
      {
        "<leader>du",
        function()
          require("dapui").toggle()
        end,
        desc = "Toggle DAP UI",
      },
      {
        "<leader>de",
        function()
          require("dapui").eval()
        end,
        mode = { "n", "x" },
        desc = "Eval",
      },
      { "<F5>", dap "continue", desc = "Debug: Continue" },
      { "<F10>", dap "step_over", desc = "Debug: Step over" },
      { "<F11>", dap "step_into", desc = "Debug: Step into" },
      { "<F12>", dap "step_out", desc = "Debug: Step out" },
    },
  },
}
