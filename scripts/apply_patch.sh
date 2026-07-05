#!/usr/bin/env bash
#
# apply_patch.sh - Apply a WebLogic patch using OPatch.
#
# Usage: ./apply_patch.sh <patch_id> <patch_dir>
#   patch_id  : the OPatch patch identifier (informational, for logging)
#   patch_dir : directory containing the unzipped patch (has an etc/config/inventory)
#
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <patch_id> <patch_dir>" >&2
    exit 1
fi

PATCH_ID="$1"
PATCH_DIR="$2"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/../config/patch_config.yaml"

yaml_get() {
    grep -E "^[[:space:]]*$1:" "${CONFIG_FILE}" | head -1 | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '"'
}

ORACLE_HOME="$(yaml_get oracle_home)"
LOG_DIR="$(yaml_get dir)"
OPATCH="${ORACLE_HOME}/OPatch/opatch"

mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/apply_${PATCH_ID}_$(date +%Y%m%d_%H%M%S).log"

echo "[INFO] Applying patch ${PATCH_ID} from ${PATCH_DIR}" | tee -a "${LOG_FILE}"

if [[ ! -d "${PATCH_DIR}" ]]; then
    echo "[ERROR] Patch directory not found: ${PATCH_DIR}" | tee -a "${LOG_FILE}" >&2
    exit 2
fi

echo "[INFO] Running prerequisite check..." | tee -a "${LOG_FILE}"
"${OPATCH}" prereq CheckConflictAgainstOHWithDetail -phBaseDir "${PATCH_DIR}" 2>&1 | tee -a "${LOG_FILE}"

echo "[INFO] Applying patch (silent)..." | tee -a "${LOG_FILE}"
( cd "${PATCH_DIR}" && "${OPATCH}" apply -silent ) 2>&1 | tee -a "${LOG_FILE}"

echo "[OK] Patch ${PATCH_ID} applied. Log: ${LOG_FILE}"
