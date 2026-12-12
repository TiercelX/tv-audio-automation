#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
DAILY="$BASE_DIR/monitor-sa9023-volume-today.sh"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/sa9023-volume-control"
FAULT_FILE="$STATE_DIR/fault"
LOG_FILE="$STATE_DIR/resident.log"
mkdir -p "$STATE_DIR"
log() { printf '%s %s\n' "$(date --iso-8601=seconds)" "$*" | tee -a "$LOG_FILE"; }
if [[ -e "$FAULT_FILE" ]]; then log "fault flag exists; refusing to start: $(<"$FAULT_FILE")"; exit 1; fi
while :; do
    if "$DAILY"; then
        continue
    else
        rc=$?
        if (( rc == 10 )); then
            log 'SA9023 unavailable; retrying schedule in 30 seconds'
            sleep 30
            continue
        fi
        printf '%s\n' 'daily SA9023 volume monitor failed' >"$FAULT_FILE"
        log 'daily monitor failed; service stopping'
        exit 1
    fi
done
