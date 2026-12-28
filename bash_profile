# ~/.bash_profile - Bash login shell configuration
# Mirrors zprofile and loads ~/.bashrc for interactive login shells.
# Compatible with macOS bash 3.2+ and Linux bash 4+/5+.

# Homebrew environment (ensures login shells on macOS find brew binaries)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Python 3.14 framework PATH (macOS)
if [[ -d /Library/Frameworks/Python.framework/Versions/3.14/bin ]]; then
  PATH="/Library/Frameworks/Python.framework/Versions/3.14/bin:${PATH}"
  export PATH
fi

# Flutter SDK
if [[ -d "$HOME/develop/flutter/bin" && ":$PATH:" != *":$HOME/develop/flutter/bin:"* ]]; then
  export PATH="$HOME/develop/flutter/bin:$PATH"
fi

# OpenJDK CPPFLAGS (macOS Homebrew)
if [[ -d /opt/homebrew/opt/openjdk/include ]]; then
  export CPPFLAGS="-I/opt/homebrew/opt/openjdk/include"
fi

# Local binaries
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

# OrbStack CLI integration
[[ -f "$HOME/.orbstack/shell/init.bash" ]] && source "$HOME/.orbstack/shell/init.bash" 2>/dev/null || :

# nvm (Node Version Manager) - lazy-loaded, mirrors zprofile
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

if [[ -s "$NVM_DIR/nvm.sh" ]]; then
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

# Source interactive bash config
[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
