require "nvchad.options"

local o = vim.o

o.relativenumber = true
o.numberwidth = 4

-- Folding (rendered by nvim-ufo)
o.foldcolumn = "1"
o.foldlevel = 99
o.foldlevelstart = 99
o.foldenable = true

-- WSL: sync "+ / "* with the Windows clipboard through win32yank (winget equalsraf.win32yank).
-- Without it Neovim picks xclip over WSLg, which is slower and drops the clipboard when WSLg restarts.
if vim.fn.has "wsl" == 1 and vim.fn.executable "win32yank.exe" == 1 then
  vim.g.clipboard = {
    name = "win32yank-wsl",
    copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
    paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
    cache_enabled = true,
  }
end

-- Loading spell files costs ~13ms; defer it off the startup path
vim.schedule(function()
  o.spell = true
end)
