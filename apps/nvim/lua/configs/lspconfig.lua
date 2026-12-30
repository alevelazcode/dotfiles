-- Native LSP (Neovim 0.11+ vim.lsp.config/enable).
-- Per-server settings live in after/lsp/<server>.lua so they override nvim-lspconfig defaults.

-- base46's "lsp" highlight cache is not loaded: monokai-pro owns diagnostic colors
require("nvchad.lsp").diagnostic_config()

-- NvChad's on_init (which disables semantic tokens) is intentionally not used
vim.lsp.config("*", { capabilities = require("nvchad.configs.lspconfig").capabilities })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(args)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = "LSP " .. desc })
    end

    -- K (hover), grn, gra, grr, gri, grt, gO and <C-s> are Neovim defaults
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "gr", vim.lsp.buf.references, "Show references")
    map("n", "<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "<leader>ra", vim.lsp.buf.rename, "Rename")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
    map("n", "<leader>ti", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = args.buf }, { bufnr = args.buf })
    end, "Toggle inlay hints")
  end,
})

vim.lsp.enable {
  -- Lua / Vim
  "lua_ls",
  "vimls",
  -- Web
  "html",
  "cssls",
  "ts_ls", -- TypeScript <= 6
  "tsc", -- TypeScript >= 7 (native); see configs/typescript.lua
  "vue_ls",
  "svelte",
  "tailwindcss",
  "eslint",
  "biome",
  "emmet_ls",
  -- Systems
  "clangd",
  "rust_analyzer",
  "gopls",
  -- Python
  "pyright",
  "ruff",
  -- PHP
  "intelephense",
  -- Data / docs
  "jsonls",
  "yamlls",
  "marksman",
  -- Infra
  "dockerls",
  "docker_compose_language_service",
  "terraformls",
  "helm_ls",
}
