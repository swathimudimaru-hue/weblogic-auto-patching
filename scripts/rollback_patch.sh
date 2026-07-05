#!/usr/bin/env bash
#
# rollback_patch.sh - Roll back a previously applied WebLogic patch by its ID.
#
# Usage: ./rollback_patch.sh <patch_id>
#
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <patch_id>" >&2
    exit 1
fi

PATCH_ID="$1"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/../config/patch_config.yaml"

yaml_get() {
    grep -E "^[[:space:]]*$1:" "${CONFIG_FILE}" | head -1 | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '"'
}

ORACLE_HOME="$(yaml_get oracle_home)"
LOG_DIR="$(yaml_get dir)"
OPATCH="${ORACLE_HOME}/OPatch/opatch"

mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/rollback_${PATCH_ID}_$(date +%Y%m%d_%H%M%S).log"

echo "[INFO] Rolling back patch ${PATCH_ID}" | tee -a "${LOG_FILE}"
"${OPATCH}" rollback -id "${PATCH_ID}" -silent 2>&1 | tee -a "${LOG_FILE}"

echo "[OK] Rollback of ${PATCH_ID} finished. Log: ${LOG_FILE}"
