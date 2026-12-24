# Omarchy (Linux) only: its PATH setup, which non-interactive shells need too
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

[[ $- != *i* ]] && return

[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local
source ~/.config/shell/rc

# On Omarchy, shell/rc loaded Omarchy's defaults, which already start these. A
# second `mise activate` would put mise's shims ahead of Omarchy's claude/codex
# account switcher.
if ! declare -F _omarchy_prioritize_agent_accounts_path >/dev/null; then
  eval "$(starship init bash)"
  eval "$(zoxide init bash)"
  eval "$(mise activate bash)"
fi

# Override lazygit config directory (MacOS has different directory)
export XDG_CONFIG_HOME="$HOME/.config"
