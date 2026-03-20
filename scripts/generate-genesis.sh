#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "${SCRIPT_DIR}")"
VALIDATOR_KEYS_DIR="${PROJECT_ROOT}/validator-keys"
GENESIS_DIR="${PROJECT_ROOT}/genesis"
GENESIS_PATH="${GENESIS_DIR}/genesis.json"

echo "=== Generating QBFT genesis.json for Besu sidechain ==="
echo ""

# Ensure validator address files exist
MISSING=0
for i in 1 2 3 4; do
  if [ ! -f "${VALIDATOR_KEYS_DIR}/validator${i}.address" ]; then
    MISSING=1
  fi
done

if [ "${MISSING}" -eq 1 ]; then
  echo "Validator address files not found. Running generate-keys.sh to create them..."
  if [ -x "${SCRIPT_DIR}/generate-keys.sh" ]; then
    "${SCRIPT_DIR}/generate-keys.sh"
  else
    echo "ERROR: ${SCRIPT_DIR}/generate-keys.sh not found or not executable." >&2
    exit 1
  fi
fi

# Load validator addresses into an array and validate again
VALIDATORS=()
for i in 1 2 3 4; do
  addr_file="${VALIDATOR_KEYS_DIR}/validator${i}.address"
  if [ ! -f "${addr_file}" ]; then
    echo "ERROR: Missing validator address file: ${addr_file}" >&2
    exit 1
  fi
  VALIDATORS+=("$(cat "${addr_file}")")
done

if [ "${#VALIDATORS[@]}" -eq 0 ]; then
  echo "ERROR: No validator addresses loaded. Cannot generate genesis.json." >&2
  exit 1
fi

mkdir -p "${GENESIS_DIR}"

# Pass validators to Python via environment variable (comma-separated)
VALIDATORS_CSV=$(IFS=, ; echo "${VALIDATORS[*]}")
export VALIDATORS_CSV
export GENESIS_PATH

echo "Using validator addresses:"
for v in "${VALIDATORS[@]}"; do
  echo "  ${v}"
done
echo ""
echo "Writing genesis file to: ${GENESIS_PATH}"
echo ""

python3 << EOF
import os
import json

validators_csv = os.environ.get("VALIDATORS_CSV", "")
genesis = {
    "config": {
        "chainId": 705,
        "homesteadBlock": 0,
        "eip150Block": 0,
        "eip155Block": 0,
        "eip158Block": 0,
        "byzantiumBlock": 0,
        "constantinopleBlock": 0,
        "petersburgBlock": 0,
        "istanbulBlock": 0,
        "berlinBlock": 0,
        "londonBlock": 0,
        "parisBlock": 0,
        "shanghaiTime": 0,
        "cancunTime": 0,
        "zeroBaseFee": True,
        "qbft": {
            "epochlength": 30000,
            "blockperiodseconds": 2,
            "requesttimeoutseconds": 4
        }
    },
    "nonce": "0x0",
    "timestamp": "0x0",
    "gasLimit": "0x487600",
    "difficulty": "0x1",
    "mixHash": "0x63746963616c2062797a616e74696e65206661756c7420746f6c6572616e6365",
    // TODO: Tự thêm extraData (QBFT RLP) thủ công sau khi dùng `besu rlp encode`
    // "extraData": "0x...",
    "coinbase": "0x0000000000000000000000000000000000000000",
    "alloc": {}
}

genesis_path = os.environ["GENESIS_PATH"]
with open(genesis_path, "w") as f:
    json.dump(genesis, f, indent=2)

print("Genesis file created with chainId: 705")
print("NOTE: Please manually set the 'extraData' field in genesis.json using:")
print("  docker run --rm -v \$PWD:/config hyperledger/besu:25.3.0 rlp encode --from=/config/toEncode.json --type=QBFT_EXTRA_DATA")
EOF
