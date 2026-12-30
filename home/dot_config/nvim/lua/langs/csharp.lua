-- C# / .NET through Roslyn (roslyn.nvim handles solutions, source generators, Razor).
-- The server needs a .NET 10+ SDK on PATH; it still loads net6.0 projects.
---@type LangSpec
return {
  parsers = { "c_sharp", "razor" },
  tools = { "roslyn-language-server", "csharpier", "netcoredbg" },
  formatters = { cs = { "csharpier" } },
  plugins = {
    {
      "seblyng/roslyn.nvim",
      ft = { "cs", "razor" },
      opts = { filewatching = "roslyn" },
    },
  },
  dap = function(dap)
    dap.adapters.coreclr = { type = "executable", command = "netcoredbg", args = { "--interpreter=vscode" } }
    dap.configurations.cs = {
      {
        type = "coreclr", request = "launch", name = "Launch DLL",
        program = function()
          return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
        end,
      },
      { type = "coreclr", request = "attach", name = "Attach to process", processId = require("dap.utils").pick_process },
    }
  end,
}
