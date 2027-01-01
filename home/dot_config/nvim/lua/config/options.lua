-- Editor options. Mirrors the previous Zed setup: absolute numbers, 2-space indent,
-- block cursor without blink, gutter-only current line, system clipboard, smartcase.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = true -- toggled with <leader>uf (see plugins/format.lua)

local o = vim.opt

-- UI
o.number = true
o.relativenumber = false
o.cursorline = true
o.cursorlineopt = "number"
o.signcolumn = "yes"
o.termguicolors = true
o.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,a:blinkon0"
o.laststatus = 3
o.cmdheight = 0
o.showmode = false
o.ruler = false
o.pumheight = 12
o.winborder = "rounded"
o.fillchars = { eob = " ", fold = " ", foldopen = "\u{f47c}", foldclose = "\u{f460}", foldsep = " " }
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.scrolloff = 8
o.sidescrolloff = 8
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.wrap = false
o.linebreak = true
o.smoothscroll = true

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.shiftround = true
o.smartindent = true
o.virtualedit = "block"
o.clipboard = "unnamedplus"
o.undofile = true
o.undolevels = 10000
o.confirm = true
o.mouse = "a"

-- Search
o.ignorecase = true
o.smartcase = true
o.inccommand = "split"
o.grepprg = "rg --vimgrep --smart-case"
o.grepformat = "%f:%l:%c:%m"

-- Timing: CursorHold drives inline diagnostics (0.13) and document highlights
o.updatetime = 200
o.timeoutlen = 300

-- Completion menu (blink.cmp owns it; these apply to built-in fallbacks)
o.completeopt = { "menu", "menuone", "noselect", "fuzzy" }
o.shortmess:append({ W = true, I = true, c = true, C = true, u = true })

-- Folding: treesitter by default, LSP foldingRange when a server supports it (config/lsp.lua)
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""
o.foldlevel = 99
o.foldlevelstart = 99
o.foldcolumn = "1" -- snacks.statuscolumn draws the fold icons only when this is set

-- Sessions (persistence.nvim / :restart)
o.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- Spelling only where prose lives (see autocmds.lua); typos-lsp covers code
o.spelllang = { "en" }

-- Messages and cmdline rendered by the built-in UI (replaces noice.nvim)
require("vim._core.ui2").enable({})

-- WSL: Windows clipboard through win32yank (much faster than xclip over WSLg)
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 1 then
  vim.g.clipboard = {
    name = "win32yank",
    copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
    paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
    cache_enabled = true,
  }
end

-- Native Windows: PowerShell 7 as 'shell' (the settings from :h shell-powershell, plus
-- -NoProfile so :! and system() skip the prompt/fastfetch profile; the terminal still loads it).
-- winget's PowerShell is an MSIX: its app execution alias is a reparse point that executable()
-- and jobstart() reject, so the alias is resolved to the real (versioned) exe on each start.
local function pwsh()
  if vim.fn.executable("pwsh") == 1 then
    return "pwsh"
  end
  local exe = vim.uv.fs_readlink(vim.fs.joinpath(vim.env.LOCALAPPDATA or "", "Microsoft/WindowsApps/pwsh.exe"))
  return exe and vim.fn.executable(exe) == 1 and ('"%s"'):format(exe) or nil -- quoted: path has spaces
end
local win_shell = vim.fn.has("win32") == 1 and pwsh()
if win_shell then
  o.shell = win_shell
  o.shellcmdflag = "-NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -Command "
    .. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();"
    .. "$PSDefaultParameterValues['Out-File:Encoding']='utf8';Remove-Alias -Force -ErrorAction SilentlyContinue tee;"
  o.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
  o.shellpipe = '2>&1 | %%{ "$_" } | tee %s; exit $LastExitCode'
  o.shellquote = ""
  o.shellxquote = ""
end

-- Providers are not used by any plugin here; skip their startup checks
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end
