# Neovim

Own config for Neovim ≥ 0.13 on lazy.nvim, with Zed's keymap and features. The theme is
Nordic (nordic.nvim) re-tinted to the desktop's Mako palette and transparent, so the terminal
background (and its acrylic/blur) shows through.

## Layout

| Path | Responsibility |
|---|---|
| `init.lua` | Load order only |
| `lua/config/` | Core: `options`, `lazy` (bootstrap), `filetypes`, `keymaps`, `autocmds`, `lsp` |
| `lua/plugins/` | One file per domain: `colorscheme`, `snacks`, `ui`, `editor`, `completion`, `lsp`, `treesitter`, `format`, `lint`, `git`, `ai`, `debug`, `test`, `langs` |
| `lua/langs/` | **Language registry.** Each file declares parsers, servers, formatters, linters, filetypes, plugins and DAP config for one stack |
| `lua/util/` | Helpers: registry merge (`langs`), project detection (`root`), formatter choice (`format`), mise tool paths (`tools`), buffers, AI commit message |
| `after/lsp/<server>.lua` | Per-server settings, merged over nvim-lspconfig's defaults |

**Adding a language means adding one file under `lua/langs/`.** The core modules read the
merged registry, so they never change.

## Stack

* **UI**
  * snacks.nvim: picker, explorer, dashboard, terminal, lazygit, notifier, indent, statuscolumn and toggles.
  * Built-in `ui2` replaces the cmdline and messages UI.
  * lualine and mini.tabline; aerial for the outline; neominimap for the minimap; vimade to dim inactive windows.
* **Editing**
  * Completion: blink.cmp; pairs and rainbow brackets: blink.pairs.
  * Motions and text: flash, mini.ai, mini.surround, yanky.
  * Search and files: grug-far, oil, todo-comments, trouble.
  * Sessions: persistence. Autosave: auto-save, after 1 s.
* **LSP:** native `vim.lsp.config` / `vim.lsp.enable`.
  * Per-project server choice: `ts_ls` for TypeScript ≤ 6 and `tsc --lsp` for TypeScript ≥ 7; `ty` where it is configured, otherwise basedpyright.
  * Formatting: conform. Linting: nvim-lint.
  * Servers, formatters, linters and debug adapters are mise tools (`~/.config/mise/conf.d/editor.toml`), found on PATH (no Mason). Only tree-sitter parsers (compiled locally) and blink's prebuilt fuzzy matcher are fetched by plugins.
* **AI**
  * Codex CLI through sidekick.nvim.
  * Claude Code through claudecode.nvim, with diffs you accept or reject.
  * Commit messages from `claude -p`.
* **Git:** gitsigns, with inline blame that shows the commit summary. codediff for diffs, history and 3-way merges. lazygit for the full UI.
* **Debug and tests:** nvim-dap with nvim-dap-view (delve, codelldb, debugpy, js-debug, netcoredbg); neotest with Vitest, Jest, pytest, Pest, .NET, Go (`go test`) and Rust (cargo-nextest).
* **Go / Rust:** gopls (staticcheck), goimports + gofumpt, golangci-lint where `.golangci.*` exists; rust-analyzer with clippy on save, rustfmt, crates.nvim on `Cargo.toml`. rust-analyzer, rustfmt and clippy are rustup components.

## Keys (leader = Space)

| Keys | Action |
|---|---|
| `<leader>f` / `e` / `r` / `t` | Find file / explorer (right) / command palette / terminal |
| `<C-/>` | Toggle the terminal (also from inside it) |
| `<leader>w` / `W` / `c` / `qq` | Save / save all / close buffer / quit all |
| `<leader>qs` / `ql` | Restore session / last session |
| `<S-h>` `<S-l>`, `<leader>1..8` | Previous/next tab, go to tab N |
| `<leader>bh` / `bl` / `bo` / `ba` | Close tabs left / right / others, reopen closed |
| `<leader>ss` / `vs` / `st` | Split down / split right / search project |
| `<C-hjkl>`, `<C-arrows>` | Move between / resize windows (normal mode; in a terminal `<C-\><C-n>` first) |
| `gd` `gD` `gi` `gr` `gt` `K` | Definition (split with `gD`), implementation, references, type, hover |
| `<leader>la` / `lr` / `ls` / `li` / `ld` | Code action / rename / symbols / implementation split / diagnostics |
| `<leader>lj` / `lk`, `]d` `[d` | Next/previous diagnostic |
| `<C-a>` / `<C-s>` (visual) | Expand / shrink selection by syntax node |
| `+` / `<C-x>` | Increment / decrement number (`<C-a>` is taken by selection) |
| `{` `}`, `[x` | Previous/next symbol (LSP buffers), jump to enclosing context |
| `<A-j>` `<A-k>`, `J` `K` (visual) | Move line / move selection |
| `<leader>/` | Toggle comment |
| `s` / `S` | Flash jump / treesitter jump |
| `<leader>gg` `gb` `gm` `gd` `gh` | lazygit, branches, AI commit message, diff, file history |
| `]h` `[h`, `<leader>h*` | Git hunks: move, stage, reset, preview, blame |
| `<leader>os` / `um` | Outline / minimap |
| `<leader>ac` `ax` `as` `aa` `ad` | Claude Code, Codex, send selection, accept/deny diff |
| `<Tab>` (insert) | Next menu item → snippet jump → tab |
| `<leader>d*` / `<leader>T*` | Debug / tests |
| `<leader>u*` | Toggles: format on save, inlay hints, wrap, blame… |
| `jk` / `kj` | Leave insert mode |

## Maintenance

* **Plugins.** Lazy checks for updates daily; update with `:Lazy update`. `lazy-lock.json` is committed, and `chezmoi apply` restores it on other machines.
* **Tools.** `mise up` (or `dev-update`) upgrades them; add one to `mise/conf.d/editor.toml` and enable it in `lua/langs/`. Parsers update with `:TSUpdate`.
* **Health.** Run `:checkhealth`. Startup time: `nvim --startuptime /tmp/t +q`.
