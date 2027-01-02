# dotfiles

Personal setup for **macOS**, **WSL2 (Ubuntu)** and **Windows 11**. Managed with
[chezmoi](https://chezmoi.io): symlink mode on Unix, so edits under `~` land in this repo;
copies on Windows.

| Layer | Tool |
|---|---|
| Dotfiles | chezmoi (`home/` is the source; templates for per-machine values) |
| Toolchain | [mise](https://mise.jdx.dev) on both systems: Node, pnpm, Go, .NET, Terraform and the Neovim servers/formatters (`mise/conf.d/editor.toml`). Python per project: uv. Rust: rustup |
| CLIs | One list, `home/.chezmoidata/clis.yaml` (Neovim, ripgrep, fd, bat, eza, lazygit, gh, glab, AWS CLI, doctl, mongosh, eas-cli, slack-cli, gitleaks, trivy, codex, rtk, ast-grep...): **Homebrew on macOS** (the platform standard), mise on Linux/WSL (prebuilt, current; apt lags). CLIs only in vendor taps stay in mise on both (`mise/conf.d/platforms.toml`: acli, stripe, sentry-cli, maestro) |
| System packages | Homebrew (macOS), apt (WSL), winget (Windows). One list: `home/.chezmoidata/packages.yaml` |
| Shell | zsh + [antidote](https://antidote.sh) (fzf-tab, autosuggestions, fast-syntax-highlighting, deferred), [pure](https://github.com/sindresorhus/pure) prompt (async git) |
| Editor | Neovim, same config on macOS, WSL and native Windows (`XDG_CONFIG_HOME=~/.config`; parsers built with tree-sitter CLI + zig; language servers only on macOS/WSL). See [`home/dot_config/nvim/README.md`](home/dot_config/nvim/README.md) |
| AI agents | codex, rtk (compresses shell output for Claude Code and Codex via hooks), ast-grep, from the CLI list. One instruction file, `.chezmoitemplates/agents.md`, becomes `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` (macOS/WSL, where the agents work). Vendor channels (packages.yaml): Azure CLI + azure-devops, 1Password CLI |
| Android | Emulator on Windows (Android Studio + SDK via winget and the android script) or macOS (cask); WSL builds with its own SDK (`~/Android/Sdk`, whose `adb` is the Windows `adb.exe` wrapper). All opt-in: the `android` prompt |
| Terminal | Ghostty (macOS), Windows Terminal (Windows/WSL) |
| macOS window management | yabai + skhd.zig + borders, SIP enabled. Six labelled desktops with apps routed to them: 1 term (Ghostty), 2 web (Zen, Safari...), 3 code (Zed, Xcode, Android Studio, Postman, Compass...), 4 chat (Slack, Teams, Discord, Telegram, WhatsApp; stack layout), 5 media (Spotify), 6 office (Word, Excel, ChatGPT, Claude). `ctrl+1..6` switches desktop (macOS shortcut, set by a defaults script), `hyper+1..6` moves the window there and follows. Global hotkeys live in skhd (versioned), not Raycast: `cmd+return` opens Ghostty (apps that use it, such as Slack or Mail, keep it). Drag windows with alt; borders outlines the focused one in Mako green. Cheat sheet: `skhd/skhdrc` |
| Windows desktop | yasb, OpenRGB, PowerShell 7 + Oh My Posh |

Theme: **Mako** (FFVII green) everywhere: Windows Terminal, Ghostty, prompts, lazygit, fastfetch,
yasb; Neovim uses Nordic re-tinted to Mako, transparent over the terminal. Font: JetBrains Mono
Nerd Font (grayscale antialiasing in Windows Terminal: ClearType needs an opaque background).

**Prompt.** zsh (macOS/WSL) uses pure: git status runs in a background worker, so drawing a
prompt costs ~3 ms over a static one. Oh My Posh and Starship run a process per prompt that
waits for `git status`. zsh-bench on WSL (2026-12-30, same config, only the prompt changed):

| Prompt | first prompt | command lag | input lag |
|---|---|---|---|
| static `%~ %#` (floor) | 29 ms | 10 ms | 4.0 ms |
| **pure** | 40 ms | 13 ms | 4.4 ms |
| Oh My Posh 33 | 87 ms | 33 ms | 4.5 ms |
| Starship 1.28 | 116 ms | 74 ms | 4.4 ms |

Oh My Posh stays on PowerShell, where it has no async equivalent and shares the Mako theme.

## Install

```sh
# macOS / WSL
sh -c "$(curl -fsSL https://raw.githubusercontent.com/alevelazcode/dotfiles/main/bootstrap.sh)"
```

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/alevelazcode/dotfiles/main/bootstrap.ps1 | iex
```

* **What bootstrap does.** On macOS/WSL it installs mise and chezmoi; on Windows PowerShell 7, Git and chezmoi (no mise: Windows only hosts the terminal side). Then it clones this repo to `~/dotfiles` (`%USERPROFILE%\dotfiles` on Windows) and runs `chezmoi init --apply`.
* **First-run questions.** chezmoi asks for the git emails (personal / babio / emergencias) and whether to install the Android toolchain. The answers stay in `~/.config/chezmoi/chezmoi.toml` and never reach git.
* **Packages.** apt, brew and winget packages are installed, plus the CLI list (brew on macOS, mise on Linux) and every mise tool. Neovim plugins are restored from `lazy-lock.json`.

## Daily use

| Task | Command |
|---|---|
| Update everything (OS packages, mise, rustup, plugins, dotfiles) | `dev-update` (topgrade) |
| See what would change | `chezmoi diff` |
| Apply repo → home | `chezmoi apply` |
| Edit a templated file | `chezmoi edit ~/.config/git/config` |
| Machine-only shell lines | `~/.config/zsh/local.zsh` (not versioned) |
| Machine-only git settings | `~/.config/git/local` (not versioned) |

## Layout

```
.
├── bootstrap.sh / .ps1       first run: mise + chezmoi (Windows: pwsh, git, chezmoi) → clone → apply
├── mise.toml                 repo tooling; `mise run lint` = what CI runs
├── tools/                    repo-only helpers, never deployed (lint.sh, fastfetch logo generator)
├── .github/workflows/ci.yml  renders every template for macOS/Linux/Windows and lints the result
└── home/                     chezmoi source (.chezmoiroot): everything below maps to ~
    ├── .chezmoi.toml.tmpl        per-machine data (prompted once, stays local)
    ├── .chezmoidata/             what to install: packages.yaml (per OS), clis.yaml (CLI list: brew/mise)
    ├── .chezmoitemplates/        shared fragments (agents.md → CLAUDE.md + AGENTS.md)
    ├── .chezmoiexternal.toml.tmpl   antidote
    ├── .chezmoiignore            per-OS targets (a retired target goes in .chezmoiremove until no machine has it)
    ├── .chezmoiscripts/          one concern each, run in number order; re-run when their inputs change.
    │                             NN-name-<os> for one OS, no suffix for macOS + Linux:
    │                             10 packages · 15 system (darwin window manager, linux locale/WSL, windows XDG)
    │                             20 mise · 25 CLI plugins · 30 nvim plugins · 40 login shell
    │                             50 Android SDK (linux, windows) · 60 agent hooks, OpenRGB logon task (windows)
    ├── dot_zshenv                points zsh at ~/.config/zsh (the real .zshenv lives there)
    ├── dot_config/
    │   ├── zsh/                  .zshenv (XDG), .zshrc (orchestrator), env.zsh, conf.d/ (one concern each), functions/ (autoloaded)
    │   ├── nvim/                 config/ (core), plugins/ (by area), langs/ (one per language), util/, after/lsp/
    │   ├── mise/                 config.toml (runtimes), conf.d/ (editor, platforms, cli ← clis.yaml)
    │   ├── git/  lazygit/  eza/  fastfetch/  topgrade.toml
    │   ├── ghostty/  yabai/  skhd/  borders/       macOS (yabai/skhd: one module per concern)
    │   └── yasb/  oh-my-posh/  openrgb/            Windows
    ├── dot_claude/  dot_codex/   agent instructions (one shared template)
    ├── dot_local/bin/            WSL wrappers and links to Windows tools
    ├── AppData/…/WindowsTerminal/settings.json     Windows
    └── Documents/PowerShell/…profile.ps1           Windows
```

Adding things: a package → `.chezmoidata/packages.yaml`; a CLI → `.chezmoidata/clis.yaml`; a runtime or
language server → `dot_config/mise/`; a shell concern → a new `zsh/conf.d/NN-name.zsh`; a language in
Neovim → a new `nvim/lua/langs/<lang>.lua`; an app's desktop → `yabai/workspaces.sh`. Run `mise run lint`.

## Accounts (one-time, per machine)

Tokens live in each CLI's own store, never in this repo.

```sh
gh auth login                     # GitHub
glab auth login                   # GitLab (babio); also answers git over https://gitlab.com
az login && az devops configure --defaults organization=https://dev.azure.com/<org>
acli jira auth login --web        # Jira
aws configure sso                 # AWS (IHSA); then `aws sso login --profile <p>`
doctl auth init                   # DigitalOcean (API token)
op signin                         # 1Password CLI
stripe login                      # Stripe
slack login                       # Slack CLI (one login per workspace)
codex login                       # Codex; Claude Code: `claude` then /login
```

## Secrets

Nothing secret is committed:

* Git emails come from chezmoi's local config.
* No service tokens or API keys are needed by any config: each CLI keeps its own login (see Accounts).
