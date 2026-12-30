# dotfiles

Personal setup for **macOS**, **WSL2 (Ubuntu)** and **Windows 11**. Managed with
[chezmoi](https://chezmoi.io): symlink mode on Unix, so edits under `~` land in this repo;
copies on Windows.

| Layer | Tool |
|---|---|
| Dotfiles | chezmoi (`home/` is the source; templates for per-machine values) |
| Toolchain | [mise](https://mise.jdx.dev) on both systems: Node, pnpm, Go, .NET, Terraform and the Neovim servers/formatters (`mise/conf.d/editor.toml`). Python per project: uv. Rust: rustup |
| CLIs | One list, `home/.chezmoidata/clis.yaml` (Neovim, ripgrep, fd, bat, eza, lazygit, gh, glab, AWS CLI, doctl, mongosh, eas-cli, gitleaks, trivy, codex, rtk, ast-grep...): **Homebrew on macOS** (the platform standard), mise on Linux/WSL (prebuilt, current; apt lags). CLIs only in vendor taps stay in mise on both (`mise/conf.d/platforms.toml`: acli, stripe, sentry-cli, maestro) |
| System packages | Homebrew (macOS), apt (WSL), winget (Windows). One list: `home/.chezmoidata/packages.yaml` |
| Shell | zsh + [antidote](https://antidote.sh) (fzf-tab, autosuggestions, fast-syntax-highlighting, deferred), [pure](https://github.com/sindresorhus/pure) prompt (async git) |
| Editor | Neovim. See [`home/dot_config/nvim/README.md`](home/dot_config/nvim/README.md) |
| AI agents | codex, rtk (compresses shell output for Claude Code and Codex via hooks), ast-grep, from the CLI list. One instruction file, `.chezmoitemplates/agents.md`, becomes `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`. Vendor channels (packages.yaml): Azure CLI + azure-devops, 1Password CLI |
| Android | Android Studio + SDK + emulator on Windows (winget) or macOS (cask); WSL wraps `adb`/`emulator` |
| Terminal | Ghostty (macOS), Windows Terminal (Windows/WSL) |
| macOS window management | yabai + skhd.zig + borders, SIP enabled. Six labelled desktops with apps routed to them: 1 term (Ghostty), 2 web (Zen, Safari...), 3 code (Zed, Xcode, Android Studio, Postman, Compass...), 4 chat (Slack, Teams, Discord, Telegram, WhatsApp; stack layout), 5 media (Spotify), 6 office (Word, Excel, ChatGPT, Claude). `ctrl+1..6` switches desktop (macOS shortcut, set by a defaults script), `hyper+1..6` moves the window there and follows. Global hotkeys live in skhd (versioned), not Raycast: `cmd+return` opens Ghostty. Cheat sheet: `skhd/skhdrc` |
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

* **What bootstrap does.** It installs mise and chezmoi, clones this repo to `~/dotfiles` (`%USERPROFILE%\dotfiles` on Windows) and runs `chezmoi init --apply`.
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
home/
├── .chezmoi.toml.tmpl        per-machine data (prompts once)
├── .chezmoiignore            per-OS targets
├── .chezmoidata/packages.yaml
├── .chezmoiexternal.toml.tmpl   antidote
├── .chezmoiremove            targets no longer managed (deleted on apply)
├── .chezmoiscripts/          packages → mise → nvim plugins → shell (re-run when their inputs change)
├── dot_zshenv                XDG + ZDOTDIR only
├── dot_config/
│   ├── zsh/                  .zshrc (orchestrator), conf.d/ (one concern each), functions/ (autoloaded)
│   ├── nvim/  mise/  git/  lazygit/  eza/  fastfetch/  topgrade.toml
│   ├── ghostty/  yabai/  skhd/                 macOS
│   └── yasb/  terminal-icons/  oh-my-posh/  openrgb/   Windows
├── AppData/…/WindowsTerminal/settings.json     Windows
└── Documents/PowerShell/…profile.ps1           Windows
```

## Accounts (one-time, per machine)

Tokens live in each CLI's own store, never in this repo.

```sh
gh auth login                     # GitHub
glab auth login                   # GitLab (babio); also answers git over https://gitlab.com
az login && az devops configure --defaults organization=https://dev.azure.com/<org>
acli jira auth login --web        # Jira
aws configure sso                 # AWS (IHSA); then `aws sso login --profile <p>`
doctl auth init                   # DigitalOcean (API token)
op signin                         # 1Password CLI (or enable the desktop app integration)
stripe login                      # Stripe
codex login                       # Codex; Claude Code: `claude` then /login
```

## Secrets

Nothing secret is committed:

* Git emails come from chezmoi's local config.
* The yasb weather key is read by yasb at runtime from the Windows user environment variable `YASB_WEATHER_API_KEY` (`api_key: env`); it is never written to disk.
