#!/bin/bash

VALIDATOR_KEYS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../validator-keys"
mkdir -p "${VALIDATOR_KEYS_DIR}"

for i in 1 2 3 4; do
    python3 << EOF
import os
from eth_keys import keys
from eth_utils import keccak

private_key_bytes = os.urandom(32)
private_key = keys.PrivateKey(private_key_bytes)
public_key = private_key.public_key
public_key_bytes = public_key.to_bytes()
keccak_hash = keccak(public_key_bytes)
address = keccak_hash[-20:]

# Write private key as hex string (Besu format)
with open("${VALIDATOR_KEYS_DIR}/validator${i}.key", "w") as f:
    f.write(private_key_bytes.hex())

with open("${VALIDATOR_KEYS_DIR}/validator${i}.address", "w") as f:
    f.write("0x" + address.hex())

print(f"validator${i}: 0x" + address.hex())
EOF
done

echo ""
echo "Validator addresses:"
for i in 1 2 3 4; do
    echo "  $(cat "${VALIDATOR_KEYS_DIR}/validator${i}.address")"
done
