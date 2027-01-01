-- Core keymaps (no plugin dependencies). Plugin keymaps live in each spec's `keys`,
-- which doubles as its lazy-load trigger. Layout follows the previous Zed keymap:
-- <leader>f files, <leader>e explorer, <leader>c close, <leader>w save, <leader>1..8 tabs.
local map = vim.keymap.set
local buffers = require("util.buffers")

-- Windows: <C-hjkl> moves between panes, <C-arrows> resizes. Not in terminal mode:
-- shells and the AI CLIs need ^L/^K; leave a terminal with <C-\><C-n> first.
for _, dir in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. dir .. ">", "<C-w>" .. dir, { desc = "Window " .. dir })
end
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Taller window" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Shorter window" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Narrower window" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Wider window" })
map("n", "<leader>ss", "<cmd>split<cr>", { desc = "Split down" })
map("n", "<leader>vs", "<cmd>vsplit<cr>", { desc = "Split right" })

-- Buffers / tabs (Zed: shift-h/l, space 1..8, space b h/l/a)
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
for i = 1, 8 do
  map("n", "<leader>" .. i, function()
    buffers.go_to(i)
  end, { desc = "Buffer " .. i })
end
map("n", "<leader>bh", buffers.close_left, { desc = "Close buffers to the left" })
map("n", "<leader>bl", buffers.close_right, { desc = "Close buffers to the right" })
map("n", "<leader>bo", buffers.close_others, { desc = "Close other buffers" })
map("n", "<leader>ba", buffers.reopen, { desc = "Reopen closed buffer" })

-- Moving lines (Zed: alt-j/k in normal, shift-j/k in visual)
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
map(
  "x",
  "<A-j>",
  ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv",
  { desc = "Move selection down", silent = true }
)
map(
  "x",
  "<A-k>",
  ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv",
  { desc = "Move selection up", silent = true }
)
map("x", "J", ":move '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("x", "K", ":move '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Syntax-aware selection (Zed: ctrl-a enclosing, ctrl-s smaller) on the built-in an/in (0.12+)
map("n", "<C-a>", "van", { desc = "Select enclosing node", remap = true })
map("x", "<C-a>", "an", { desc = "Expand selection", remap = true })
map("x", "<C-s>", "in", { desc = "Shrink selection", remap = true })
-- Number increment moves to + (Zed took <C-a>); <C-x> still decrements
map({ "n", "x" }, "+", "<C-a>", { desc = "Increment number" })
map("x", "g+", "g<C-a>", { desc = "Increment as sequence" })

-- Editing
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })
map("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("x", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- Search
map("n", "<Esc>", "<cmd>nohlsearch<cr><Esc>", { desc = "Clear search highlight" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous match (centered)" })

-- Files
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>W", "<cmd>wall<cr>", { desc = "Save all" })
map("n", "<leader>qq", "<cmd>confirm qall<cr>", { desc = "Quit" })
map("n", "<leader>yp", function()
  local path = vim.fn.expand("%:p:~")
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. path)
end, { desc = "Copy file path" })

-- Diagnostics (]d [d are built in)
map("n", "<leader>lj", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>lk", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "<leader>le", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- AI commit message from the staged diff (Zed: space g m)
map("n", "<leader>gm", function()
  require("util.ai").commit_message()
end, { desc = "AI commit message" })

-- Built-in plugins loaded on demand
map("n", "<leader>su", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, { desc = "Undo tree" })
