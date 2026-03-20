# NDA Chain - Tài liệu Kỹ thuật Toàn diện

---

## Mục lục

1. [Giới thiệu](#1-giới-thiệu)
2. [Khái niệm cơ bản](#2-khái-niệm-cơ-bản)
3. [Cấu trúc thành phần](#3-cấu-trúc-thành-phần)
4. [Thông số kỹ thuật](#4-thông-số-kỹ-thuật)
5. [Cơ chế hoạt động](#5-cơ-chế-hoạt-động)
6. [Vai trò & Quyền hạn](#6-vai-trò--quyền-hạn)
7. [Hướng dẫn Triển khai](#7-hướng-dẫn-triển-khai)
8. [Điểm tích hợp](#8-điểm-tích-hợp)

---

## 1. GIỚI THIỆU

### 1.1 NDA Chain là gì?

**NDA Chain** là một **Permissioned Blockchain** (blockchain có quản lý quyền truy cập) được xây dựng trên nền tảng **Hyperledger Besu**.

| Đặc điểm | Mô tả |
|----------|-------|
| **Engine** | Hyperledger Besu (Ethereum client) |
| **Consensus** | QBFT (Quorum Byzantine Fault Tolerant) |
| **ChainId** | 704 |
| **Loại** | Private/Permissioned |
| **Native Token** | Không có |
| **Gas Fee** | Zero (min-gas-price = 0) |

### 1.2 So sánh các loại Blockchain

| Aspect | Public Chain | NDA Chain | Traditional DB |
|--------|---------------|------------|----------------|
| Ai tham gia? | Mọi người | Cần permission | 1 Organization |
| Identity | Pseudonymous | Identified | Known |
| Fee | Có | Không | Không |
| Speed | Chậm | Nhanh | Nhanh |
| Decentralization | Cao | Trung bình | Thấp |
| Governance | Token holders | Role-based | Admin |

### 1.3 Tại sao cần Permissioned Chain?

- **Kiểm soát ai tham gia**: Chỉ các organization được approve mới join
- **Biết ai là gì**: Identity thật, có trách nhiệm pháp lý
- **Không tốn phí**: Không cần token để trả phí gas
- **Nhanh hơn**: Không cần competition giữa validators
- **Compliance sẵn**: Phù hợp với quy định tài chính

---

## 2. KHÁI NIỆM CƠ BẢN

### 2.1 Shared Ledger

**Shared Ledger** (sổ cái chia sẻ) là một database được đồng bộ và chia sẻ giữa nhiều node trong mạng lưới.

```mermaid
flowchart TB
    subgraph SL["SHARED LEDGER"]
        direction TB
        B1["Block #1<br/>Tx #1: A → B transfer 100<br/>Tx #2: C → D transfer 50"]
        B2["Block #2<br/>..."]
        B3["Block #3<br/>..."]
    end

    V1["Validator Node 1"]
    V2["Validator Node 2"]
    V3["Validator Node 3"]

    SL --> V1
    SL --> V2
    SL --> V3
```

**Đặc điểm:**
- **Immutable**: Không thể sửa, chỉ thêm mới
- **Append-only**: Chỉ thêm transaction, không xóa
- **Consensus-based**: Nhiều validators phải đồng ý mới thêm
- **Transparent**: Mọi người đều thấy (với permission)
- **Auditable**: Theo dõi được ai làm gì, khi nào

### 2.2 Smart Contract

Smart Contract là các chương trình được deploy và chạy trên blockchain. Mọi node đều thực thi cùng một logic.

```mermaid
flowchart LR
    subgraph Traditional["TRADITIONAL"]
        direction TB
        A["System A<br/>+ Logic<br/>+ Ledger"]
        B["System B<br/>+ Logic<br/>+ Ledger"]
    end

    subgraph NDAChain["NDA CHAIN"]
        direction TB
        SL["SHARED LEDGER<br/>+ CONTRACTS<br/>(Logic tập trung)"]
    end

    A -.->|Khác nhau| B
    Traditional -->|Một nguồn thật duy nhất| NDAChain
```

### 2.3 Validator Node vs STEWARD

Đây là hai khái niệm **HOÀN TOÀN KHÁC NHAU**:

| Thuộc tính | STEWARD | VALIDATOR NODE |
|------------|---------|----------------|
| **Bản chất** | Account (ví) | Server/Máy tính |
| **Loại** | Logical (trừu tượng) | Physical (vật lý) |
| **Định danh** | 0x... (address) | IP:Port, Node ID |
| **Private Key** | Có (để ký giao dịch) | Không |
| **Quyền hạn** | Add/Remove Validator | Validate TX, Create Block |

```mermaid
flowchart TB
    subgraph Org["TỔ CHỨC/ORGANIZATION"]
        direction TB
        subgraph Steward["STEWARD (Account)"]
            direction TB
            S1["Address: 0xABC...123"]
            S2["Private Key: Lưu trong Wallet/HSM"]
        end

        Steward -->|"Điều khiển"| Node

        subgraph Node["VALIDATOR NODE (Server)"]
            direction TB
            N1["Besu Container"]
            N2["P2P Port: 30303, RPC Port: 8545"]
            N3["Node ID: 0xDEF...456"]
        end
    end
```

### 2.4 Các loại Transaction

| Loại TX | "to" | "data" | Mục đích |
|---------|------|--------|----------|
| **Simple Transfer** | 0xReceiver | 0x (rỗng) | Chuyển token (EOA → EOA) |
| **Contract Call** | 0xContract | 0xFuncSig + params | Gọi function trong contract |
| **Contract Deploy** | 0x0 (null) | bytecode | Tạo contract mới |

---

## 3. CẤU TRÚC THÀNH PHẦN

### 3.1 Kiến trúc tổng thể

```mermaid
flowchart TB
    subgraph App["APPLICATION LAYER"]
        A["DApps, Wallets, Frontend Apps, API Services"]
    end

    subgraph RPC["RPC API LAYER"]
        R["HTTP (8545) / WebSocket (8546)<br/>ETH, NET, WEB3, EEA, QBFT, PERM, DEBUG, TXPOOL, TRACE"]
    end

    subgraph Contracts["SMART CONTRACT LAYER"]
        direction TB
        RC["RoleControl<br/>0x...6666<br/>• TRUSTEE<br/>• STEWARD"]
        AC["AccountControl<br/>0x...8888<br/>• txAllowed<br/>• deploy"]
        VC["ValidatorControl<br/>0x...7777<br/>• addValidator<br/>• removeValid"]
        UC["UpgradeControl<br/>0x...9999<br/>• upgrade<br/>• migrate"]
        U["USER CONTRACTS<br/>ERC-20, ERC-721, Custom, Bridge..."]
    end

    subgraph Consensus["CONSENSUS LAYER (QBFT)"]
        direction TB
        V1["Validator 1<br/>(Node)"]
        V2["Validator 2<br/>(Node)"]
        V3["Validator 3<br/>(Node)"]
        V4["Validator 4<br/>(Node)"]
        L["Leader Round-Robin: 1→2→3→4→1→2→3→4...<br/>Block Time: 2 giây"]
    end

    subgraph Ledger["SHARED LEDGER"]
        L1["Block history (transactions)"]
        L2["Contract code"]
        L3["Account states (balances, nonces)"]
        L4["Storage (contract variables)"]
    end

    App -->|"JSON-RPC"| RPC
    RPC --> Contracts
    Contracts --> Consensus
    Consensus --> Ledger
```

### 3.2 Thư mục dự án

```
ndachain/
├── smart_contracts/           # Smart Contracts (Solidity)
│   ├── contracts/
│   │   ├── auth/            # RoleControl, AccountControl
│   │   ├── network/         # ValidatorControl
│   │   ├── upgrade/         # UpgradeControl
│   │   └── utils/
│   ├── scripts/             # Deployment scripts
│   │   └── tools/           # Validator management tools
│   ├── test/                # Test suites
│   ├── hardhat.config.ts    # Hardhat configuration
│   └── package.json
│
├── network/                  # Network Configuration
│   ├── config/
│   │   ├── besu/           # Besu node config
│   │   │   ├── config.toml
│   │   │   ├── genesis.json
│   │   │   ├── static-nodes.json
│   │   │   └── permissions_config.toml
│   │   ├── nodes/          # Validator keys
│   │   ├── grafana/        # Grafana dashboards
│   │   └── prometheus/     # Prometheus metrics
│   └── tools/               # Key generation tools
│
├── vdr/                     # Verifiable Data Registry SDK
│   ├── src/
│   │   ├── client/         # Web3 client
│   │   ├── contracts/      # Contract wrappers
│   │   └── ...
│   ├── uniffi/             # Rust bindings
│   └── wasm/               # WebAssembly outputs
│
├── docker-compose*.yml       # Docker deployment configs
├── setup-new-node.sh        # Script setup node mới
├── Dockerfile
└── README.md
```

### 3.3 Smart Contracts trong Genesis

4 contracts được deploy sẵn trong genesis block:

| Contract | Địa chỉ | Chức năng |
|----------|---------|-----------|
| **RoleControl** | `0x0000000000000000000000000000000000006666` | Quản lý vai trò (TRUSTEE, STEWARD) |
| **ValidatorControl** | `0x0000000000000000000000000000000000007777` | Quản lý danh sách validators |
| **AccountControl** | `0x0000000000000000000000000000000000008888` | Quản lý quyền transact & deploy |
| **UpgradeControl** | `0x0000000000000000000000000000000000009999` | Quản lý nâng cấp contracts |

---

## 4. THÔNG SỐ KỸ THUẬT

### 4.1 Chain Configuration

| Thông số | Giá trị | Mô tả |
|----------|---------|-------|
| **ChainId** | 704 | Định danh chain |
| **NetworkId** | 704 | Định danh network |
| **Consensus** | QBFT | Proof of Authority |
| **Block Time** | 2 giây | Thời gian tạo block |
| **Epoch Length** | 30,000 blocks | Reset validator list sau epoch |
| **Request Timeout** | 4 giây | Timeout nếu leader không propose |
| **Gas Limit** | 4,750,000 | Gas limit per block |
| **Min Gas Price** | 0 | Không phí giao dịch |
| **Max Validators** | 256 | Giới hạn số validators |

### 4.2 Smart Contracts

| Thông số | Giá trị |
|----------|---------|
| **Ngôn ngữ** | Solidity ^0.8.20 |
| **Framework** | Hardhat |
| **Pre-deployed Contracts** | 4 |
| **Contract Addresses** | 0x...6666, 0x...7777, 0x...8888, 0x...9999 |

### 4.3 Validators

| Thông số | Giá trị |
|----------|---------|
| **Min Validators** | 4 |
| **Consensus Threshold** | 2/3 votes |
| **Validator Selection** | Round-robin (QBFT) |
| **Validator Management** | On-chain (ValidatorControl) |
| **Key Type** | BLS (for signing) |

### 4.4 Roles

| Vai trò | Quyền hạn |
|---------|-----------|
| **TRUSTEE** | Admin cao nhất - deploy contracts, grant STEWARD |
| **STEWARD** | Operator - manage validators, approve proposals |
| **PARTICIPANT** | Regular user - transact, call contracts |

### 4.5 Infrastructure

| Thông số | Giá trị |
|----------|---------|
| **Docker Image** | hyperledger/besu:25.3.0+ |
| **P2P Ports** | 30301-30304 |
| **RPC HTTP** | 8545 |
| **RPC WebSocket** | 8546 |
| **Metrics** | 9545 |
| **OS Support** | Linux, macOS, Windows (Docker) |

### 4.6 Server Requirements

| Thông số | Minimum | Recommended |
|----------|---------|-------------|
| **CPU** | 2 cores | 4+ cores |
| **RAM** | 4 GB | 8+ GB |
| **Storage** | 100 GB SSD | 500 GB SSD |
| **OS** | Ubuntu 22.04 | Ubuntu 22.04 |

---

## 5. CƠ CHẾ HOẠT ĐỘNG

### 5.1 Transaction Flow

```mermaid
flowchart TB
    subgraph Step1["1. USER TẠO TRANSACTION"]
        T1["eth_sendTransaction({from, to, value, data})"]
    end

    subgraph Step2["2. GỬI ĐẾN RPC NODE"]
        T2a["Validate chữ ký"]
        T2b["Check balance (AccountControl)"]
        T2c["Add vào mempool"]
    end

    subgraph Step3["3. BROADCAST P2P"]
        T3["Gửi transaction đến tất cả validators"]
    end

    subgraph Step4["4. QBFT CONSENSUS"]
        T4a["Round N: Leader (V1) Propose Block"]
        T4b["Validators (V2,V3,V4) Vote"]
        T4c["2/3 threshold → Block Committed"]
    end

    subgraph Step5["5. EXECUTE & UPDATE STATE"]
        T5a["Update account balances (simple transfer)"]
        T5b["OR execute contract (contract call)"]
        T5c["OR create new contract (deploy)"]
    end

    subgraph Step6["6. RETURN RECEIPT"]
        T6["{status, blockHash, blockNumber, transactionHash}"]
    end

    Step1 --> Step2
    Step2 --> Step3
    Step3 --> Step4
    Step4 --> Step5
    Step5 --> Step6
```

### 5.2 QBFT Block Production
```mermaid
sequenceDiagram
    participant V1 as Val 1 (LEADER)
    participant V2 as Val 2
    participant V3 as Val 3
    participant V4 as Val 4

    Note over V1: ROUND 1<br/>Leader: V1
    V1->>V2: Propose Block
    V1->>V3: Propose Block
    V1->>V4: Propose Block
    V2->>V1: Vote
    V3->>V1: Vote
    V4->>V1: Vote
    V1->>V1: 2/3 threshold → Commit

    Note over V2: ROUND 2<br/>Leader: V2
    V2->>V1: Propose Block
    V2->>V3: Propose Block
    V2->>V4: Propose Block
    V1->>V2: Vote
    V3->>V2: Vote
    V4->>V2: Vote
    V2->>V2: 2/3 threshold → Commit

    Note over V3: ROUND 3<br/>Leader: V3
    V3->>V1: Propose Block
    V3->>V2: Propose Block
    V3->>V4: Propose Block
    V1->>V3: Vote
    V2->>V3: Vote
    V4->>V3: Vote
    V3->>V3: 2/3 threshold → Commit
```

### 5.3 Add Validator Flow

```mermaid
flowchart TD
    A["1. TỔ CHỨC MUỐN JOIN<br/>Gửi yêu cầu với Public Key, Node URL, Identity"]
    B["2. STEWARD TẠO PROPOSAL<br/>eth_sendTransaction to ValidatorControl"]
    C["3. PROPOSAL ĐƯỢC TẠO<br/>Status: Pending"]
    D["4. CÁC STEWARD KHÁC APPROVE<br/>Threshold reached (e.g., 3/5 stewards)"]
    E["5. AUTO EXECUTE<br/>validators[addr] = true"]
    F["6. NODE MỚI JOIN P2P<br/>Bắt đầu tham gia block production"]

    A --> B --> C --> D --> E --> F
```

### 5.4 Block Production Timing

```mermaid
gantt
    title Block Production Timeline
    dateFormat X
    axisFormat %s秒

    section Block #1
    Leader V1 Propose    : 0, 0.1
    Validate             : 0.1, 0.5
    Commit               : 0.5, 1.4

    section Block #2
    Leader V2 Propose    : 2, 2.1
    Validate             : 2.1, 2.5
    Commit               : 2.5, 3.4

    section Block #3
    Leader V3 Propose    : 4, 4.1
    Validate             : 4.1, 4.5
    Commit               : 4.5, 5.4
```

---

## 6. VAI TRÒ & QUYỀN HẠN

### 6.1 Role Permissions Matrix

| Action | Anonymous | Participant | Steward | Trustee |
|--------|----------|-------------|---------|---------|
| Read blockchain | ✓ | ✓ | ✓ | ✓ |
| Transfer token | | ✓ | ✓ | ✓ |
| Call contract | | ✓ | ✓ | ✓ |
| Deploy contract | | | | ✓ |
| Grant STEWARD | | | | ✓ |
| Add Validator | | | ✓ | ✓ |
| Remove Validator | | | ✓ | ✓ |
| Upgrade System | | | | ✓ |

### 6.2 Role Hierarchy

```mermaid
flowchart TB
    subgraph TRUSTEE["TRUSTEE (Admin)"]
        T["• Cao nhất trong hệ thống<br/>• Được phép DEPLOY contracts<br/>• Có thể assign STEWARD role<br/>• Quản lý system contracts<br/>• Có thể thay đổi permissions"]
    end

    subgraph STEWARD["STEWARD (Operator)"]
        S["• Operator - vận hành nodes<br/>• Có thể ADD/REMOVE validators<br/>• Cần approve proposals<br/>• Không được deploy contracts mới"]
    end

    subgraph PARTICIPANT["PARTICIPANT (User)"]
        P["• Transact<br/>• Call contracts<br/>• Read data"]
    end

    TRUSTEE -->|"Grant STEWARD"| STEWARD -->|"Transact"| PARTICIPANT
```

---

## 7. HƯỚNG DẪN TRIỂN KHAI

### 7.1 Bước 1: Chuẩn bị hạ tầng

```bash
# Cài đặt Docker
sudo apt update
sudo apt install docker.io docker-compose

# Kiểm tra
docker --version
docker-compose --version
```

### 7.2 Bước 2: Tạo Keys

```bash
# Tạo validator keys
./setup-new-node.sh
```

Output:
```
├── keys/
│   ├── validator1/
│   │   ├── key (private key)
│   │   ├── key.pub (public key)
│   │   └── password (encrypted)
│   └── ...
```

### 7.3 Bước 3: Cấu hình Genesis

`genesis.json`:
```json
{
  "config": {
    "chainId": 704,
    "qbft": {
      "epochlength": 30000,
      "blockperiodseconds": 2,
      "requesttimeoutseconds": 4,
      "validatorcontractaddress": "0x0000000000000000000000000000000000007777"
    }
  },
  "gasLimit": "0x487600",
  "coinbase": "0x0000000000000000000000000000000000000000"
}
```

### 7.4 Bước 4: Triển khai Smart Contracts

Compile & deploy 4 system contracts:
- RoleControl → 0x...6666
- ValidatorControl → 0x...7777
- AccountControl → 0x...8888
- UpgradeControl → 0x...9999

### 7.5 Bước 5: Chạy Docker Compose

```bash
# Local devnet với 4 validators
docker-compose -f docker-compose-local.yml up -d

# Hoặc single validator
docker-compose -f docker-compose-validator.yml up -d
```

### 7.6 Bước 6: Xác nhận Network hoạt động

```bash
# Check block number
curl -X POST http://localhost:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

# Response: {"jsonrpc":"2.0","id":1,"result":"0xa"}  → Block #10
```

---

## 8. ĐIỂM TÍCH HỢP

### 8.1 HTTP RPC APIs

| API | Methods |
|-----|---------|
| **ETH** | blockNumber, getBalance, getTransactionCount, sendTransaction, call, getBlockByNumber, getLogs |
| **NET** | version, peerCount |
| **WEB3** | clientVersion, sha3 |
| **DEBUG** | traceTransaction |
| **TXPOOL** | status |
| **PERM** | perm_addAccountsToWhitelist, perm_getAccountsWhitelist |
| **QBFT** | getValidators, proposeValidatorVote |

### 8.2 WebSocket Events

- Subscribe to new blocks
- Subscribe to pending transactions
- Contract events (logs)

### 8.3 Metrics Endpoint

```
http://localhost:9545/metrics
```

Metrics available:
- Block count
- Transaction count
- Peer count
- Gas usage

---

## TÓM TẮT

```mermaid
flowchart TB
    subgraph Info["NDA Chain = Permissioned Blockchain"]
        direction LR
        B[Besu Engine]
        Q[QBFT Consensus]
        S[4 System Contracts]
        G[No Gas Fees]
    end

    subgraph Tech["Technical Specs"]
        direction LR
        C[ChainId:704]
        R[Role-based Governance]
        V[On-chain Validator]
        D[Docker Deploy]
    end

    subgraph Model["MÔ HÌNH"]
        T[TRUSTEE] -->|Grant STEWARD| S2[STEWARD] -->|Add/Remove| VN[VALIDATOR NODES]
    end

    subgraph Consensus["CONSENSUS"]
        direction LR
        L[Round-robin leader] --> P[Propose] --> V2[Validate] --> VT[Vote] --> C2[Commit]
        L -->|Block time: 2s| T2[Timeout: 4s] -->|Threshold| T3[2/3]
    end

    subgraph Infra["INFRASTRUCTURE"]
        I[Docker | Besu | Prometheus/Grafana | JSON-RPC API]
    end
```

---

*Document Version: 1.0*
*Last Updated: 2026-03-10*
