---@type LangSpec
return {
  parsers = { "go", "gomod", "gosum", "gowork", "gotmpl" },
  servers = { "gopls" },
  tools = { "gopls", "goimports", "gofumpt", "delve" },
  formatters = { go = { "goimports", "gofumpt" } },
  dap = function(dap)
    dap.adapters.delve = {
      type = "server",
      port = "${port}",
      executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
    }
    dap.configurations.go = {
      { type = "delve", name = "Debug file", request = "launch", program = "${file}" },
      { type = "delve", name = "Debug package", request = "launch", program = "${fileDirname}" },
      { type = "delve", name = "Debug test", request = "launch", mode = "test", program = "${file}" },
    }
  end,
}
