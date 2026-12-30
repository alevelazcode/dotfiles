# Shell options, history and editing mode.

setopt auto_cd auto_pushd pushd_ignore_dups pushd_silent
setopt interactive_comments no_beep extended_glob prompt_subst

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
setopt extended_history share_history hist_ignore_all_dups hist_ignore_space \
  hist_reduce_blanks hist_verify

# Vi mode with emacs-style conveniences (conf.d/20-keybindings.zsh)
bindkey -v
KEYTIMEOUT=1
WORDCHARS=${WORDCHARS//[\/]}
