return {
  defaults = { lazy = true },
  install = { colorscheme = { "nvchad" } },
  change_detection = { notify = false },
  rocks = { enabled = false },

  ui = {
    icons = {
      ft = "",
      lazy = "󰂠 ",
      loaded = "",
      not_loaded = "",
    },
  },

  performance = {
    rtp = {
      -- Only entries that exist in $VIMRUNTIME/plugin (Neovim 0.12)
      disabled_plugins = {
        "gzip",
        "matchit",
        "netrwPlugin",
        "rplugin",
        "spellfile",
        "tarPlugin",
        "tutor",
        "zipPlugin",
      },
    },
  },
}
