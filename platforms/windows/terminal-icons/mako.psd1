# Terminal-Icons color theme "mako" (Final Fantasy VII): same palette as the Windows Terminal
# scheme "Mako", the Oh My Posh theme (~/.config/oh-my-posh/mako.omp.json) and the RGB
# lighting (~/.config/openrgb/rgb.py). Anything not listed uses the terminal foreground (#D4F7E2).
# Plain directories are colored from $PROFILE (#8CFFBE): Terminal-Icons 0.11 can't theme them.
# Register: Add-TerminalIconsColorTheme -Path <this file> -Force; Set-TerminalIconsTheme -ColorTheme mako
@{
    Name  = 'mako'
    Types = @{
        Directories = @{
            symlink   = 'C59BFF'
            junction  = 'C59BFF'
            WellKnown = @{
                '.git'       = '7FA595'
                '.github'    = '7FA595'
                '.vscode'    = '7FA595'
                '.config'    = '7FA595'
                node_modules = '7FA595'
            }
        }
        Files       = @{
            symlink   = 'C59BFF'
            junction  = 'C59BFF'
            WellKnown = @{
                '.gitignore'     = '7FA595'
                '.gitattributes' = '7FA595'
                '.editorconfig'  = '7FA595'
                'LICENSE'        = '7FA595'
                'README.md'      = 'EEFFF5'
            }
            # Scripts and code: mako green
            '.ps1'  = '3DFF8F'; '.psm1' = '3DFF8F'; '.psd1' = '3DFF8F'
            '.sh'   = '3DFF8F'; '.bat'  = '3DFF8F'; '.cmd'  = '3DFF8F'
            '.py'   = '3DFF8F'; '.js'   = '3DFF8F'; '.ts'   = '3DFF8F'
            '.tsx'  = '3DFF8F'; '.jsx'  = '3DFF8F'; '.cs'   = '3DFF8F'
            '.go'   = '3DFF8F'; '.rs'   = '3DFF8F'; '.java' = '3DFF8F'
            '.c'    = '3DFF8F'; '.cpp'  = '3DFF8F'; '.h'    = '3DFF8F'
            '.html' = '3DFF8F'; '.css'  = '3DFF8F'; '.sql'  = '3DFF8F'
            # Executables and installers: materia violet
            '.exe'  = 'C59BFF'; '.msi'  = 'C59BFF'; '.dll'  = 'C59BFF'
            '.lnk'  = 'C59BFF'
            # Config and data: command-materia gold
            '.json' = 'F2D27A'; '.jsonc' = 'F2D27A'; '.yml' = 'F2D27A'
            '.yaml' = 'F2D27A'; '.toml'  = 'F2D27A'; '.xml' = 'F2D27A'
            '.ini'  = 'F2D27A'; '.config' = 'F2D27A'; '.env' = 'F2D27A'
            '.csv'  = 'F2D27A'
            # Archives: ifrit red
            '.zip'  = 'FF7A85'; '.7z'  = 'FF7A85'; '.rar' = 'FF7A85'
            '.tar'  = 'FF7A85'; '.gz'  = 'FF7A85'; '.iso' = 'FF7A85'
            # Media: lifestream teal
            '.png'  = '3DF5D8'; '.jpg'  = '3DF5D8'; '.jpeg' = '3DF5D8'
            '.gif'  = '3DF5D8'; '.svg'  = '3DF5D8'; '.webp' = '3DF5D8'
            '.ico'  = '3DF5D8'; '.mp4'  = '3DF5D8'; '.mkv'  = '3DF5D8'
            '.mp3'  = '3DF5D8'; '.wav'  = '3DF5D8'; '.flac' = '3DF5D8'
            # Documents: mist
            '.md'   = 'EEFFF5'; '.txt'  = 'B5D3C3'; '.pdf'  = 'EEFFF5'
            '.docx' = 'EEFFF5'; '.xlsx' = 'EEFFF5'; '.pptx' = 'EEFFF5'
            '.log'  = '7FA595'
        }
    }
}
