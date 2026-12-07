# Path to your oh-my-zsh configuration.
ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="wezm"

# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Set to this to use case-sensitive completion
# CASE_SENSITIVE="true"

# Comment this out to disable weekly auto-update checks
# DISABLE_AUTO_UPDATE="true"

# Uncomment following line if you want to disable colors in ls
# DISABLE_LS_COLORS="true"

# Uncomment following line if you want to disable autosetting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment following line if you want red dots to be displayed while waiting for completion
# COMPLETION_WAITING_DOTS="true"

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
plugins=(git)

source $ZSH/oh-my-zsh.sh

# Customize to your needs...
zstyle ':completion:*:complete:(cd|pushd):*' tag-order 'local-directories named-directories'
#отображает, группу директорий в которых произошло автодополнение
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format %d
CDPATH=".:..:$HOME/yandex_disk/Documents/"
export CDPATH

setopt autocd

ipmi () {
    ipmitool -U ADMIN -P ADMIN -I lanplus -H $1.ipmi.yandex-team.ru ${@:2}
}

#export PATH="$HOME/.rbenv/bin:$PATH"
#eval "$(rbenv init -)"
#eval "$(rbenv init -)"

export DEBFULLNAME="Evgeny Avramenko"
export DEBEMAIL="kanst9@yandex-team.ru"

export SHMUX_SSH_OPTS='-qxa'

export YT_PROXY=hahn

fpath+=~/.zfunc

# The next line updates PATH for Yandex Cloud CLI.
if [ -f '/home/kanst9/yandex-cloud/path.bash.inc' ]; then source '/home/kanst9/yandex-cloud/path.bash.inc'; fi

# The next line enables shell command completion for yc.
if [ -f '/home/kanst9/yandex-cloud/completion.zsh.inc' ]; then source '/home/kanst9/yandex-cloud/completion.zsh.inc'; fi




# The next line updates PATH for Yandex Cloud Private CLI.
if [ -f '/home/kanst9/ycp/path.bash.inc' ]; then source '/home/kanst9/ycp/path.bash.inc'; fi
alias ya='/arc/arcadia/ya'

source $HOME/.atuin/bin/env
eval "$(atuin init zsh --disable-up-arrow)"
export YA_USER=kanst9

# Machine-local secrets (mode 600, never committed).
[ -f "$HOME/.zsh_secrets" ] && . "$HOME/.zsh_secrets"

export PATH=$PATH:/usr/local/go/bin

# alias sky='ya tool sky'
# eval "$(sky completion --zsh)"

. "$HOME/.atuin/bin/env"


export PATH=$PATH:/home/kanst9/.local/bin

unsetopt CORRECT_ALL

# export PATH="$(go env GOPATH)/bin:$PATH"

[ -f ~/.mds-claude-rc ] && . ~/.mds-claude-rc
export ARCADIA_ROOT="${ARCADIA_ROOT:-/arc/arcadia}"

# The next line enables shell command completion for ycp.
if [ -f '/home/kanst9/ycp/completion.zsh.inc' ]; then source '/home/kanst9/ycp/completion.zsh.inc'; fi

# The next line enables auto-prompt history integration for ycp.
if [ -f '/home/kanst9/ycp/shell-init.zsh.inc' ]; then source '/home/kanst9/ycp/shell-init.zsh.inc'; fi




export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# >>> Codex installer >>>
export PATH="/home/kanst9/.local/bin:$PATH"
# <<< Codex installer <<<

# Keep PATH free of duplicates when shells nest (each .zshrc run appends entries).
typeset -U path
