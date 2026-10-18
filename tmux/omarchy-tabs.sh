#!/bin/bash
# Colour the tmux tabs from the current Omarchy theme.
# Run by tmux.conf on load and by ~/.config/omarchy/hooks/theme-set.d/tmux-tabs on theme change.

COLORS="$HOME/.local/state/omarchy/current/theme/colors.toml"

tmux list-sessions >/dev/null 2>&1 || exit 0
[[ -f $COLORS ]] && command -v omarchy-theme-color >/dev/null || exit 0

color() {
  omarchy-theme-color --file "$COLORS" "$1" "$2"
}

tmux set -g @tab_active_bg "$(color selection '#3a3a3c')"
tmux set -g @tab_active_fg "$(color bright_foreground '#f5f5f7')"
tmux set -g @tab_active_index "$(color accent '#98989d')"
tmux set -g @tab_fg "$(color dark_foreground '#8e8e93')"
tmux set -g @tab_index "$(color muted '#636366')"
tmux set -g @tab_divider "$(color muted '#48484a')"

# pane borders: transparent, divider colour, the active pane's border in the accent
tmux set -g pane-border-style "fg=$(color muted '#48484a'),bg=default"
tmux set -g pane-active-border-style "fg=$(color accent '#98989d'),bg=default"

tmux refresh-client -S 2>/dev/null || true
