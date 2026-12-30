-- SchemaStore catalog through SchemaStore.nvim (yamlls' own store fetch is disabled to avoid duplicates).
---@type vim.lsp.Config
return {
  before_init = function(_, config)
    config.settings.yaml.schemas = require("schemastore").yaml.schemas()
  end,
  settings = {
    redhat = { telemetry = { enabled = false } },
    yaml = {
      keyOrdering = false,
      validate = true,
      schemaStore = { enable = false, url = "" },
    },
  },
}
