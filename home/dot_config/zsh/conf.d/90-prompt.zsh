# Prompt: pure (sindresorhus/pure, via antidote) with the Mako palette.
# pure computes git status in a background worker, so a prompt costs ~3 ms over a
# static one; Oh My Posh / Starship run a process per prompt and block on git status
# (zsh-bench on WSL, 2026-12-30: command lag pure 13 ms, Oh My Posh 31 ms, Starship 74 ms).
# Oh My Posh is kept for PowerShell only.
zstyle :prompt:pure:path color '#8CFFBE'
zstyle :prompt:pure:git:branch color '#7FA595'
zstyle :prompt:pure:git:branch:cached color '#FF7A85'
zstyle :prompt:pure:git:dirty color '#C59BFF'
zstyle :prompt:pure:git:arrow color '#3DF5D8'
zstyle :prompt:pure:git:stash color '#F2D27A'
zstyle :prompt:pure:git:stash show yes
zstyle :prompt:pure:git:action color '#F2D27A'
zstyle :prompt:pure:execution_time color '#C59BFF'
zstyle :prompt:pure:virtualenv color '#F2D27A'
zstyle :prompt:pure:host color '#7FA595'
zstyle :prompt:pure:user color '#7FA595'
zstyle :prompt:pure:user:root color '#C59BFF'
zstyle :prompt:pure:prompt:success color '#3DFF8F'
zstyle :prompt:pure:prompt:error color '#FF7A85'
zstyle :prompt:pure:prompt:continuation color '#7FA595'
PURE_PROMPT_SYMBOL=$''          # nf-fa-hand_o_right
PURE_PROMPT_VICMD_SYMBOL=$''    # nf-fa-hand_o_left (vi command mode)
PURE_CMD_MAX_EXEC_TIME=1              # show command duration from 1 s

autoload -Uz promptinit && promptinit
prompt pure

# Right side: exit code + clock from prompt escapes (no subprocess)
RPROMPT=$'%(?..%F{#FF7A85}\U000F0238 %?%f  )%F{#7FA595}\U000F0150 %D{%H:%M}%f'
