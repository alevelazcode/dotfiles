# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal Neovim (>= 0.12) configuration based on NvChad v2.5. Uses lazy.nvim for plugin management with NvChad as the base framework.

## Common Commands

```bash
# Start Neovim (plugins auto-install on first run)
nvim

# Update plugins (inside Neovim)
:Lazy update

# Install every external tool listed in chadrc.lua (LSPs, formatters, debug adapters)
:MasonInstallAll

# Install/update treesitter parsers (nvim-treesitter `main` branch)
:TSInstallAll
:TSUpdate

# Clean reinstall (if issues occur)
rm -rf ~/.local/share/nvim/lazy ~/.local/share/nvim/base46 ~/.local/state/nvim ~/.cache/nvim && nvim
```

## Architecture

```
init.lua                    # Entry point: bootstraps lazy.nvim, loads NvChad + plugins
after/lsp/<server>.lua      # Per-server LSP settings (override nvim-lspconfig defaults)
lua/
├── chadrc.lua              # NvChad config: theme, statusline, Mason package list
├── options.lua             # Vim options
├── filetypes.lua           # Filetype detection (helm, compose) + parser mappings (.env)
├── mappings.lua            # Core keymaps only (plugin keymaps live in their specs)
├── autocmds.lua            # Autocommands
├── configs/
│   ├── lazy.lua            # lazy.nvim settings
│   ├── lspconfig.lua       # Diagnostics, capabilities, LspAttach keymaps, enabled servers
│   ├── conform.lua         # Formatters per filetype
│   ├── typescript.lua      # Picks ts_ls (TS <= 6) or tsc --lsp (TS >= 7) per project
│   └── dap.lua             # Debug adapters + launch configurations
└── plugins/                # One file per domain, all auto-imported by lazy.nvim
    ├── colorscheme.lua     # monokai-pro
    ├── lsp.lua             # blink.cmp, lspconfig, conform, treesitter
    ├── editor.lua          # flash, surround, yanky, ufo, todo, harpoon, oil, grug-far
    ├── git.lua             # gitsigns, diffview, git-conflict
    ├── telescope.lua       # telescope + extensions
    ├── ui.lua              # which-key groups, nvim-tree, indent, rainbow, noice, bqf
    ├── debug.lua           # nvim-dap + UI
    └── tools.lua           # trouble, claudecode.nvim (<leader>a*), Codex term, keyforge
```

## Key Design Decisions

- **Completion**: blink.cmp, NvChad v2.5's default since 2026-12-24 (no extra spec)
- **TypeScript**: `ts_ls` for TS <= 6, the project's native `tsc --lsp` for TS >= 7 (`configs/typescript.lua`); never both
- **Python**: pyright (types/hover) + ruff (lint, imports, format). **PHP**: intelephense + project Pint
- **Web formatting**: Biome where `biome.json` exists, else Prettier
- **AI**: coder/claudecode.nvim (IDE protocol, native diffs: `:w` accepts, `:q` rejects); `<leader>ax` toggles Codex
- **WSL clipboard**: win32yank (`options.lua`), falls back to Neovim's auto-detection elsewhere
- **Semantic tokens enabled** (unlike NvChad default): NvChad's `on_init` is not applied
- **LSP uses Neovim native API**: `vim.lsp.config()` / `vim.lsp.enable()`; settings in `after/lsp/`
- **Mason packages** are declared once in `chadrc.lua` (`M.mason.pkgs`) and installed with `:MasonInstallAll`
- **Plugin keymaps** are declared in each spec's `keys` (doubles as lazy-load trigger). Keys that NvChad
  also maps must go in `mappings.lua` instead, because NvChad's mappings load later and win
- **Debug adapters** resolve from Mason's bin dir (NvChad prepends it to `PATH`)

## Adding/Modifying Configuration

**New plugin**: Add spec to the matching `lua/plugins/<domain>.lua` (or a new domain file)

**New LSP server**:
1. Add its Mason package name to `M.mason.pkgs` in `lua/chadrc.lua`, run `:MasonInstallAll`
2. Add the server name to `vim.lsp.enable { ... }` in `lua/configs/lspconfig.lua`
3. Optional settings: create `after/lsp/<server>.lua` returning a `vim.lsp.Config` table

**New formatter**: add to `lua/configs/conform.lua` and its Mason package to `chadrc.lua`

**Theme/colors**: `lua/chadrc.lua` (base46) and `lua/plugins/colorscheme.lua` (monokai-pro)

## Requirements

- Neovim >= 0.12 (tested on 0.13; note 0.13 makes `Q` add a cursor instead of replaying a macro)
- Node.js (for several LSP servers)
- ripgrep (for Telescope / grug-far)
- C compiler + `tree-sitter` CLI (for treesitter parsers)
