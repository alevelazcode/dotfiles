-- CSS / SCSS / Tailwind v4. Color swatches come from the built-in vim.lsp.document_color.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "css", "scss" },
  servers = { "cssls", "css_variables", "tailwindcss" },
  formatters = { css = web, scss = web, less = web },
}
