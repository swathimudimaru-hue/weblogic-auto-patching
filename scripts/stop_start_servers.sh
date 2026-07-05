#!/usr/bin/env bash
#
# stop_start_servers.sh - Gracefully stop or start WebLogic managed servers
# listed in config/patch_config.yaml using the domain start/stop scripts.
#
# Usage: ./stop_start_servers.sh <start|stop>
#
set -euo pipefail

if [[ $# -ne 1 || ( "$1" != "start" && "$1" != "stop" ) ]]; then
    echo "Usage: $0 <start|stop>" >&2
    exit 1
fi

ACTION="$1"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/../config/patch_config.yaml"

yaml_get() {
    grep -E "^[[:space:]]*$1:" "${CONFIG_FILE}" | head -1 | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '"'
}

DOMAIN_HOME="$(yaml_get home)"
BIN="${DOMAIN_HOME}/bin"

# Managed servers are listed as YAML sequence items ("- name") under the domain block.
mapfile -t SERVERS < <(grep -E "^[[:space:]]*-[[:space:]]" "${CONFIG_FILE}" | sed -E 's/^[[:space:]]*-[[:space:]]*//')

if [[ "${ACTION}" == "stop" ]]; then
    for srv in "${SERVERS[@]}"; do
        echo "[INFO] Stopping ${srv}..."
        "${BIN}/stopManagedWebLogic.sh" "${srv}" || echo "[WARN] ${srv} may already be down."
    done
else
    for srv in "${SERVERS[@]}"; do
        echo "[INFO] Starting ${srv}..."
        nohup "${BIN}/startManagedWebLogic.sh" "${srv}" > "/tmp/${srv}.out" 2>&1 &
    done
    echo "[INFO] Start commands issued; check server logs for readiness."
fi

echo "[OK] ${ACTION} complete."
