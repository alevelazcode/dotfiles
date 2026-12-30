-- Markdown: marksman (links/headings), Vale prose lint where the project has a .vale.ini
-- (styles come from the project's `vale sync`).
---@type LangSpec
return {
  parsers = { "markdown", "markdown_inline" },
  servers = { "marksman" },
  tools = { "marksman", "vale" },
  formatters = { markdown = require("util.format").web },
  linters = { markdown = { "vale" } },
  lint_markers = { vale = { ".vale.ini", "_vale.ini" } },
  plugins = {
    {
      "MeanderingProgrammer/render-markdown.nvim",
      ft = { "markdown" },
      opts = { completions = { blink = { enabled = true } } },
    },
  },
}
