#!/bin/bash
# Shortly after startup, turn the display off so the screen locks.
BOOT=$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\).*/\1/')
[ $(( $(date +%s) - BOOT )) -lt 600 ] || exit 0
sleep 15
pmset displaysleepnow
