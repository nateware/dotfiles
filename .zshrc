# Minimal .zshrc file for macOS
# Setup in 2026, lots of stuff is no longer needed these days

# You may need to manually set your language environment
# export LANG=en_US.UTF-8
# set -x

#
# Keep all our secrets in a separate file so they don't get checked into source control accidentally
# Load these first so we can use them in other parts of the .zshrc file.
#
if [ -f "$HOME/.zshrc_secrets" ]; then
  source "$HOME/.zshrc_secrets"
else
  echo "Warning: ~/.zshrc_secrets file not found. Secrets will not be loaded." >&2
fi

# Prompt customization
# Enable parameter expansion and command substitution in prompts
setopt PROMPT_SUBST

# Helper function to get the current Git branch
git_prompt_info() {
  local branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    #echo "%F{242}on %F{magenta} $branch%f "
    echo "%F{242}on %F{yellow} $branch%f "
  fi
}

# Define the PS1 prompt layout
#export PS1='%F{cyan}%n%f%F{242}:%F{yellow}%~%f $(git_prompt_info)%# '
export PS1='%F{cyan}%c%f $(git_prompt_info)%(!.#.$) '

# Load Homebrew early to set paths
eval $(/opt/homebrew/bin/brew shellenv)

# Ruby version manager
[ -s $HOME/.rvm/scripts/rvm ] && . $HOME/.rvm/scripts/rvm

# nvm lazy-loading trick - it is SO SLOW to load
# set USE_NPM_STUBS=1 to enable
# Otherwise we try to use fnm
USE_NPM_STUBS=
if [ "$USE_NPM_STUBS" ]; then
  export NVM_DIR="$HOME/.nvm"
  _nvm_lazy_load() {
    unset -f nvm node npm npx
    echo "Lazy loading nvm...\c"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
    echo "done."
    "$@"
  }

  nvm() {
    _nvm_lazy_load nvm "$@"
  }
  node() {
    _nvm_lazy_load node "$@"
  }
  npm() {
    _nvm_lazy_load npm "$@"
  }
  npx() {
    _nvm_lazy_load npx "$@"
  }
elif [ -x /opt/homebrew/bin/fnm ]; then
  eval "$(fnm env --shell zsh)"
fi

# Add kubectl plugins
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# Add Google Cloud SDK
export PATH="/opt/homebrew/share/google-cloud-sdk/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# Aliases
# Use eza if available
if [ -x /opt/homebrew/bin/eza ]; then
  alias ls="eza" # ls
  alias ll='eza -lbF --' # list, size, type, git
  alias lla='eza -labF --' # list, size, type, git
  alias llg='eza -lbF --git' # list, size, type, git
  alias llm='eza -lbGd --git --sort=modified' # long list, modified date sort
  alias la='eza -lbhHigUmuSa --time-style=long-iso --git --color-scale' # all list
  alias lx='eza -lbhHigUmuSa@ --time-style=long-iso --git --color-scale' # all + extended list
  alias lS='eza -1' # one column, just names
  alias lt='eza --tree --level=2' # tree
else
  alias ls='\ls --color -h'
  alias ll='ls -l'
  alias lla='ls -al'
fi

# Old dog, new tricks...
alias wget='curl -LO'
alias ldd='otool -L'
alias rsync='\rsync --exclude=.svn --exclude=.git --exclude=RCS'

# Don't want to install rubydocs - TOO SLOW!
alias gi='gem install --no-ri --no-rdoc'
alias bi='bundle install --without=production:staging:assets'
alias bu='bundle update'
alias be='bundle exec'
alias ga='git ci -a -m'
alias gd='git pu && git push -f dev'
alias gp='git pu'

# Colorization
[ -s "$(brew --prefix)/etc/grc.zsh" ] && . "$(brew --prefix)/etc/grc.zsh"

# AWS shortcuts
[ -f "$HOME/.zshrc_aws" ] && . "$HOME/.zshrc_aws"

# Autocomplete - very slow
# autoload -U +X bashcompinit && bashcompinit
# autoload -U +X compinit && compinit
# autoload -U promptinit && promptinit

# Local stuff - load last so it can override other settings
[ -f "$HOME/.zshrc_local" ] && . "$HOME/.zshrc_local"

