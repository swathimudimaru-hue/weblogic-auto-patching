#!/usr/bin/env bash
#
# check_patch_status.sh - Print a summary of patches currently applied to the
# Oracle Home via OPatch lsinventory.
#
# Usage: ./check_patch_status.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/../config/patch_config.yaml"

yaml_get() {
    grep -E "^[[:space:]]*$1:" "${CONFIG_FILE}" | head -1 | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '"'
}

ORACLE_HOME="$(yaml_get oracle_home)"
OPATCH="${ORACLE_HOME}/OPatch/opatch"

echo "==================================================="
echo " WebLogic patch inventory - $(date)"
echo " Oracle Home: ${ORACLE_HOME}"
echo "==================================================="

"${OPATCH}" lsinventory 2>/dev/null | grep -E "Patch[[:space:]]+[0-9]+|Patch description" || {
    echo "No patches found or OPatch not reachable."
    exit 1
}
