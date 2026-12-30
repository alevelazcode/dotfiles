---@type LangSpec
return {
  parsers = { "html" },
  servers = { "html", "emmet_language_server" },
  tools = { "html-lsp", "emmet-language-server" },
  formatters = { html = require("util.format").web },
}
