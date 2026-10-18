#!/bin/bash
# Show the tmux tab bar for a moment after switching windows, then hide it again.
# Run by the session-window-changed hook in tmux.conf. A newer switch restarts the
# timer: each run stamps a token, and only the run holding the latest token hides the bar.
SHOW_FOR=${1:-1.5}
token=$(date +%s%N)
tmux set -g @tabs_token "$token" \; set -g status on
sleep "$SHOW_FOR"
[[ $(tmux show -gv @tabs_token) == "$token" ]] && tmux set -g status off

# tmux-continuum autosaves from status-right, which only runs while the bar is drawn;
# run its save step here too (it only saves when the save interval is due)
save=~/.config/tmux/plugins/tmux-continuum/scripts/continuum_save.sh
[[ -x $save ]] && "$save" >/dev/null 2>&1
