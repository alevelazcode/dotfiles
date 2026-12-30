-- JSON with SchemaStore catalogs (package.json, tsconfig, biome, composer, ...).
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "json", "json5" },
  servers = { "jsonls" },
  tools = { "json-lsp" },
  formatters = { json = web, jsonc = web },
  plugins = { { "b0o/SchemaStore.nvim", version = false } },
}
