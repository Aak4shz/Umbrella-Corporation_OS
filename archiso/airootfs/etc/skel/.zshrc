# ~/.zshrc - Umbrella OS Shell Configuration

autoload -Uz compinit
compinit
PROMPT='%F{red}%n@%m%f %~ %# '

# --- UMBRELLA OS Environment Variables ----------------------------------------
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
export PATH="$JAVA_HOME/bin:$HOME/.local/bin:$PATH"
export OLLAMA_HOST=127.0.0.1:11434

# --- Aliases - Red Queen Commands ---------------------------------------------
alias cls="clear"
alias ll="eza -lh --icons --git"
alias la="eza -la --icons --git"
alias ..="cd .."
alias ...="cd ../.."

# Git shortcuts
alias gs="git status"
alias ga="git add ."
alias gc="git commit -m"
alias gp="git push"
alias gl="git log --oneline --graph --decorate --all"

# AI shortcuts
alias ai="ollama run llama3.2"

# Java shortcuts
alias jrun="java -jar"
alias mci="mvn clean install"
alias mcp="mvn clean package"

# Python shortcuts  
alias py="python3"
alias pip="pip3"
alias venv="python3 -m venv"
alias activate="source ./venv/bin/activate"

# Umbrella OS Interactive Welcome Banner
if [[ $- == *i* ]]; then
  echo ""
  echo "  UMBRELLA CORPORATION"
  echo "  ==========================================="
  echo "  Welcome back, $(whoami | tr '[:lower:]' '[:upper:]')"
  echo "  Authorized Access Granted | $(date '+%A, %B %d %Y - %H:%M:%S')"
  echo "  ==========================================="
  echo ""
  command -v fastfetch &>/dev/null && fastfetch
fi

for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  plugin_file="/usr/share/zsh/plugins/$plugin/$plugin.zsh"
  [[ -r "$plugin_file" ]] && source "$plugin_file"
done
unset plugin plugin_file
