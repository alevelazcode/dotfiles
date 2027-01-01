-- Rust: rust-analyzer (clippy on save), rustfmt and clippy come from rustup (components
-- ensured by .chezmoiscripts/run_onchange_after_20-mise.sh); codelldb for debugging,
-- neotest-rust (cargo-nextest) for tests, crates.nvim for Cargo.toml versions/features.
---@type LangSpec
return {
  parsers = { "rust" },
  servers = { "rust_analyzer" },
  formatters = { rust = { "rustfmt" } },
  plugins = {
    {
      "saecki/crates.nvim",
      event = "BufRead Cargo.toml",
      -- in-process LSP: completion (blink), hover and code actions on Cargo.toml
      opts = { lsp = { enabled = true, completion = true, actions = true, hover = true } },
    },
  },
  dap = function(dap)
    dap.adapters.codelldb = {
      type = "server",
      port = "${port}",
      executable = { command = "codelldb", args = { "--port", "${port}" } },
    }
    dap.configurations.rust = {
      {
        type = "codelldb",
        request = "launch",
        name = "Launch",
        cwd = "${workspaceFolder}",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
        end,
      },
    }
  end,
}
