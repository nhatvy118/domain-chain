# Besu Sidechain

Mạng blockchain sidechain dựa trên **Hyperledger Besu** với cơ chế đồng thuận **QBFT**, được thiết kế cho các ứng dụng enterprise.

## Tổng quan

| Thông số | Giá trị |
|----------|---------|
| Chain ID | 705 |
| Consensus | QBFT (Quorum Byzantine Fault Tolerance) |
| Block Period | 2 giây |
| Epoch Length | 30,000 blocks |
| Request Timeout | 4 giây |
| Gas Limit | 4,720,896 |
| Node Count | 4 validators |

## Cấu trúc thư mục

```
besu-sidechain/
├── docker-compose.yml      # Docker compose chạy 4 validators
├── genesis/
│   ├── genesis.json        # Genesis block config
│   └── static-nodes.json   # Danh sách enodes của các validator
├── validator-keys/         # Private keys của các validator
│   ├── validator1.key / validator1.address
│   ├── validator2.key / validator2.address
│   ├── validator3.key / validator3.address
│   └── validator4.key / validator4.address
├── scripts/
│   ├── generate-keys.sh       # Tạo validator key pairs
│   ├── generate-genesis.sh   # Tạo genesis.json
│   └── generate-static-nodes.sh # Tạo static-nodes.json
├── data/                   # Blockchain data của từng validator
│   ├── validator1/
│   ├── validator2/
│   ├── validator3/
│   └── validator4/
└── doc/                    # Tài liệu kỹ thuật
```

## Yêu cầu hệ thống

- **OS:** Linux / macOS (Docker Desktop)
- **Docker:** >= 20.10
- **Docker Compose:** >= 2.0
- **Python:** >= 3.8 (với thư viện `eth-keys`, `eth-utils`)

## Triển khai nhanh

### Bước 1: Cài đặt dependencies

```bash
# Cài đặt Docker (nếu chưa có)
sudo apt update && sudo apt install docker.io docker-compose
```

### Bước 2: Tạo Validator Keys

```bash
./scripts/generate-keys.sh
```

Output mẫu:
```
validator1: 0xc83d4486f306ff898807932586e15ff3938bf439
validator2: 0x6c1231b95d08f3adccf9869df66d2254ad49bbab
validator3: 0xd9b2204c816a9ba05d8c906b52d6e15bb7fc1967
validator4: 0x3a13834e96a384c01de5f72041e87693e7cd13fc
```

### Bước 3: Tạo Genesis Block

```bash
./scripts/generate-genesis.sh
```

Script này sẽ tự động:
1. Đọc validator addresses
2. Encode extraData (QBFT RLP) bằng Besu Docker image
3. Ghi genesis.json vào thư mục `genesis/`

**Lưu ý:** Nếu genesis.json chưa có `extraData`, chạy thủ công:

```bash
docker run --rm -v $PWD:/config hyperledger/besu:25.3.0 \
  rlp encode --from=/config/toEncode.json --type=QBFT_EXTRA_DATA
```

Sau đó copy output vào field `extraData` trong `genesis.json`.

File `toEncode.json` chứa danh sách validator addresses:

```json
[
  "0xc83d4486f306ff898807932586e15ff3938bf439",
  "0x6c1231b95d08f3adccf9869df66d2254ad49bbab",
  "0xd9b2204c816a9ba05d8c906b52d6e15bb7fc1967",
  "0x3a13834e96a384c01de5f72041e87693e7cd13fc"
]
```

### Bước 4: Tạo Static Nodes

```bash
./scripts/generate-static-nodes.sh
```

File `static-nodes.json` chứa danh sách enodes của 4 validators. Các node dùng static nodes để peer với nhau mà không cần discovery.

### Bước 5: Khởi chạy Network

```bash
# Build và chạy tất cả 4 validators
docker-compose up -d

# Hoặc chạy background
docker-compose up -d --build
```

### Bước 6: Xác nhận Network hoạt động

```bash
# Kiểm tra block number
curl -X POST http://localhost:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

# Response mẫu: {"jsonrpc":"2.0","id":1,"result":"0xa"} → Block #10
```

## Kiểm tra trạng thái

### Kiểm tra logs

```bash
# Logs của validator 1
docker logs -f besu-sidechain-validator1

# Logs của tất cả validators
docker-compose logs -f
```

### Kiểm tra peers

```bash
curl -X POST http://localhost:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"net_peerCount","params":[],"id":1}'
```

### Kiểm tra validators (trong mạng QBFT)

```bash
curl -X POST http://localhost:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"qbft_getValidatorsByBlockNumber","params":["latest"],"id":1}'
```

## RPC Endpoints

| Validator | RPC Port | P2P Port | Discovery Port |
|-----------|----------|----------|----------------|
| validator1 | 18545 | 40303 | 19545 |
| validator2 | 18546 | 40304 | 19546 |
| validator3 | 18547 | 40305 | 19547 |
| validator4 | 18548 | 40306 | 19548 |

Kết nối RPC:
```bash
# Validator 1
curl -X POST http://localhost:18545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'
```

## Dừng và dọn dẹp

```bash
# Dừng network
docker-compose down

# Dừng và xoá volumes (xoá toàn bộ blockchain data)
docker-compose down -v

# Xoá hoàn toàn và rebuild
docker-compose down -v --remove-orphans
docker-compose up -d --build
```

## Thêm Validator mới

### 1. Tạo key mới

```bash
python3 << 'EOF'
import os
from eth_keys import keys
from eth_utils import keccak

private_key_bytes = os.urandom(32)
private_key = keys.PrivateKey(private_key_bytes)
public_key = private_key.public_key
public_key_bytes = public_key.to_bytes()
keccak_hash = keccak(public_key_bytes)
address = keccak_hash[-20:]

N=5  # validator thứ 5
with open(f"validator-keys/validator{N}.key", "w") as f:
    f.write(private_key_bytes.hex())
with open(f"validator-keys/validator{N}.address", "w") as f:
    f.write("0x" + address.hex())
print(f"validator{N}: 0x" + address.hex())
EOF
```

### 2. Thêm vào docker-compose.yml

```yaml
  validator5:
    image: hyperledger/besu:25.3.0
    container_name: besu-sidechain-validator5
    hostname: validator5
    ports:
      - "18549:8545"
      - "40307:30303"
      - "19549:9545"
    volumes:
      - ./genesis:/config
      - ./validator-keys:/keys
      - ./data/validator5:/data
    networks:
      besu-sidechain:
        ipv4_address: 172.29.0.15
    command: >
      --genesis-file=/config/genesis.json
      --static-nodes-file=/config/static-nodes.json
      --discovery-enabled=false
      --data-path=/data
      --node-private-key-file=/keys/validator5.key
      --rpc-http-enabled
      --rpc-http-host=0.0.0.0
      --rpc-http-port=8545
      --rpc-http-cors-origins="*"
      --host-allowlist="*"
      --p2p-enabled=true
      --p2p-host=0.0.0.0
      --p2p-port=30303
      --logging=INFO
```

### 3. Thêm vào genesis extraData (提案vote qua QBFT)

Sau khi thêm validator mới vào `toEncode.json` và `static-nodes.json`, cập nhật lại genesis block.

## Khắc phục lỗi thường gặp

### Chain không produce blocks

```bash
# Kiểm tra logs
docker-compose logs validator1 | tail -50

# Đảm bảo tất cả 4 validators đều chạy
docker ps
```

### Peers không kết nối

```bash
# Kiểm tra static-nodes.json có đúng 4 enodes
cat genesis/static-nodes.json

# Kiểm tra mạng Docker
docker network inspect besu-sidechain
```

### Block stuck ở block 0

genesis.json chưa có `extraData` đúng. Chạy lại bước 3 (tạo genesis).

## Tham khảo

- [Hyperledger Besu Documentation](https://besu.hyperledger.org/)
- [QBFT Consensus Protocol](https://besu.hyperledger.org/public-mainnet/how-to/configure/consensus-mechanisms/qbft)
