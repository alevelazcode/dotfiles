-- Language tooling: LSP, completion, formatting, syntax
return {
  -- Completion: blink.cmp ships with NvChad v2.5 by default since 2026-12-24 (no import needed)

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    opts = require "configs.conform",
  },

  -- NvChad tracks the nvim-treesitter `main` branch: highlighting starts from its
  -- FileType autocmd and TSInstallAll installs `ensure_installed` on build.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    init = function()
      -- Stub NvChad's treesitter opts module: it re-applies base46 syntax colors
      -- on first file open, overriding monokai-pro
      package.loaded["nvchad.configs.treesitter"] = {}
    end,
    opts = {
      ensure_installed = {
        "bash",
        "c",
        "c_sharp",
        "css",
        "diff",
        "dockerfile",
        "git_config",
        "git_rebase",
        "gitcommit",
        "gitignore",
        "go",
        "gomod",
        "gosum",
        "gowork",
        "graphql",
        "helm",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "php",
        "phpdoc",
        "printf",
        "python",
        "regex",
        "rust",
        "scss",
        "sql",
        "svelte",
        "terraform",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "vue",
        "yaml",
      },
    },
  },
}
