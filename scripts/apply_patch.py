#!/usr/bin/env python3
"""apply_patch.py - Python variant of the WebLogic OPatch apply workflow.

Provides structured logging and a prerequisite conflict check before applying.
Reads paths from config/patch_config.yaml.

Usage:
    python3 apply_patch.py <patch_id> <patch_dir>
"""
import logging
import os
import subprocess
import sys
from pathlib import Path

CONFIG_PATH = Path(__file__).resolve().parent.parent / "config" / "patch_config.yaml"


def load_config(path: Path) -> dict:
    """Very small YAML-ish reader for flat `key: value` pairs under sections."""
    cfg: dict[str, str] = {}
    for line in path.read_text().splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or ":" not in stripped:
            continue
        key, _, value = stripped.partition(":")
        value = value.strip().strip('"')
        if value:
            cfg[key.strip()] = value
    return cfg


def run(cmd: list, log: logging.Logger) -> int:
    log.info("Running: %s", " ".join(cmd))
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.stdout:
        log.info(proc.stdout.strip())
    if proc.stderr:
        log.warning(proc.stderr.strip())
    return proc.returncode


def main() -> int:
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} <patch_id> <patch_dir>", file=sys.stderr)
        return 1

    patch_id, patch_dir = sys.argv[1], sys.argv[2]
    cfg = load_config(CONFIG_PATH)
    oracle_home = cfg.get("oracle_home", os.environ.get("ORACLE_HOME", ""))
    opatch = os.path.join(oracle_home, "OPatch", "opatch")

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(levelname)s] %(message)s",
    )
    log = logging.getLogger("apply_patch")

    if not Path(patch_dir).is_dir():
        log.error("Patch directory not found: %s", patch_dir)
        return 2

    log.info("Checking conflicts for patch %s", patch_id)
    if run([opatch, "prereq", "CheckConflictAgainstOHWithDetail",
            "-phBaseDir", patch_dir], log) != 0:
        log.error("Prerequisite check failed. Aborting.")
        return 3

    log.info("Applying patch %s", patch_id)
    rc = run([opatch, "apply", "-silent", patch_dir], log)
    if rc != 0:
        log.error("Patch apply failed with code %s", rc)
        return rc

    log.info("Patch %s applied successfully.", patch_id)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
