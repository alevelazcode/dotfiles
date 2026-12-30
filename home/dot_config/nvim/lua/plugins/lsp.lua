-- Server definitions (nvim-lspconfig's lsp/*.lua) and the Mason tool installer.
-- Both load at startup: lspconfig only adds files to the runtimepath, and Mason must put
-- its bin dir on PATH before the first buffer starts a server.
return {
  { "neovim/nvim-lspconfig", lazy = false },

  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = { ui = { border = "rounded" } },
    config = function(_, opts)
      require("mason").setup(opts)
      local tools = require("util.mason")
      vim.api.nvim_create_user_command("ToolsInstall", tools.install_missing, { desc = "Install missing Mason tools" })
      vim.api.nvim_create_user_command("ToolsUpdate", tools.update_all, { desc = "Update Mason tools" })
      vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = tools.install_missing })
    end,
  },
}
