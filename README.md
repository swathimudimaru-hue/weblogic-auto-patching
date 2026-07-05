# WebLogic Auto-Patching

Automation toolkit for applying, verifying, and rolling back Oracle WebLogic Server patches
using OPatch. Designed to reduce manual effort and human error during routine patching windows.

## Features

- **Pre-patch backup** of the WebLogic domain and Oracle Home inventory
- **Automated patch application** via OPatch (`apply_patch.sh` / `apply_patch.py`)
- **Rollback** support to recover from a failed patch
- **Patch status reporting** (`check_patch_status.sh`) showing currently applied patches
- **Graceful server stop/start** around the patch window
- Config-driven via `config/patch_config.yaml` so the same scripts work across environments

## Prerequisites

- Oracle WebLogic Server (12c / 14c) installed
- `ORACLE_HOME` and `MW_HOME` environment variables set
- OPatch available under `$ORACLE_HOME/OPatch`
- Bash (Linux) and/or Python 3.8+

## Usage

```bash
# 1. Review/adjust environment settings
vi config/patch_config.yaml

# 2. Back up the domain before touching anything
./scripts/backup_domain.sh

# 3. Stop managed servers
./scripts/stop_start_servers.sh stop

# 4. Apply a patch (patch zip must be unzipped into the staging dir)
./scripts/apply_patch.sh 37 /stage/patches/p12345678

# 5. Start servers back up and verify
./scripts/stop_start_servers.sh start
./scripts/check_patch_status.sh

# 6. If something goes wrong, roll it back
./scripts/rollback_patch.sh 12345678
```

## Repository layout

```
weblogic-auto-patching/
├── config/
│   └── patch_config.yaml       # environment + path configuration
├── scripts/
│   ├── backup_domain.sh        # backup domain + oraInventory
│   ├── apply_patch.sh          # opatch apply wrapper
│   ├── apply_patch.py          # python variant with logging
│   ├── rollback_patch.sh       # opatch rollback wrapper
│   ├── check_patch_status.sh   # opatch lsinventory summary
│   └── stop_start_servers.sh   # graceful stop/start of managed servers
└── README.md
```

## Disclaimer

Always test patches in a non-production environment first. Take verified backups before
patching production systems.
