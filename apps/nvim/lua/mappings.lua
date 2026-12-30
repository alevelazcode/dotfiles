-- Core editor keymaps. Plugin keymaps live in their lazy specs (lua/plugins/*).
-- Already provided upstream, so not redefined here:
--   NvChad:      <C-h/j/k/l> windows, <C-n>/<leader>e nvim-tree, <leader>ff/fw/fb/fo/fh telescope
--   Neovim 0.11: ]q [q ]Q [Q ]l [l ]d [d ]b [b, <C-w>d diagnostic float
--   better-escape: jk / jj
require "nvchad.mappings"

local map = vim.keymap.set
local del = function(mode, lhs)
  pcall(vim.keymap.del, mode, lhs)
end

-- Free NvChad keys that shadow prefixes used here
del("n", "<leader>x") -- buffer close -> <leader>bd; <leader>x* = diagnostics/quickfix
del("n", "<leader>h") -- horizontal term (<A-h> still toggles) -> <leader>h* = hunks/harpoon
del("n", "<leader>wK") -- which-key lookups delayed <leader>w (save)
del("n", "<leader>wk")

map("n", ";", ":", { desc = "CMD enter command mode", nowait = true })

-- Replaces NvChad's diagnostic loclist (Trouble covers it); set here because a lazy `keys`
-- entry would be overwritten by NvChad's mapping
map("n", "<leader>ds", function()
  local widgets = require "dap.ui.widgets"
  widgets.centered_float(widgets.sessions)
end, { desc = "Debug sessions" })

-- Buffers
map("n", "<leader>bd", function()
  require("nvchad.tabufline").close_buffer()
end, { desc = "Close buffer" })
map("n", "<leader>ba", "<cmd>%bd|e#<cr>", { desc = "Close all but current" })
map("n", "<leader>bx", "<cmd>bp|bd#<cr>", { desc = "Close buffer keep window" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })

-- Windows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase width" })
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Split vertical" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Split horizontal" })

-- Editing
map("x", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("x", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })
map("x", "<leader>p", '"_dP', { desc = "Paste without yank" })
map("x", "//", 'y/<C-R>"<cr>', { desc = "Search selected text" })
map("x", "<leader>r", '"hy:%s/<C-r>h//gc<left><left><left>', { desc = "Replace selection" })
map("n", "<C-a>", "ggVG", { desc = "Select all" })

-- Centered scrolling / search
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up centered" })
map("n", "n", "nzzzv", { desc = "Next search centered" })
map("n", "N", "Nzzzv", { desc = "Prev search centered" })

-- Quick actions
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>confirm qa<cr>", { desc = "Quit Neovim" })
map({ "n", "x" }, "<leader>fm", function()
  require("conform").format()
end, { desc = "Format buffer" })
map("n", "<leader>cp", function()
  local path = vim.fn.expand "%:p"
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end, { desc = "Copy file path" })

-- Overrides NvChad's normal-mode comment toggle (gcc / visual <leader>/ still comment)
map("n", "<leader>/", "<cmd>Telescope current_buffer_fuzzy_find<cr>", { desc = "Fuzzy find in buffer" })

-- Quickfix / diagnostics
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Open quickfix" })
map("n", "<leader>xc", "<cmd>cclose<cr>", { desc = "Close quickfix" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostic" })
