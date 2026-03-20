#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
KEYS_DIR="${PROJECT_ROOT}/validator-keys"
OUT_FILE="${PROJECT_ROOT}/genesis/static-nodes.json"

mkdir -p "${PROJECT_ROOT}/genesis"

python3 <<'PY'
import json
import os
from pathlib import Path

from eth_keys import keys

project_root = Path(os.environ.get("PROJECT_ROOT", "/Users/pila_vyhuynh/besu-sidechain"))
keys_dir = project_root / "validator-keys"
out_file = project_root / "genesis" / "static-nodes.json"

enodes = []
for i in range(1, 5):
    key_path = keys_dir / f"validator{i}.key"
    if not key_path.exists():
        raise SystemExit(f"Missing key file: {key_path}")
    priv_hex = key_path.read_text().strip().lower()
    priv_bytes = bytes.fromhex(priv_hex)
    priv = keys.PrivateKey(priv_bytes)
    pub = priv.public_key.to_bytes()  # 64 bytes (no 0x04 prefix)
    pub_hex = pub.hex()
    host = f"validator{i}"
    enodes.append(f"enode://{pub_hex}@{host}:30303")

out_file.write_text(json.dumps(enodes, indent=2) + "\n")
print(f"Wrote {out_file} with {len(enodes)} enodes")
PY

