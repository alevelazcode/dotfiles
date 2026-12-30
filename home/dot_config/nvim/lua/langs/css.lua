-- CSS / SCSS / Tailwind v4. Color swatches come from the built-in vim.lsp.document_color.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "css", "scss" },
  servers = { "cssls", "css_variables", "tailwindcss" },
  tools = { "css-lsp", "css-variables-language-server", "tailwindcss-language-server" },
  formatters = { css = web, scss = web, less = web },
}
