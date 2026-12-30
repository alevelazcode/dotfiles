-- Server definitions (nvim-lspconfig's lsp/*.lua) and the Mason tool installer.
-- Both load at startup: lspconfig only adds files to the runtimepath, and Mason must put
-- its bin dir on PATH before the first buffer starts a server.
return {
  { "neovim/nvim-lspconfig", lazy = false },

  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {},   -- borders follow 'winborder'
    config = function(_, opts)
      require("mason").setup(opts)
      local tools = require("util.mason")
      vim.api.nvim_create_user_command("ToolsInstall", function() tools.install_missing() end, { desc = "Install missing Mason tools" })
      vim.api.nvim_create_user_command("ToolsUpdate", function() tools.update_all() end, { desc = "Update Mason tools" })
      vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = function() tools.install_missing() end })
    end,
  },
}
