# Nghiên cứu các Công nghệ Sidechain cho NDAChain

## Mục lục

1. [Tổng quan NDAChain](#1-tổng-quan-ndachain)
2. [Các công nghệ có thể chọn](#2-các-công-nghệ-có-thể-chọn)
3. [So sánh các công nghệ](#3-so-sánh-các-công-nghệ)
4. [Lựa chọn đề xuất: Hyperledger Besu](#4-lựa-chọn-đề-xuất-hyperledger-besu)
5. [Hướng dẫn triển khai Besu Sidechain](#5-hướng-dẫn-triển-khai-besu-sidechain)

---

## 1. Tổng quan NDAChain

### 1.1 Thông số kỹ thuật

| Thông số | Giá trị |
|----------|---------|
| **Engine** | Hyperledger Besu (Ethereum client) |
| **Consensus** | QBFT (Quorum Byzantine Fault Tolerant) |
| **ChainId** | 704 |
| **Loại** | Private/Permissioned |
| **Native Token** | Không có |
| **Gas Fee** | Zero (min-gas-price = 0) |
| **Block Time** | 2 giây |
| **Ngôn ngữ** | Java |

### 1.2 Đặc điểm

- **Permissioned**: Chỉ các organization được approve mới tham gia
- **Zero gas fee**: Không tốn phí giao dịch
- **EVM Compatible**: Hỗ trợ Solidity smart contracts
- **Enterprise-ready**: Phù hợp cho doanh nghiệp

---

## 2. Các công nghệ có thể chọn

### 2.1 Hyperledger Besu

**Mô tả:** Hyperledger Besu là một open-source Ethereum client được viết bằng Java, hỗ trợ cả public và private networks.

| Thông số | Chi tiết |
|----------|----------|
| **Loại** | Ethereum Client |
| **Consensus** | QBFT, IBFT, Clique, Etchash |
| **EVM** | Full EVM Compatible |
| **License** | Apache 2.0 |
| **Trạng thái** | Active (Linux Foundation) |
| **Support** | IBM, Red Hat, Community |

### 2.2 Polygon Supernets

**Mô tả:** Framework để tạo app-specific chains kết nối với Polygon ecosystem.

| Thông số | Chi tiết |
|----------|----------|
| **Loại** | Blockchain Framework |
| **Consensus** | PoS (Proof of Stake) |
| **EVM** | Full EVM Compatible |
| **Native Token** | MATIC/POL required |
| **Trạng thái** | Active |
| **Bridge** | Có sẵn (Polygon ecosystem) |

### 2.3 Polygon CDK (Chain Development Kit)

**Mô tả:** Toolkit để build ZK-powered Layer 2 chains kết nối với Agglayer.

| Thông số | Chi tiết |
|----------|----------|
| **Loại** | L2 Rollup Kit |
| **Consensus** | ZK-powered (CDK OP Stack, CDK Erigon) |
| **EVM** | Full EVM Compatible |
| **Security** | ZK Validity Proofs |
| **Trạng thái** | Active |
| **Use case** | High throughput L2 |

### 2.4 Polygon Edge (Không khuyến nghị)

**Mô tả:** Framework cũ để build private chains (đã archived).

| Thông số | Chi tiết |
|----------|----------|
| **Loại** | Blockchain Framework |
| **Trạng thái** | **Archived** (Dec 2024) |
| **Khuyến nghị** | ❌ Không nên sử dụng |

> **Lưu ý:** Polygon Edge đã bị archived và không còn được maintain. Không nên sử dụng cho production.

### 2.5 OP Stack / Arbitrum

**Mô tả:** Các L2 frameworks từ Ethereum ecosystem.

| Thông số | OP Stack | Arbitrum |
|----------|----------|----------|
| **Loại** | L2 Rollup | L2 Rollup |
| **Security** | Ethereum L1 | Ethereum L1 |
| **EVM** | Full | Full |
| **Native Token** | Optional | - |

---

## 3. So sánh các công nghệ

### 3.1 Bảng so sánh

| Tiêu chí | Besu | Supernets | CDK | OP Stack |
|----------|------|-----------|-----|----------|
| **Loại** | Client | Framework | L2 Kit | L2 |
| **Consensus** | QBFT/IBFT | PoS | ZK | PoS |
| **EVM Compatible** | ✅ | ✅ | ✅ | ✅ |
| **Native Token** | ❌ Không | ✅ Bắt buộc | ✅ Optional | ✅ Optional |
| **Gas Fee** | Zero | Có | Có | Có |
| **Permissioned** | ✅ Native | ✅ | ✅ | ❌ |
| **Bridge có sẵn** | ❌ | ✅ | ✅ | ✅ |
| **Security từ L1** | ❌ | ⚠️ | ✅ | ✅ |
| **Learning Curve** | Low | Medium | High | High |
| **Documentation** | Đầy đủ | Hạn chế | Medium | Đầy đủ |
| **Maintenance** | Easy | Medium | Hard | Hard |

### 3.2 Security Model

```mermaid
flowchart TB
    subgraph Besu["Besu (Sidechain)"]
        B1[Independent Validator Set]
        B2 -->|"Security depends on<br/>own validators"| B2
    end

    subgraph Supernets["Supernets"]
        S1[PoS Validator]
        S2[Agglayer]
        S1 -->|"Optional connection"| S2 -->|"Security"| S3[Shared Security]
    end

    subgraph L2["CDK / OP Stack"]
        L1[ZK/Optimistic Proofs]
        L2[Ethereum L1]
        L3[Full Ethereum Security]
        L1 -->|"Verify on"| L2 -->|"Inherit"| L3
    end
```

### 3.3 Pros & Cons chi tiết

#### Hyperledger Besu

| Pros | Cons |
|------|------|
| Cùng tech stack với NDAChain | Phải tự build bridge |
| Không cần native token | Không kết nối Polygon ecosystem |
| Zero gas fee | Security độc lập (không từ L1) |
| Permissioned by default | |
| Enterprise support (IBM, Red Hat) | |
| Documentation đầy đủ | |
| Open source (Apache 2.0) | |

#### Polygon Supernets

| Pros | Cons |
|------|------|
| Có bridge sẵn (Polygon ecosystem) | Phải dùng MATIC/POL token |
| Active development | Khác tech stack với NDAChain |
| Kết nối DeFi/liquidity | Learning curve cao |
| Agglayer integration | Documentation hạn chế |
| ZK-ready | Chi phí vận hành cao hơn |

#### Polygon CDK

| Pros | Cons |
|------|------|
| ZK-powered security | Phức tạp để setup |
| Kết nối Agglayer | Cần ZK prover infrastructure |
| High throughput | Chi phí cao |
| Customizable | |

---

## 4. Lựa chọn đề xuất: Hyperledger Besu

### 4.1 Lý do chọn Besu

1. **Cùng tech stack với NDAChain**
   - Đội ngũ đã quen với Besu
   - Tận dụng kiến thức và infrastructure có sẵn

2. **Zero gas fee**
   - Phù hợp với enterprise use case
   - Không cần quản lý token

3. **Permissioned by default**
   - Kiểm soát ai tham gia network
   - Phù hợp với mục tiêu của NDAChain

4. **Dễ maintain**
   - Documentation phong phú
   - Enterprise support từ Red Hat, IBM
   - Open source, không phụ thuộc vào vendor

5. **Chi phí thấp hơn**
   - Không tốn phí token
   - Infrastructure đơn giản hơn

### 4.2 Kiến trúc đề xuất

```mermaid
flowchart TB
    subgraph NDA["NDAChain Ecosystem"]
        direction LR

        subgraph Main["NDAChain (Main)"]
            M1[ChainId: 704]
            M2[QBFT Consensus]
            M3[System Contracts<br/>RoleControl<br/>AccountControl<br/>ValidatorControl]
        end

        subgraph Bridge["Cross-Chain Bridge"]
            B1[Lock/Unlock]
            B2[Mint/Burn]
            B3[Relayer]
        end

        subgraph Side["Besu Sidechain"]
            S1[ChainId: 705]
            S2[QBFT/IBFT]
            S3[Bridge Contracts]
        end

        Main <-->|"Token Transfer"| Bridge <-->|"Token Transfer"| Side
    end
```

---

## 5. Hướng dẫn triển khai Besu Sidechain

### 5.1 Yêu cầu hệ thống

| Thành phần | Yêu cầu tối thiểu | Yêu cầu khuyến nghị |
|------------|-------------------|---------------------|
| CPU | 4 cores | 8 cores |
| RAM | 8 GB | 16 GB |
| Storage | 100 GB SSD | 500 GB SSD |
| OS | Ubuntu 20.04+ | Ubuntu 22.04+ |
| Docker | 20.10+ | 24.0+ |

### 5.2 Cấu hình mạng

```mermaid
flowchart TB
    subgraph Network["Besu Sidechain Network"]
        direction TB

        V1["Validator 1<br/>validator1<br/>P2P: 30303<br/>RPC: 18545"]
        V2["Validator 2<br/>validator2<br/>P2P: 30303<br/>RPC: 18546"]
        V3["Validator 3<br/>validator3<br/>P2P: 30303<br/>RPC: 18547"]
        V4["Validator 4<br/>validator4<br/>P2P: 30303<br/>RPC: 18548"]

        V1 <-->|"P2P"| V2
        V2 <-->|"P2P"| V3
        V3 <-->|"P2P"| V4
        V4 <-->|"P2P"| V1
    end
```

### 5.3 Các bước triển khai (kết nối với NDAChain)

> **Lưu ý quan trọng**: Besu 25.3.0 có một số thay đổi so với các phiên bản trước. Các command dưới đây đã được cập nhật để hoạt động với phiên bản này.
>
> Hướng dẫn này giả định:
> - Repo mainchain NDAChain nằm tại `~/workspace/ndachain`
> - Repo sidechain Besu nằm tại `~/besu-sidechain`

#### Bước 0: Khởi động NDAChain mainchain (repo `ndachain`)

Từ thư mục `~/workspace/ndachain`, khởi động NDAChain với cấu hình có sẵn:

```bash
cd ~/workspace/ndachain

# Khởi động NDAChain validator node (RPC mặc định: http://localhost:8545)
docker compose -f docker-compose-validator.yml up -d
```

Sau khi start xong, kiểm tra:

```bash
docker compose -f docker-compose-validator.yml ps
curl -X POST http://localhost:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
```

#### Bước 1: Chuẩn bị thư mục

```bash
# Tạo thư mục cho sidechain
mkdir -p ~/besu-sidechain
cd ~/besu-sidechain

# Tạo cấu trúc thư mục
mkdir -p genesis validator-keys data logs scripts
```

#### Bước 2: Cài đặt dependencies

```bash
# Cài đặt Python libraries cần thiết để generate keys
pip3 install eth-keys eth-utils rlp
```

#### Bước 3: Tạo Validator Keys

Besu 25.3.0 không còn hỗ trợ `--generate-node-keys`. Sử dụng script sau để tạo keys:

```bash
# Tạo file generate-keys.sh
cat > scripts/generate-keys.sh << 'SCRIPT'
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
SCRIPT

chmod +x scripts/generate-keys.sh
./scripts/generate-keys.sh
```

Output sẽ hiển thị các validator addresses:
```
validator1: 0x...
validator2: 0x...
validator3: 0x...
validator4: 0x...
```

#### Bước 4: Tạo Genesis File (chưa có extraData)

Genesis file cho QBFT cần có `extraData` được encode đúng format. Để tránh lỗi format, ta tách làm 2 bước:

- Script `generate-genesis.sh`: tạo khung `genesis/genesis.json` (chưa có trường `extraData`)
- Dùng Besu CLI (`rlp encode --type=QBFT_EXTRA_DATA`) để sinh `extraData` rồi dán tay vào `genesis.json`

```bash
# Tạo file generate-genesis.sh
cat > scripts/generate-genesis.sh << 'SCRIPT'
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
    # TODO: Thêm extraData (QBFT RLP) thủ công sau khi dùng Besu CLI
    # "extraData": "0x...",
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
SCRIPT

chmod +x scripts/generate-genesis.sh
./scripts/generate-genesis.sh
```

#### Bước 5: Tạo Docker Compose cho Validator Nodes

```yaml
# docker-compose.yml
services:
  validator1:
    image: hyperledger/besu:25.3.0
    container_name: besu-sidechain-validator1
    hostname: validator1
    ports:
      - "18545:8545"
      - "40303:30303"
      - "19545:9545"
    volumes:
      - ./genesis:/config
      - ./validator-keys:/keys
      - ./data/validator1:/data
    command: >
      --genesis-file=/config/genesis.json
      --data-path=/data
      --node-private-key-file=/keys/validator1.key
      --rpc-http-enabled
      --rpc-http-host=0.0.0.0
      --rpc-http-port=8545
      --rpc-http-cors-origins="*"
      --host-allowlist="*"
      --p2p-enabled=true
      --p2p-host=0.0.0.0
      --p2p-port=30303
      --logging=INFO

  validator2:
    image: hyperledger/besu:25.3.0
    container_name: besu-sidechain-validator2
    hostname: validator2
    ports:
      - "18546:8545"
      - "40304:30303"
      - "19546:9545"
    volumes:
      - ./genesis:/config
      - ./validator-keys:/keys
      - ./data/validator2:/data
    command: >
      --genesis-file=/config/genesis.json
      --data-path=/data
      --node-private-key-file=/keys/validator2.key
      --rpc-http-enabled
      --rpc-http-host=0.0.0.0
      --rpc-http-port=8545
      --rpc-http-cors-origins="*"
      --host-allowlist="*"
      --p2p-enabled=true
      --p2p-host=0.0.0.0
      --p2p-port=30303
      --logging=INFO

  validator3:
    image: hyperledger/besu:25.3.0
    container_name: besu-sidechain-validator3
    hostname: validator3
    ports:
      - "18547:8545"
      - "40305:30303"
      - "19547:9545"
    volumes:
      - ./genesis:/config
      - ./validator-keys:/keys
      - ./data/validator3:/data
    command: >
      --genesis-file=/config/genesis.json
      --data-path=/data
      --node-private-key-file=/keys/validator3.key
      --rpc-http-enabled
      --rpc-http-host=0.0.0.0
      --rpc-http-port=8545
      --rpc-http-cors-origins="*"
      --host-allowlist="*"
      --p2p-enabled=true
      --p2p-host=0.0.0.0
      --p2p-port=30303
      --logging=INFO

  validator4:
    image: hyperledger/besu:25.3.0
    container_name: besu-sidechain-validator4
    hostname: validator4
    ports:
      - "18548:8545"
      - "40306:30303"
      - "19548:9545"
    volumes:
      - ./genesis:/config
      - ./validator-keys:/keys
      - ./data/validator4:/data
    command: >
      --genesis-file=/config/genesis.json
      --data-path=/data
      --node-private-key-file=/keys/validator4.key
      --rpc-http-enabled
      --rpc-http-host=0.0.0.0
      --rpc-http-port=8545
      --rpc-http-cors-origins="*"
      --host-allowlist="*"
      --p2p-enabled=true
      --p2p-host=0.0.0.0
      --p2p-port=30303
      --logging=INFO

networks:
  default:
    driver: bridge
```

> **Lưu ý về ports**:
> - Ports 18545-18548 cho RPC (tránh xung đột với NDAChain ở 8545)
> - Ports 40303-40306 cho P2P (tránh xung đột)
> - Nếu máy không có các services khác chiếm ports, có thể đổi về 8545-8548

#### Bước 6: Khởi động Network

```bash
# Pull Besu image trước
docker pull hyperledger/besu:25.3.0

# Xóa data cũ nếu có
rm -rf data/*

# Khởi động network
docker-compose up -d

# Kiểm tra logs
docker-compose logs -f

# Kiểm tra trạng thái
docker-compose ps
```

#### Bước 7: Verify Network

```bash
# Kiểm tra block number (Validator 1)
curl -X POST http://localhost:18545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

# Response:
# {"jsonrpc":"2.0","id":1,"result":"0x0"}

# Sau vài giây, block number sẽ tăng
curl -X POST http://localhost:18545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
# {"jsonrpc":"2.0","id":1,"result":"0x1"}
```

### 5.4 Troubleshooting

#### Lỗi thường gặp

**1. "Supplied file does not contain valid keyPair pair"**
- Nguyên nhân: Private key format sai
- Giải pháp: Đảm bảo key được lưu dưới dạng hex string (không phải binary hay PEM)

**2. "Expected current item to be a list, but it is" - Bft Extra Data required**
- Nguyên nhân: extraData trong genesis.json không đúng format
- Giải pháp: Chạy script generate-genesis.sh để tạo extraData đúng format RLP

**3. Port đã được sử dụng**
- Nguyên nhân: Các ports 8545, 30303 đã bị chiếm bởi services khác (NDAChain)
- Giải pháp: Đổi ports trong docker-compose.yml như ví dụ trên

**4. "Unknown options: --p2p-advertised-host, --p2p-discovery-enabled"**
- Nguyên nhân: Các options này không tồn tại trong Besu 25.3.0
- Giải pháp: Sử dụng `--p2p-enabled=true` thay vì `--p2p-enabled`

### 5.5 Cấu hình kết nối với NDAChain Mainnet

#### Bước 1: Cấu hình NDAChain Mainnet Node

Đảm bảo NDAChain node có RPC endpoint available (từ repo `~/workspace/ndachain`):

```bash
cd ~/workspace/ndachain
docker compose -f docker-compose-validator.yml up -d
```

RPC endpoint dùng cho bridge/relayer:

```
http://localhost:8545
```

#### Bước 2: Deploy Bridge Contracts

Trên cả hai chain (NDAChain và Sidechain):

```mermaid
flowchart TB
    subgraph NDAChain["NDAChain (Main - ChainId: 704)"]
        NDA_BC[Bridge Contract<br/>- Lock<br/>- Unlock]
        NDA_T[Token Contract<br/>- ERC20]
    end

    subgraph Side["Besu Sidechain (ChainId: 705)"]
        Side_BC[Bridge Contract<br/>- Mint<br/>- Burn]
        Side_T[Wrapped Token<br/>- ERC20]
    end

    subgraph Relayer["Relayer Network"]
        R[Event Listener<br/>Proof Generator<br/>Message Relay]
    end

    %% Forward: NDAChain -> Sidechain
    User1[User] -->|"1. lockTokens()"| NDA_BC
    NDA_BC -->|"2. Emit LockEvent"| R
    R -->|"3. Submit proof"| Side_BC
    Side_BC -->|"4. mint()"| Side_T
    Side_T -->|"5. receive wrapped tokens"| User1

    %% Backward: Sidechain -> NDAChain
    User2[User] -->|"1. burn()"| Side_BC
    Side_BC -->|"2. Emit BurnEvent"| R
    R -->|"3. Submit proof"| NDA_BC
    NDA_BC -->|"4. unlock()"| NDA_T
    NDA_T -->|"5. receive tokens"| User2
```

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title BridgeToken
 * @dev Token có thể bridge giữa các chain
 */
contract BridgeToken is ERC20, Ownable {
    address public bridge;

    modifier onlyBridge() {
        require(msg.sender == bridge, "Only bridge");
        _;
    }

    constructor(
        string memory name,
        string memory symbol,
        address _bridge
    ) ERC20(name, symbol) Ownable(msg.sender) {
        bridge = _bridge;
    }

    function mint(address to, uint256 amount) external onlyBridge {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyBridge {
        _burn(from, amount);
    }
}

/**
 * @title Bridge
 * @dev Bridge contract để lock/unlock tokens
 */
contract Bridge {
    uint256 public nonce;
    mapping(bytes32 => bool) public processedMessages;

    event TokensLocked(
        address indexed sender,
        address indexed token,
        uint256 amount,
        bytes32 destinationChainId,
        uint256 nonce
    );

    event TokensUnlocked(
        address indexed recipient,
        address indexed token,
        uint256 amount,
        bytes32 sourceChainId,
        uint256 nonce
    );

    function lockTokens(
        address token,
        uint256 amount,
        bytes32 destinationChainId
    ) external {
        // Lock tokens
        IERC20(token).transferFrom(msg.sender, address(this), amount);

        emit TokensLocked(
            msg.sender,
            token,
            amount,
            destinationChainId,
            ++nonce
        );
    }

    function unlockTokens(
        address recipient,
        address token,
        uint256 amount,
        bytes32 sourceChainId,
        uint256 sourceNonce,
        bytes32[] calldata proof
    ) external {
        bytes32 messageId = keccak256(
            abi.encode(recipient, token, amount, sourceChainId, sourceNonce)
        );

        require(!processedMessages[messageId], "Already processed");
        processedMessages[messageId] = true;

        IERC20(token).transfer(recipient, amount);

        emit TokensUnlocked(recipient, token, amount, sourceChainId, sourceNonce);
    }
}
```

#### Bước 3: Cấu hình Relayer

```javascript
// relayer/config.js
module.exports = {
    ndaChain: {
        chainId: 704,
        rpcUrl: process.env.NDA_RPC_URL || "http://localhost:8545",
        bridgeAddress: process.env.NDA_BRIDGE_ADDRESS
    },
    sidechain: {
        chainId: 705,
        // RPC của sidechain validator1 (repo ~/besu-sidechain)
        rpcUrl: process.env.SIDECHAIN_RPC_URL || "http://localhost:18545",
        bridgeAddress: process.env.SIDECHAIN_BRIDGE_ADDRESS
    },
    relayer: {
        privateKey: process.env.RELAYER_PRIVATE_KEY,
        confirmations: 6,
        pollingInterval: 15000
    }
};
```

### 5.6 Thêm Validator sau khi Network chạy

Để thêm validator mới vào mạng đang chạy:

```bash
# Bước 1: Tạo validator key mới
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

with open("validator-keys/validator5.key", "w") as f:
    f.write(private_key_bytes.hex())

with open("validator-keys/validator5.address", "w") as f:
    f.write("0x" + address.hex())

print(f"New validator address: 0x" + address.hex())
EOF

# Bước 2: Import validator key vào một validator đang chạy
# Sử dụng RPC call để add validator mới (nếu sử dụng validator contract)
# Hoặc restart tất cả validators với genesis mới có validator mới
```

### 5.7 Monitoring

```yaml
# prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'besu-validator'
    static_configs:
      - targets: ['localhost:8545']
```

```bash
# Run Prometheus
docker run -d \
  -p 9090:9090 \
  -v $(pwd)/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus
```

---

## 6. Tóm tắt

| Công nghệ | Recommendation | Lý do |
|-----------|---------------|-------|
| **Besu** | ✅ **Chọn** | Cùng tech stack, zero fee, enterprise-ready |
| Supernets | ⚠️ Cân nhắc | Có bridge nhưng khác tech stack |
| CDK | ❌ Không | Quá phức tạp cho use case này |
| Polygon Edge | ❌ Không | Đã archived |

---

## 7. Tham khảo

- [Hyperledger Besu Documentation](https://besu.hyperledger.org/)
- [Besu GitHub](https://github.com/hyperledger/besu)
- [NDAChain Technical Documentation](./NDA-CHAIN-TECHNICAL-DOCUMENTATION.md)

---

*Document Version: 1.1*
*Last Updated: 2026-03-12*
