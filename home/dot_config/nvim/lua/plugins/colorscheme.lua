-- Nordic (AlexvZyl/nordic.nvim): Nord's calm, low-contrast structure, re-tinted to
-- the desktop's "Mako" palette (deep green neutrals, mint accents) and transparent,
-- so the terminal's own background/acrylic shows through, as before.
local mako = {
  bg = "#06120D",        -- terminal background (Windows Terminal / Ghostty scheme)
  selection = "#134A30",
  cursorline = "#0C1E16",
}

return {
  {
    "AlexvZyl/nordic.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = { bg = true, float = true },
      bright_border = true,          -- floats have no bg: the border carries the edge
      reduced_blue = true,
      italic_comments = true,
      cursorline = { bold_number = true },
      on_palette = function(p)
        -- Neutrals: Nord's blue-grey ramp -> Mako's green-black ramp
        p.black0, p.black1, p.black2 = "#08160F", "#0C1C15", "#10231A"
        p.gray0, p.gray1, p.gray2, p.gray3 = mako.bg, "#163024", "#1D3B2D", "#28503D"
        p.gray4 = "#5E8270"            -- comments: readable, still recessive (moss)
        p.gray5 = "#7FA595"
        p.white0 = "#CFE9DA"           -- default fg (nordic derives it before on_palette)
        p.white1, p.white2, p.white3 = "#D4F7E2", "#E2FAEC", "#EEFDF4"
        -- Accents: mint/teal instead of Nord frost; softened Mako neons for long reading
        p.green = { base = "#7EDFA6", bright = "#9BE9BB", dim = "#62D18F" }
        p.cyan = { base = "#6FDCCB", bright = "#8BE5D7", dim = "#55D2BE" }
        p.blue0, p.blue1, p.blue2 = "#4FA88F", "#74C7B4", "#8CE3D2"
        p.magenta = { base = "#B99AE6", bright = "#C8B0EE", dim = "#A884DD" }
        p.yellow = { base = "#E8CF82", bright = "#EFDA9C", dim = "#E0C267" }
        p.red = { base = "#F07C86", bright = "#F4959D", dim = "#EB636F" }
        p.orange = { base = "#EBA987", bright = "#F0BA9D", dim = "#E59871" }
      end,
      after_palette = function(c)
        local U = require("nordic.utils")
        c.bg_visual = mako.selection
        c.bg_cursorline = mako.cursorline
        -- nordic blends diff backgrounds with `bg`, which is NONE when transparent
        -- (blend -> NONE): blend against the terminal background instead
        c.diff = {
          change0 = U.blend(c.blue1, mako.bg, 0.08),
          change1 = U.blend(c.blue2, mako.bg, 0.22),
          add = U.blend(c.green.base, mako.bg, 0.2),
          delete = U.blend(c.red.base, mako.bg, 0.2),
        }
      end,
      on_highlight = function(hl, c)
        hl.LineNr = { fg = c.gray3 }
        hl.CursorLineNr = { fg = "#3DFF8F", bold = true }   -- Mako glow on the current line
        hl.WinSeparator = { fg = c.gray2 }
        hl.FloatBorder = { fg = c.gray5 }
        -- menus stay opaque: a transparent completion popup over code is hard to read
        hl.Pmenu = { fg = c.fg, bg = c.black1 }
        hl.PmenuSel = { bg = mako.selection, bold = true }
        hl.MatchParen = { fg = "#3DFF8F", bold = true, underline = true }
        hl.Search = { fg = c.black0, bg = c.yellow.base }
        hl.IncSearch = { fg = c.black0, bg = "#3DFF8F" }
        hl.CurSearch = hl.IncSearch
        hl.SnacksIndent = { fg = c.gray1 }
        hl.SnacksIndentScope = { fg = c.gray4 }
        hl.StatusLine = { fg = c.fg, bg = c.none }
        hl.StatusLineNC = { fg = c.gray4, bg = c.none }
        hl["@lsp.mod.deprecated"] = { strikethrough = true }
      end,
    },
    config = function(_, opts)
      require("nordic").setup(opts)
      vim.cmd.colorscheme("nordic")   -- fires ColorScheme (lualine, plugins re-link)
    end,
  },
}
