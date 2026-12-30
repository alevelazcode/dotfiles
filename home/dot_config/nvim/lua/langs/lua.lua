-- Lua (this config): lua_ls with lazydev for Neovim/plugin types.
---@type LangSpec
return {
  parsers = { "lua", "luadoc", "luap" },
  servers = { "lua_ls" },
  tools = { "lua-language-server", "stylua" },
  formatters = { lua = { "stylua" } },
  plugins = {
    {
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = {
          { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          { path = "snacks.nvim", words = { "Snacks" } },
        },
      },
    },
  },
}
