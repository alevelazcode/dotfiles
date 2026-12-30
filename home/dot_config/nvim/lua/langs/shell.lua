-- Shell scripts and justfiles. `.env` files keep filetype `env` (no shell LSP attaches)
-- but are highlighted with the bash parser.
local shfmt = { "shfmt" }

---@type LangSpec
return {
  parsers = { "bash", "just" },
  servers = { "bashls", "just" },
  tools = { "bash-language-server", "shellcheck", "shfmt", "just-lsp" },
  formatters = { sh = shfmt, bash = shfmt, just = { "just" } },
  setup = function()
    vim.treesitter.language.register("bash", { "env", "zsh" })
  end,
}
