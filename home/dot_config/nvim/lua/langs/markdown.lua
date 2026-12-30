---@type LangSpec
return {
  parsers = { "markdown", "markdown_inline" },
  servers = { "marksman" },
  tools = { "marksman" },
  formatters = { markdown = require("util.format").web },
  plugins = {
    {
      "MeanderingProgrammer/render-markdown.nvim",
      ft = { "markdown" },
      opts = { completions = { blink = { enabled = true } } },
    },
  },
}
