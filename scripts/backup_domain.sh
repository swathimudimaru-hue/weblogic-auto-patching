#!/usr/bin/env bash
#
# backup_domain.sh - Take a timestamped backup of the WebLogic domain and the
# Oracle central inventory before applying any patch.
#
# Usage: ./backup_domain.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/../config/patch_config.yaml"

# Minimal YAML reader for "key: value" pairs (no external deps).
yaml_get() {
    local key="$1"
    grep -E "^[[:space:]]*${key}:" "${CONFIG_FILE}" | head -1 | sed -E 's/^[^:]+:[[:space:]]*//' | tr -d '"'
}

DOMAIN_HOME="$(yaml_get home)"
BACKUP_DIR="$(yaml_get dir)"
RETENTION="$(yaml_get retention)"
ORACLE_HOME="$(yaml_get oracle_home)"

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
DEST="${BACKUP_DIR}/domain_backup_${TIMESTAMP}"

echo "[INFO] Domain home : ${DOMAIN_HOME}"
echo "[INFO] Backup dest : ${DEST}"

mkdir -p "${DEST}"

echo "[INFO] Archiving domain..."
tar -czf "${DEST}/domain.tar.gz" -C "$(dirname "${DOMAIN_HOME}")" "$(basename "${DOMAIN_HOME}")"

echo "[INFO] Capturing OPatch inventory snapshot..."
"${ORACLE_HOME}/OPatch/opatch" lsinventory > "${DEST}/lsinventory_before.txt" 2>&1 || \
    echo "[WARN] Could not capture inventory (opatch not reachable)."

echo "[INFO] Pruning old backups (keeping newest ${RETENTION})..."
# shellcheck disable=SC2012
ls -1dt "${BACKUP_DIR}"/domain_backup_* 2>/dev/null | tail -n +"$((RETENTION + 1))" | while read -r old; do
    echo "[INFO] Removing old backup: ${old}"
    rm -rf "${old}"
done

echo "[OK] Backup complete: ${DEST}"
