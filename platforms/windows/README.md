# Windows (native) configuration

Config used by native Windows apps on the WSL2 machine. Windows apps cannot follow
WSL symlinks, so these files are **copied** with `sync.ps1`.

| Repo path | Windows location |
|---|---|
| `apps/oh-my-posh/*.omp.json` (shared with zsh) | `~/.config/oh-my-posh/` |
| `apps/eza/theme.yml` (shared with zsh) | `~/.config/eza/` |
| `apps/fastfetch/mako/*` (shared with WSL) | `~/.config/fastfetch/` |
| `windows-terminal/settings.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\` |
| `powershell/Microsoft.PowerShell_profile.ps1` | `Documents\PowerShell\` |
| `terminal-icons/*.psd1` | `~/.config/terminal-icons/` |
| `yasb/config.yaml`, `yasb/styles.css` | `~/.config/yasb/` |
| `openrgb/rgb.py` | `~/.config/openrgb/` |

Theme: **Mako** (FFVII green) everywhere — bg `#06120D`, fg `#D4F7E2`, mako `#3DFF8F`,
glow `#8CFFBE`, lifestream `#3DF5D8`, materia `#C59BFF`, ifrit `#FF7A85`.
Font: MonaspiceKr NFM (`oh-my-posh font install Monaspace`).

```powershell
# after changing something on Windows -> save it in the repo
pwsh -File \\wsl.localhost\Ubuntu\home\aleja\dotfiles\platforms\windows\sync.ps1 -Export
# apply the repo to Windows (previous files are backed up to ~/.config/dotfiles-backup/)
pwsh -File \\wsl.localhost\Ubuntu\home\aleja\dotfiles\platforms\windows\sync.ps1 -Apply
```

Secrets: the yasb weather `api_key` is kept out of git; set the user env var
`YASB_WEATHER_API_KEY` and `-Apply` injects it.

Windows tools used by the profile (winget): `JanDeDobbeleer.OhMyPosh`, `eza-community.eza`,
`Fastfetch-cli.Fastfetch`; PowerShell modules: Terminal-Icons, PSReadLine.
