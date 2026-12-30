# Terminal-Icons color theme "icecrown": same palette as the Windows Terminal scheme and
# the Oh My Posh theme (~/.config/oh-my-posh/icecrown.omp.json).
# Anything not listed uses the terminal foreground (#E0EFFF).
# Register: Add-TerminalIconsColorTheme -Path <this file> -Force; Set-TerminalIconsTheme -ColorTheme icecrown
@{
    Name  = 'icecrown'
    Types = @{
        Directories = @{
            symlink   = 'ACAFFF'
            junction  = 'ACAFFF'
            WellKnown = @{
                '.git'       = '839BB6'
                '.github'    = '839BB6'
                '.vscode'    = '839BB6'
                '.config'    = '839BB6'
                node_modules = '839BB6'
            }
        }
        Files       = @{
            symlink   = 'ACAFFF'
            junction  = 'ACAFFF'
            WellKnown = @{
                '.gitignore'     = '839BB6'
                '.gitattributes' = '839BB6'
                '.editorconfig'  = '839BB6'
                'LICENSE'        = '839BB6'
                'README.md'      = 'F2F8FF'
            }
            # Scripts and code: frost
            '.ps1'  = '58CFFF'; '.psm1' = '58CFFF'; '.psd1' = '58CFFF'
            '.sh'   = '58CFFF'; '.bat'  = '58CFFF'; '.cmd'  = '58CFFF'
            '.py'   = '58CFFF'; '.js'   = '58CFFF'; '.ts'   = '58CFFF'
            '.tsx'  = '58CFFF'; '.jsx'  = '58CFFF'; '.cs'   = '58CFFF'
            '.go'   = '58CFFF'; '.rs'   = '58CFFF'; '.java' = '58CFFF'
            '.c'    = '58CFFF'; '.cpp'  = '58CFFF'; '.h'    = '58CFFF'
            '.html' = '58CFFF'; '.css'  = '58CFFF'; '.sql'  = '58CFFF'
            # Executables and installers: spirit violet
            '.exe'  = 'ACAFFF'; '.msi'  = 'ACAFFF'; '.dll'  = 'ACAFFF'
            '.lnk'  = 'ACAFFF'
            # Config and data: pale gold
            '.json' = 'EECB93'; '.jsonc' = 'EECB93'; '.yml' = 'EECB93'
            '.yaml' = 'EECB93'; '.toml'  = 'EECB93'; '.xml' = 'EECB93'
            '.ini'  = 'EECB93'; '.config' = 'EECB93'; '.env' = 'EECB93'
            '.csv'  = 'EECB93'
            # Archives: blood red
            '.zip'  = 'FF8092'; '.7z'  = 'FF8092'; '.rar' = 'FF8092'
            '.tar'  = 'FF8092'; '.gz'  = 'FF8092'; '.iso' = 'FF8092'
            # Media: frozen teal
            '.png'  = '76D7BD'; '.jpg'  = '76D7BD'; '.jpeg' = '76D7BD'
            '.gif'  = '76D7BD'; '.svg'  = '76D7BD'; '.webp' = '76D7BD'
            '.ico'  = '76D7BD'; '.mp4'  = '76D7BD'; '.mkv'  = '76D7BD'
            '.mp3'  = '76D7BD'; '.wav'  = '76D7BD'; '.flac' = '76D7BD'
            # Documents: snow
            '.md'   = 'F2F8FF'; '.txt'  = 'B8CCE4'; '.pdf'  = 'F2F8FF'
            '.docx' = 'F2F8FF'; '.xlsx' = 'F2F8FF'; '.pptx' = 'F2F8FF'
            '.log'  = '839BB6'
        }
    }
}
