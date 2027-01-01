-- Go: gopls (staticcheck analyses), goimports + gofumpt, golangci-lint where the project
-- configures it, delve for debugging, neotest-golang for tests (plugins/test.lua).
---@type LangSpec
return {
  parsers = { "go", "gomod", "gosum", "gowork", "gotmpl" },
  servers = { "gopls" },
  formatters = { go = { "goimports", "gofumpt" } },
  linters = { go = { "golangcilint" } },
  lint_markers = {
    golangcilint = { ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" },
  },
  -- Go templates (Helm-free): highlighted by the gotmpl parser, served by gopls
  filetypes = { extension = { gotmpl = "gotmpl", gohtml = "gotmpl" } },
  dap = function(dap)
    dap.adapters.delve = {
      type = "server",
      port = "${port}",
      executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
    }
    dap.configurations.go = {
      { type = "delve", name = "Debug file", request = "launch", program = "${file}" },
      { type = "delve", name = "Debug package", request = "launch", program = "${fileDirname}" },
      { type = "delve", name = "Debug test", request = "launch", mode = "test", program = "${fileDirname}" },
    }
  end,
}
