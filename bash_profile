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

# Source interactive bash config
[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
