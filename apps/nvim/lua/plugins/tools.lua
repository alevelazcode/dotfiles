-- Diagnostics, outline, AI and misc tools
return {
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
      { "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xl", "<cmd>Trouble lsp toggle<cr>", desc = "LSP references" },
      -- Replaces archived symbols-outline.nvim
      { "<leader>so", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols outline" },
    },
  },

  -- Claude Code IDE integration (same protocol as the VS Code/JetBrains extensions):
  -- Claude sees the current selection/open files and proposes edits as native diffs
  -- (accept: :w or <leader>aa, reject: :q or <leader>ad).
  {
    "coder/claudecode.nvim",
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    opts = {
      terminal = {
        provider = "native", -- no snacks.nvim dependency
        split_side = "right",
        split_width_percentage = 0.35,
      },
      diff_opts = { layout = "vertical" },
    },
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude: toggle" },
      { "<C-,>", "<cmd>ClaudeCodeFocus<cr>", mode = { "n", "t" }, desc = "Claude: focus/toggle" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude: focus" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Claude: resume session" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude: continue last" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude: select model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: add buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Claude: send selection" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Claude: add file",
        ft = { "NvimTree", "oil" },
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: deny diff" },
      -- Codex CLI in a toggleable vertical terminal (NvChad term)
      {
        "<leader>ax",
        function()
          require("nvchad.term").toggle { pos = "vsp", id = "codex", cmd = "codex", size = 0.4 }
        end,
        mode = { "n", "t" },
        desc = "Codex: toggle",
      },
    },
  },

  -- Tower defense game for learning vim keybindings
  {
    "patrickkoss/keyforge.nvim",
    cmd = { "Keyforge", "KeyforgeStop", "KeyforgeBuild" },
    build = "make build",
    opts = {
      keybind = "<leader>K",
      keybind_next_challenge = "<leader>kn",
      keybind_complete = "<leader>kc",
      keybind_skip = "<leader>ks",
      keybind_submit = "<CR>",
      keybind_cancel = "<Esc>",
      difficulty = "normal",
      starting_gold = 200,
      starting_health = 100,
      auto_build = true,
      challenge_timeout = 300,
    },
    keys = {
      { "<leader>K", "<cmd>Keyforge<cr>", desc = "Keyforge: start game" },
    },
  },
}
