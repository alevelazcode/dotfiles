-- Lua (this config): lua_ls with lazydev for Neovim/plugin types.
---@type LangSpec
return {
  parsers = { "lua", "luadoc", "luap" },
  servers = { "lua_ls" },
  formatters = { lua = { "stylua" } },
  plugins = {
    {
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = {
          { path = "snacks.nvim", words = { "Snacks" } },
        },
      },
    },
  },
}
