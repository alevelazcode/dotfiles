-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "onedark",
  transparency = true,
}

M.ui = {
  statusline = {
    theme = "vscode_colored",
    separator_style = "round",
  },
  tabufline = {
    enabled = true,
    lazyload = false,
  },
}

-- Installed by :MasonInstallAll (single source of truth for external tools)
M.mason = {
  pkgs = {
    -- LSP servers (enabled in configs/lspconfig.lua)
    "lua-language-server",
    "vim-language-server",
    "html-lsp",
    "css-lsp",
    "typescript-language-server", -- TS <= 6 (TS 7 uses the project's own `tsc --lsp`)
    "vue-language-server",
    "svelte-language-server",
    "biome", -- LSP + formatter, only active where biome.json exists
    "tailwindcss-language-server",
    "eslint-lsp",
    "emmet-ls",
    "rust-analyzer",
    "gopls",
    "pyright",
    "ruff", -- LSP (lint/imports) + formatter
    "intelephense", -- PHP (Laravel); formatting by the project's Pint
    "json-lsp",
    "yaml-language-server",
    "marksman",
    "dockerfile-language-server",
    "docker-compose-language-service",
    "terraform-ls",
    "helm-ls",

    -- Formatters (used in configs/conform.lua)
    "stylua",
    "prettier",
    "goimports-reviser",
    "golines",
    "yamlfmt",
    "shfmt",
    "sqlfluff",

    -- Debug adapters (used in configs/dap.lua)
    "delve",
    "debugpy",
    "js-debug-adapter",
    "codelldb",
  },
}

return M
