-- Git: gutter + inline blame with commit summary (Zed git.inline_blame), VS Code-style
-- diffs, history and 3-way conflict resolution (codediff). The full git panel is
-- lazygit (<leader>gg, plugins/snacks.lua).
local function gs(method, ...)
  local args = { ... }
  return function()
    require("gitsigns")[method](unpack(args))
  end
end

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      current_line_blame = true,
      current_line_blame_opts = { delay = 300, virt_text_pos = "eol" },
      current_line_blame_formatter = "<author>, <author_time:%R> · <summary>",
    },
    keys = {
      { "]h", gs("nav_hunk", "next"), desc = "Next hunk" },
      { "[h", gs("nav_hunk", "prev"), desc = "Previous hunk" },
      { "<leader>hs", ":Gitsigns stage_hunk<cr>", mode = { "n", "x" }, desc = "Stage hunk" },
      { "<leader>hr", ":Gitsigns reset_hunk<cr>", mode = { "n", "x" }, desc = "Reset hunk" },
      { "<leader>hS", gs("stage_buffer"), desc = "Stage buffer" },
      { "<leader>hR", gs("reset_buffer"), desc = "Reset buffer" },
      { "<leader>hp", gs("preview_hunk_inline"), desc = "Preview hunk" },
      { "<leader>hb", gs("blame_line", { full = true }), desc = "Blame line" },
      { "<leader>hB", gs("blame"), desc = "Blame file" },
      { "ih", ":<C-u>Gitsigns select_hunk<cr>", mode = { "o", "x" }, desc = "Hunk" },
      { "<leader>ub", gs("toggle_current_line_blame"), desc = "Toggle inline blame" },
    },
  },

  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {},
    keys = {
      { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Diff working tree" },
      { "<leader>gh", "<cmd>CodeDiff history %<cr>", desc = "File history diff" },
      { "<leader>gx", "<cmd>CodeDiff merge %<cr>", desc = "Resolve conflicts" },
    },
  },
}
