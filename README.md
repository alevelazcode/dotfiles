# dotfiles

Personal setup for **macOS**, **WSL2 (Ubuntu)** and **Windows 11**. Managed with
[chezmoi](https://chezmoi.io): symlink mode on Unix, so edits under `~` land in this repo;
copies on Windows.

| Layer | Tool |
|---|---|
| Dotfiles | chezmoi (`home/` is the source; templates for per-machine values) |
| Toolchain | [mise](https://mise.jdx.dev): Node, pnpm, Go, .NET, Terraform, Neovim and the modern CLI set, all prebuilt via aqua. Python per project: uv. Rust: rustup |
| System packages | Homebrew (macOS), apt (WSL), winget (Windows). One list: `home/.chezmoidata/packages.yaml` |
| Shell | zsh + [antidote](https://antidote.sh) (fzf-tab, autosuggestions, fast-syntax-highlighting, deferred), Oh My Posh |
| Editor | Neovim. See [`home/dot_config/nvim/README.md`](home/dot_config/nvim/README.md) |
| Terminal | Ghostty (macOS), Windows Terminal (Windows/WSL) |
| macOS window management | yabai + skhd.zig + borders |
| Windows desktop | yasb, OpenRGB, PowerShell 7 + Oh My Posh |

Theme: **Monokai Pro** in the editor and Ghostty. **Mako** (FFVII green) for the prompt,
Windows Terminal, fastfetch and yasb.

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
* **Packages.** apt, brew and winget packages are installed, plus every mise tool. Neovim plugins are restored from `lazy-lock.json`.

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
├── .chezmoiscripts/          packages → mise → nvim plugins → shell (re-run when their inputs change)
├── dot_zshenv                XDG + ZDOTDIR only
├── dot_config/
│   ├── zsh/                  .zshrc (orchestrator), conf.d/ (one concern each), functions/ (autoloaded)
│   ├── nvim/  mise/  git/  lazygit/  oh-my-posh/  eza/  fastfetch/
│   ├── ghostty/  yabai/  skhd/                 macOS
│   └── yasb/  terminal-icons/  openrgb/        Windows
├── AppData/…/WindowsTerminal/settings.json     Windows
└── Documents/PowerShell/…profile.ps1           Windows
```

## Secrets

Nothing secret is committed:

* Git emails come from chezmoi's local config.
* The yasb weather key is read from the Windows user environment variable `YASB_WEATHER_API_KEY` when the template renders.
