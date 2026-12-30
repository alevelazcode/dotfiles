-- Neovim >= 0.13 · lazy.nvim · one responsibility per module (see README.md)
vim.loader.enable()

require("config.options")
require("config.lazy")
require("config.filetypes")
require("config.keymaps")
require("config.autocmds")
require("config.lsp")
