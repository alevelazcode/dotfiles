-- Tests: neotest with the runners used in the projects (Vitest, Jest, pytest, Pest, .NET,
-- Go, Rust). Playwright e2e suites run through their own UI/CLI (no maintained neotest adapter).
return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim", -- required by neotest-golang and neotest-rust
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
      "nvim-neotest/neotest-python",
      "V13Axel/neotest-pest", -- Laravel (apolo-core)
      "nsidorenco/neotest-vstest",
      "fredrikaverpil/neotest-golang", -- `go test`; table tests and subtests
      "rouge8/neotest-rust", -- cargo-nextest (mise); debug through codelldb
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-vitest"),
          require("neotest-jest"),
          require("neotest-python")({ runner = "pytest" }),
          require("neotest-pest"),
          require("neotest-vstest"),
          -- debug nearest through the delve adapter from langs/go.lua (no nvim-dap-go)
          require("neotest-golang")({
            runner = "go",
            dap_mode = "manual",
            dap_manual_config = { type = "delve", name = "Debug test", request = "launch" },
          }),
          require("neotest-rust")({ dap_adapter = "codelldb" }),
        },
        status = { virtual_text = true },
        output = { open_on_run = false },
      })
    end,
    keys = {
      {
        "<leader>Tt",
        function()
          require("neotest").run.run()
        end,
        desc = "Run nearest",
      },
      {
        "<leader>Tf",
        function()
          require("neotest").run.run(vim.fn.expand("%"))
        end,
        desc = "Run file",
      },
      {
        "<leader>Ta",
        function()
          require("neotest").run.run(vim.uv.cwd())
        end,
        desc = "Run all",
      },
      {
        "<leader>Tl",
        function()
          require("neotest").run.run_last()
        end,
        desc = "Run last",
      },
      {
        "<leader>Td",
        function()
          require("neotest").run.run({ strategy = "dap" })
        end,
        desc = "Debug nearest",
      },
      {
        "<leader>Ts",
        function()
          require("neotest").summary.toggle()
        end,
        desc = "Summary",
      },
      {
        "<leader>To",
        function()
          require("neotest").output.open({ enter = true, auto_close = true })
        end,
        desc = "Output",
      },
      {
        "<leader>Tw",
        function()
          require("neotest").watch.toggle(vim.fn.expand("%"))
        end,
        desc = "Watch file",
      },
    },
  },
}
