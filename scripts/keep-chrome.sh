#!/bin/bash
# Reopens Chrome in a dedicated profile when it isn't running.
# Pause it (e.g. while recording): touch ~/.keep-chrome-paused   Resume: rm ~/.keep-chrome-paused
D="$HOME/Library/Application Support/AlwaysUp"
[ -e "$HOME/.keep-chrome-paused" ] && exit 0
PROFILE=$(cat "$D/chrome-profile" 2>/dev/null)
[ -n "$PROFILE" ] || exit 1
pgrep -x -U "$(id -u)" "Google Chrome" >/dev/null && exit 0
echo "$(date '+%F %T') Chrome was not running, reopening it" >> "$D/keep-chrome.log"
open -g -a "Google Chrome" --args --profile-directory="$PROFILE"
