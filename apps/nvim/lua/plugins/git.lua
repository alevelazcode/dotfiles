-- Git integration
local function gitsigns(method, ...)
  local args = { ... }
  return function()
    require("gitsigns")[method](unpack(args))
  end
end

return {
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
    },
    keys = {
      { "]h", gitsigns("nav_hunk", "next"), desc = "Next git hunk" },
      { "[h", gitsigns("nav_hunk", "prev"), desc = "Prev git hunk" },
      -- `:` (not <cmd>) so visual mode passes the selected range
      { "<leader>hs", ":Gitsigns stage_hunk<cr>", mode = { "n", "x" }, desc = "Stage/unstage hunk" },
      { "<leader>hr", ":Gitsigns reset_hunk<cr>", mode = { "n", "x" }, desc = "Reset hunk" },
      { "<leader>hS", gitsigns "stage_buffer", desc = "Stage buffer" },
      { "<leader>hR", gitsigns "reset_buffer", desc = "Reset buffer" },
      { "<leader>hp", gitsigns "preview_hunk", desc = "Preview hunk" },
      { "<leader>hb", gitsigns("blame_line", { full = true }), desc = "Blame line" },
      { "<leader>hd", gitsigns "diffthis", desc = "Diff this" },
      { "<leader>tb", gitsigns "toggle_current_line_blame", desc = "Toggle line blame" },
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Git diff" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
      { "<leader>gc", "<cmd>DiffviewClose<cr>", desc = "Close diffview" },
      { "<leader>gm", "<cmd>DiffviewOpen -m<cr>", desc = "3-way merge" },
    },
  },

  {
    "akinsho/git-conflict.nvim",
    version = "*",
    event = "User FilePost",
    opts = {
      default_mappings = false,
      disable_diagnostics = true,
      list_opener = "copen",
      highlights = {
        incoming = "DiffAdd",
        current = "DiffText",
      },
    },
    keys = {
      { "<leader>co", "<cmd>GitConflictChooseOurs<cr>", desc = "Conflict: choose ours" },
      { "<leader>ct", "<cmd>GitConflictChooseTheirs<cr>", desc = "Conflict: choose theirs" },
      { "<leader>cb", "<cmd>GitConflictChooseBoth<cr>", desc = "Conflict: choose both" },
      { "<leader>cn", "<cmd>GitConflictChooseNone<cr>", desc = "Conflict: choose none" },
      { "<leader>cq", "<cmd>GitConflictListQf<cr>", desc = "Conflict: list" },
      { "[x", "<cmd>GitConflictPrevConflict<cr>", desc = "Prev conflict" },
      { "]x", "<cmd>GitConflictNextConflict<cr>", desc = "Next conflict" },
    },
  },
}
