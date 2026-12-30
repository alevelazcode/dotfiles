-- Rust: rust-analyzer and rustfmt come from rustup (`rustup component add rust-analyzer`).
---@type LangSpec
return {
  parsers = { "rust" },
  servers = { "rust_analyzer" },
  tools = { "codelldb" },
  formatters = { rust = { "rustfmt" } },
  dap = function(dap)
    dap.adapters.codelldb = {
      type = "server",
      port = "${port}",
      executable = { command = "codelldb", args = { "--port", "${port}" } },
    }
    dap.configurations.rust = {
      {
        type = "codelldb", request = "launch", name = "Launch", cwd = "${workspaceFolder}",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
        end,
      },
    }
  end,
}
