# macOS conveniences (only deployed on macOS, see .chezmoiignore).

export HOMEBREW_NO_ENV_HINTS=1

alias showfiles='defaults write com.apple.finder AppleShowAllFiles YES; killall Finder'
alias hidefiles='defaults write com.apple.finder AppleShowAllFiles NO; killall Finder'
alias flushdns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
alias rmds="fd -H -t f '^\.DS_Store$' -X rm"
