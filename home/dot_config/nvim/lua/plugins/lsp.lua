-- Server definitions (nvim-lspconfig's lsp/*.lua, overridden by after/lsp/*.lua). Loaded at
-- startup: it only adds files to the runtimepath. The server binaries are not installed by
-- Neovim: they are mise tools (~/.config/mise/conf.d/editor.toml) found on PATH.
return {
  { "neovim/nvim-lspconfig", lazy = false },
}
