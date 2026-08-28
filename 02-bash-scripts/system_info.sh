#!/usr/bin/env bash
#
# system_info.sh — quick health summary of this Linux machine.
# Practice: variables, command substitution, printf, error handling.
#
# Usage: ./system_info.sh

set -euo pipefail
#   -e          exit on any command failing
#   -u          error on unset variables
#   -o pipefail a failing pipe fails the whole pipeline

# Colors (ANSI escape codes)
GREEN='\033[0;32m'
RED='\033[0;31m'
BOLD='\033[1m'
RESET='\033[0m'

heading() {
    printf "\n${BOLD}== %s ==${RESET}\n" "$1"
}

printf "${BOLD}System report for %s — %s${RESET}\n" "$(hostname)" "$(date '+%Y-%m-%d %H:%M')"

# --- Uptime & load ------------------------------------------------------
heading "Uptime"
uptime -p                     # pretty ("up 3 days")
uptime | awk -F'load average:' '{ print "Load average:" $2 }'

# --- CPU ----------------------------------------------------------------
heading "CPU"
echo "Cores: $(nproc)"
echo "Model: $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | xargs)"

# --- Memory -------------------------------------------------------------
heading "Memory"
# Use -m (plain MiB numbers): "480Mi"/"1.9Gi" strings would break the math.
free -m | awk '/Mem:/ { printf "Used: %.1fGi / %.1fGi (%.0f%%)\n", $3/1024, $2/1024, $3/$2*100 }'
free -m | awk '/Swap:/ { printf "Swap used: %.0fMi / %.0fMi\n", $3, $2 }'

# --- Disk ---------------------------------------------------------------
heading "Disk (/)"
df -h / | awk 'NR==2 { printf "Used: %s / %s (%s) on %s\n", $3, $2, $5, $1 }'

# Warn when the root filesystem is above 80%
usage=$(df -P / | awk 'NR==2 { gsub("%","",$5); print $5 }')
if [ "$usage" -ge 80 ]; then
    printf "${RED}⚠  Disk usage is %d%% — above the 80%% threshold${RESET}\n" "$usage"
else
    printf "${GREEN}✓ Disk usage %d%% is under the 80%% threshold${RESET}\n" "$usage"
fi

# --- Top processes ------------------------------------------------------
heading "Top 5 processes by CPU"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6

# --- Listening services -------------------------------------------------
heading "Listening ports"
if command -v ss >/dev/null 2>&1; then
    ss -tulpn 2>/dev/null | head -8 || echo "(needs sudo for process names)"
else
    echo "(ss not found)"
fi

# --- Failed logins (security habit) ------------------------------------
heading "Last failed logins"
if [ -r /var/log/auth.log ]; then
    grep -c "Failed password" /var/log/auth.log 2>/dev/null || echo "0 failed password attempts"
else
    echo "(auth log not readable without sudo)"
fi

printf "\n${GREEN}Report complete.${RESET}\n"
