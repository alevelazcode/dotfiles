-- Monokai Pro (the "Pro" filter = Zed's "Monokai Pro (CE)") with the cursive italics
-- used in Zed: keywords, operators, functions and comments, plus semantic-token extras.
return {
  {
    "loctvl842/monokai-pro.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      filter = "pro",
      transparent_background = false,
      terminal_colors = true,
      devicons = true,
      inc_search = "background",
      styles = {
        comment = { italic = true },
        keyword = { italic = true },
        type = { italic = true },
        storageclass = { italic = true },
        structure = { italic = true },
        parameter = { italic = true },
        annotation = { italic = true },
        tag_attribute = { italic = true },
      },
      override = function(c)
        local italic = function(fg) return { fg = fg, italic = true } end
        return {
          ["@operator"] = italic(c.base.red),
          ["@function"] = italic(c.base.green),
          ["@function.call"] = italic(c.base.green),
          ["@function.method"] = italic(c.base.green),
          ["@function.method.call"] = italic(c.base.green),
          ["@lsp.type.function"] = italic(c.base.green),
          ["@lsp.type.method"] = italic(c.base.green),
          ["@comment.documentation"] = italic(c.base.dimmed2),
          ["@module"] = italic(c.base.cyan),
          ["@lsp.type.namespace"] = italic(c.base.cyan),
          ["@lsp.type.parameter"] = italic(c.base.orange),
          ["@lsp.type.typeParameter"] = italic(c.base.blue),
          ["@variable.builtin"] = italic(c.base.red),
          ["@constructor"] = italic(c.base.blue),
          ["@lsp.mod.readonly"] = { italic = true },
          ["@lsp.mod.deprecated"] = { strikethrough = true },
        }
      end,
    },
    config = function(_, opts)
      require("monokai-pro").setup(opts)
      vim.cmd.colorscheme("monokai-pro")
    end,
  },
}
