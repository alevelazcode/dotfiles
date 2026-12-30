-- AI:
--  * Copilot inline completion: built-in vim.lsp.inline_completion (config/lsp.lua)
--  * Copilot next-edit suggestions + Codex CLI: sidekick.nvim
--  * Claude Code: claudecode.nvim (official IDE protocol: sees selection/open files,
--    proposes edits as native diffs -> accept :w / <leader>aa, reject :q / <leader>ad)
return {
  {
    "folke/sidekick.nvim",
    event = "VeryLazy",
    opts = {
      nes = { enabled = true },
      cli = { mux = { enabled = false }, win = { layout = "right" } },
    },
    keys = {
      { "<leader>ax", function() require("sidekick.cli").toggle({ name = "codex", focus = true }) end, desc = "Codex" },
      { "<leader>ap", function() require("sidekick.cli").prompt() end, mode = { "n", "x" }, desc = "Prompt library" },
      { "<leader>an", function() require("sidekick.nes").update() end, desc = "Next edit suggestion" },
      { "<leader>uN", function() require("sidekick.nes").toggle() end, desc = "Toggle next edit suggestions" },
    },
  },

  {
    "coder/claudecode.nvim",
    cmd = {
      "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel", "ClaudeCodeAdd", "ClaudeCodeSend",
      "ClaudeCodeTreeAdd", "ClaudeCodeStatus", "ClaudeCodeDiffAccept", "ClaudeCodeDiffDeny",
    },
    opts = {
      terminal = { provider = "snacks", split_side = "right", split_width_percentage = 0.35 },
      diff_opts = { layout = "vertical" },
    },
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude Code" },
      { "<C-,>", "<cmd>ClaudeCodeFocus<cr>", mode = { "n", "t" }, desc = "Claude Code focus" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Claude: resume" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude: continue" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude: model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: add buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Claude: send selection" },
      { "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", ft = { "snacks_picker_list", "oil" }, desc = "Claude: add file" },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
    },
  },
}
