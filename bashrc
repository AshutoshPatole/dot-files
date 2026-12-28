# ~/.bashrc - Interactive Bash configuration
# Mirrors zshrc workflow with Starship prompt and enhanced readline.
# Compatible with macOS system bash 3.2+ and Linux bash 4+/5+.

# Exit immediately if not running interactively
case $- in
  *i*) ;;
    *) return ;;
esac

# ==============================================================================
# Shell Options & History
# ==============================================================================

shopt -s histappend      # Append to history instead of overwriting
shopt -s checkwinsize    # Keep LINES and COLUMNS updated after each command
shopt -s cmdhist         # Save multi-line commands as a single history entry
shopt -s cdspell         # Autocorrect minor typos in `cd` directory names

# Bash 4.0+ conveniences (skipped cleanly on macOS bash 3.2)
if (( BASH_VERSINFO[0] >= 4 )); then
  shopt -s autocd 2>/dev/null
  shopt -s dirspell 2>/dev/null
  shopt -s globstar 2>/dev/null
fi

export HISTSIZE=50000
export HISTFILESIZE=50000
export HISTCONTROL=ignoreboth:erasedups

# ==============================================================================
# Readline Enhancements (completion & prefix history search)
# ==============================================================================

bind 'set completion-ignore-case on' 2>/dev/null
bind 'set show-all-if-ambiguous on' 2>/dev/null
bind 'set show-all-if-unmodified on' 2>/dev/null
bind 'set mark-symlinked-directories on' 2>/dev/null
bind 'set bell-style none' 2>/dev/null

# Readline 6.3+ options (not available in older bash 3.2 readline)
if (( BASH_VERSINFO[0] >= 4 )); then
  bind 'set completion-map-case on' 2>/dev/null
  bind 'set colored-stats on' 2>/dev/null
  bind 'set visible-stats on' 2>/dev/null
fi

# Up/Down arrows search history matching the current prefix
bind '"\e[A": history-search-backward' 2>/dev/null
bind '"\e[B": history-search-forward' 2>/dev/null

# ==============================================================================
# Environment & PATH
# ==============================================================================

# Homebrew environment (covers non-login interactive shells on macOS too)
if ! command -v brew >/dev/null 2>&1; then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

# Local binaries
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

# Go binaries
if command -v go >/dev/null 2>&1; then
  _gopath="$(go env GOPATH 2>/dev/null)"
  if [[ -n "$_gopath" && ":$PATH:" != *":$_gopath/bin:"* ]]; then
    export PATH="$PATH:$_gopath/bin"
  fi
  unset _gopath
fi

# Default editors for OpenShift and Kubernetes CLIs
export OC_EDITOR="nvim"
export KUBE_EDITOR="nvim"

# ==============================================================================
# Aliases
# ==============================================================================

if command -v eza >/dev/null 2>&1; then
  alias ls="eza --icons --color=always --group-directories-first"
  alias ll="eza -alF --icons --color=always --group-directories-first"
  alias la="eza -a --icons"
  alias lt="eza --tree --icons"
else
  case "$(uname -s)" in
    Darwin) alias ls="ls -G" ;;
    *)      alias ls="ls --color=auto" ;;
  esac
  alias ll="ls -alF"
  alias la="ls -A"
fi

alias vi="nvim"
if command -v bat >/dev/null 2>&1; then
  alias cat="bat"
  alias cats="bat -pp"
fi
alias tf="terraform"
alias rm="rm -v"

# ==============================================================================
# Bash Completion
# ==============================================================================

if ! shopt -oq posix; then
  if [[ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]]; then
    # bash-completion@2 requires bash 4.2+; only source when compatible
    if (( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 2) )); then
      source /opt/homebrew/etc/profile.d/bash_completion.sh
    fi
  elif [[ -r /etc/bash_completion ]]; then
    source /etc/bash_completion
  elif [[ -r /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
  elif [[ -r /opt/homebrew/etc/bash_completion ]]; then
    source /opt/homebrew/etc/bash_completion
  fi
fi

# ==============================================================================
# NVM (lazy-loaded to keep shell startup fast)
# ==============================================================================

export NVM_DIR="$HOME/.nvm"

# Expose the default nvm node bin dir (cmd, wrangler, etc.) without sourcing nvm.sh
if [[ -d "$NVM_DIR/versions/node" ]]; then
  _nvm_default=""
  [[ -r "$NVM_DIR/alias/default" ]] && _nvm_default="$(tr -d '[:space:]' < "$NVM_DIR/alias/default")"
  _nvm_bins=( "$NVM_DIR"/versions/node/v"${_nvm_default}"*/bin )
  [[ -d "${_nvm_bins[0]}" ]] || _nvm_bins=( "$NVM_DIR"/versions/node/v*/bin )
  _nvm_bin="$(printf '%s\n' "${_nvm_bins[@]}" | sort -V | tail -n 1)"
  if [[ -d "$_nvm_bin" && ":$PATH:" != *":$_nvm_bin:"* ]]; then
    export PATH="$_nvm_bin:$PATH"
  fi
  unset _nvm_default _nvm_bins _nvm_bin
fi

if ! declare -F nvm >/dev/null 2>&1 && [[ -s "$NVM_DIR/nvm.sh" ]]; then
  _lazy_load_nvm() {
    unset -f nvm node npm npx pnpm yarn 2>/dev/null
    [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
    [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion" 2>/dev/null
  }
  nvm()  { _lazy_load_nvm; nvm "$@"; }
  node() { _lazy_load_nvm; node "$@"; }
  npm()  { _lazy_load_nvm; npm "$@"; }
  npx()  { _lazy_load_nvm; npx "$@"; }
  pnpm() { _lazy_load_nvm; pnpm "$@"; }
  yarn() { _lazy_load_nvm; yarn "$@"; }
fi

# ==============================================================================
# Utility OpenShift Functions
# ==============================================================================

decode() {
  local secret_name="$1"
  local secret_key="$2"

  if [[ -z "$secret_name" ]]; then
    echo "Usage: decode <secret-name> [key]"
    return 1
  fi

  if [[ -z "$secret_key" ]]; then
    oc get secret "$secret_name" -o json | jq '.data | map_values(@base64d)'
  else
    oc get secret "$secret_name" -o jsonpath="{.data.${secret_key}}" | base64 -d
  fi
}

logs() {
  local pod_name="$1"
  local container_name="$2"

  if [[ -z "$pod_name" ]]; then
    echo "Usage: logs <pod> [container]"
    return 1
  fi

  if [[ -n "$container_name" ]]; then
    oc logs "$pod_name" -c "$container_name" -f
  else
    oc logs "$pod_name" -f
  fi
}

# ==============================================================================
# Machine-Specific & OS-Specific Overrides
# ==============================================================================

[[ -f "$HOME/.bashrc.local" ]] && source "$HOME/.bashrc.local"
case "$(uname -s)" in
  Darwin) [[ -f "$HOME/.bashrc.darwin" ]] && source "$HOME/.bashrc.darwin" ;;
  Linux)  [[ -f "$HOME/.bashrc.linux" ]] && source "$HOME/.bashrc.linux" ;;
esac

# ==============================================================================
# Fuzzy Finder (fzf) Integration
# ==============================================================================

if command -v fzf >/dev/null 2>&1; then
  if fzf --bash >/dev/null 2>&1; then
    eval "$(fzf --bash)"
  else
    [[ -r /opt/homebrew/opt/fzf/shell/key-bindings.bash ]] && source /opt/homebrew/opt/fzf/shell/key-bindings.bash
    [[ -r /opt/homebrew/opt/fzf/shell/completion.bash ]] && source /opt/homebrew/opt/fzf/shell/completion.bash
    [[ -r /usr/share/doc/fzf/examples/key-bindings.bash ]] && source /usr/share/doc/fzf/examples/key-bindings.bash
    [[ -r /usr/share/doc/fzf/examples/completion.bash ]] && source /usr/share/doc/fzf/examples/completion.bash
  fi
fi

# ==============================================================================
# Prompt (Starship, with lightweight git-aware fallback)
# ==============================================================================

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
else
  _git_branch() {
    local branch
    branch="$(git symbolic-ref --short HEAD 2>/dev/null)" || return
    printf ' (%s)' "$branch"
  }
  PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[01;33m\]$(_git_branch)\[\033[00m\]\$ '
fi
