# Hướng dẫn Triển khai Sidechain: Các Phương pháp và Kiến trúc

---

## Mục lục

1. [Tổng quan các phương pháp](#1-tổng-quan-các-phương-pháp)
2. [Từ đầu (From Scratch)](#2-từ-đầu-from-scratch)
3. [Sử dụng Blockchain Framework](#3-sử-dụng-blockchain-framework)
4. [Sử dụng Rollup Stack](#4-sử-dụng-rollup-stack)
5. [Sidechain as a Service (SaaS)](#5-sidechain-as-a-service-saas)
6. [So sánh các phương pháp](#6-so-sánh-các-phương-pháp)
7. [Khuyến nghị cho NDA Chain](#7-khuyến-nghị-cho-nda-chain)

---

## 1. Tổng quan các phương pháp

```mermaid
flowchart TB
    subgraph Methods["CÁC PHƯƠNG PHÁP TRIỂN KHAI SIDECHAIN"]

        subgraph Scratch["FROM SCRATCH"]
            S1[Custom Blockchain]
            S2[Besu]
            S3[Polygon Edge]
            S4[Substrate]
        end

        subgraph Frameworks["FRAMEWORKS"]
            F1[Arbitrum Orbit]
            F2[Optimism]
            F3[Base]
            F4[Polygon CDK]
        end

        subgraph SaaS["SaaS PLATFORMS"]
            A1[Alchemy Subnet]
            A2[Avalanche Subnet]
            A3[AWS Managed Blockchain]
            A4[Azure Blockchain Service]
        end

    end
```

| Phương pháp | Độ khó | Chi phí | Thời gian | Tuỳ biến |
|-------------|--------|---------|-----------|-----------|
| From Scratch | Cao | Cao | 3-6 tháng | Cao nhất |
| Framework | Trung bình | Trung bình | 1-2 tháng | Trung bình |
| Rollup Stack | Trung bình | Trung bình | 2-4 tuần | Trung bình |
| SaaS | Thấp | Cao | 1-2 tuần | Thấp |

---

## 2. Từ đầu (From Scratch)

Xây dựng hoàn toàn mới từ đầu với codebase Ethereum-compatible.

### 2.1 Sử dụng Besu (Hyperledger)

**Phù hợp cho:** Permissioned/Private sidechains, Enterprise

```mermaid
flowchart LR
    subgraph Besu["HYPERLEDGER BESU"]
        B1[Download Besu]
        B2[Configure Network]
        B3[Generate Keys]
        B4[Create Genesis]
        B5[Deploy Nodes]
        B6[Setup RPC]
    end

    B1 --> B2 --> B3 --> B4 --> B5 --> B6
```

**Bước triển khai:**

```bash
# 1. Cài đặt Besu
docker pull hyperledger/besu:25.3.0

# 2. Tạo thư mục cho node
mkdir -p besu-node/data
mkdir -p besu-node/keys

# 3. Tạo genesis file
cat > genesis.json << 'EOF'
{
  "config": {
    "chainId": 704,
    "qbft": {
      "epochlength": 30000,
      "blockperiodseconds": 2,
      "requesttimeoutseconds": 4
    }
  },
  "coinbase": "0x0000000000000000000000000000000000000000",
  "gasLimit": "0x487600"
}
EOF

# 4. Chạy Besu node
docker run -d \\
  --name besu-node \\
  -p 8545:8545 \\
  -p 30303:30303 \\
  -v $(pwd)/genesis.json:/config/genesis.json \\
  -v $(pwd)/data:/data \\
  hyperledger/besu:25.3.0 \\
  --genesis-file=/config/genesis.json \\
  --data-path=/data \\
  --rpc-http-enabled \\
  --rpc-http-cors-origins="*" \\
  --host-allowlist="*"
```

### 2.2 Sử dụng Polygon Edge

**Phù hợp cho:** EVM-compatible sidechains, developer-friendly

```mermaid
flowchart LR
    subgraph PolygonEdge["POLYGON EDGE"]
        PE1[Install polygon-edge]
        PE2[Initialize chain]
        PE3[Generate validators]
        PE4[Setup IBFT consensus]
        PE5[Start network]
    end
```

**Bước triển khai:**

```bash
# 1. Cài đặt Polygon Edge
go install github.com/0xPolygon/polygon-edge@latest

# 2. Khởi tạo chain mới
polygon-edge chain init

# 3. Generate validator keys
polygon-edge secrets init --data-dir validator-1

# 4. Chạy chain với IBFT consensus
polygon-edge server \\
  --data-dir ./node-1 \\
  --chain ./genesis.json \\
  --ibft \\
  --validator \\
  --rpc \
  --jsonrpc=true \\
  --libp2p 30301
```

### 2.3 Sử dụng Substrate (Polkadot)

**Phù hợp cho:** Custom runtime, parachains

```rust
// Ví dụ: Substrate Runtime Configuration
use frame_system::Config;

pub struct Runtime;
impl Config for Runtime {
    type AccountId = sp_runtime::AccountId32;
    type BlockNumber = u32;
    type Hash = sp_core::H256;
    // ... cấu hình thêm
}
```

**Ưu điểm:**
- Maximum tuỳ biến
- Performance cao
- Không phụ thuộc vào bên thứ ba

**Nhược điểm:**
- Độ khó cao
- Cần expertise về blockchain
- Thời gian phát triển lâu
- Maintenance effort lớn

---

## 3. Sử dụng Blockchain Framework

### 3.1 Rollup Stack (OP Stack / Arbitrum Orbit)

**Phù hợp cho:** Layer 2, EVM-compatible

```mermaid
flowchart TB
    subgraph OPStack["OP STACK ARCHITECTURE"]
        L1[("L1 (Ethereum)")]
        L2[("L2 (Your Chain)")]

        subgraph L2Comp["L2 Components"]
            Sequencer[Sequencer<br/>Sequences txs]
            Rollup[Rollup Node<br/>Derives L2 blocks]
            GasOracle[Gas Oracle<br/>Reports L1 costs]
            Batcher[Batcher<br/>Batches to L1]
        end

        L1 <-->|"L1 Cross Domain<br/>Messenger"| L2Comp
        L2Comp -->|"Publishes<br/>calldata"| L1
    end
```

**Triển khai OP Stack:**

```bash
# 1. Clone op-geth (L2 execution client)
git clone https://github.com/ethereum-optimism/op-geth.git
cd op-geth
make geth

# 2. Clone op-node (L2 consensus client)
git clone https://github.com/ethereum-optimism/op-node.git
cd op-node
make op-node

# 3. Tạo configuration
mkdir -p op-node/genesis
cat > op-node/genesis/l2.json << 'EOF'
{
  "l1": {
    "chainId": 1,
    "blockTime": 12
  },
  "l2": {
    "chainId": 420,
    "blockTime": 2
  },
  "startBlock": 0
}
EOF

# 4. Khởi chạy
./build/op-node --l1.rpc https://mainnet.infura.io \
  --l1.beacon https://mainnet.beaconchain \
  --l2.rpc http://localhost:8551 \
  --l2.engine http://localhost:8551 \
  --syncmode.execution
```

### 3.2 Arbitrum Orbit

```mermaid
flowchart LR
    subgraph Arbitrum["ARBITRUM ORBIT"]
        A1[Download Orbit SDK]
        A2[Configure Chain]
        A3[Deploy Contracts]
        A4[Launch Node]
    end
```

**Triển khai:**

```bash
# 1. Clone Arbitrum orbit setup
git clone https://github.com/OffchainLabs/orbit-setup-script.git
cd orbit-setup-script

# 2. Configure
cat > config.json << 'EOF'
{
  "parentChainId": 1,
  "chainId": 42161,
  "rollup": {
    "confirmPeriodBlocks": 50,
    "extraChallengeTimeBlocks": 100
  }
}
EOF

# 3. Deploy
./orbit deploy --config config.json
```

### 3.3 Polygon CDK (Chain Development Kit)

```bash
# 1. Cài đặt Polygon CDK
git clone https://github.com/0xPolygon/cdk.git
cd cdk

# 2. Configure
cat > .env << 'EOF'
L1_RPC_URL=https://mainnet.infura.io/v3/YOUR_KEY
L1_PRIVATE_KEY=0x...
CHAIN_ID=12345
EOF

# 3. Deploy
cdk deploy
```

---

## 4. Sử dụng Rollup Stack

### 4.1 So sánh các Rollup Stack

| Stack | Maintainer | DA Layer | Finality | EVM Compatible |
|-------|-----------|----------|----------|-----------------|
| **OP Stack** | Optimism Foundation | Ethereum | ~7 days | Yes |
| **Arbitrum** | Offchain Labs | Ethereum | ~7 days | Yes |
| **Polygon zkEVM** | Polygon | Ethereum | ~7 days | Yes |
| **Starknet** | StarkWare | Ethereum | ~7 days | Cairo |
| **zkSync** | Matter Labs | Ethereum | ~7 days | Yes (EVM) |

### 4.2 Cơ chế Validium

```mermaid
flowchart TB
    subgraph Validium["VALIDIUM ARCHITECTURE"]
        User[User] --> Sequencer
        Sequencer[Sequencer] --> Contract[On-chain<br/>Contract]
        Contract -->|"Verify proof"| ValidityProver[Validity<br/>Prover]
        DataAvailability[Data Availability<br/>Committee] -->|"Store data"| DA[DA Layer]

        Contract -->|"Submit<br/>state root"| L1[("L1<br/>Ethereum")]
    end
```

---

## 5. Sidechain as a Service (SaaS)

### 5.1 Alchemy Subnet

```javascript
// Alchemy Subnet API
const { Alchemy, Network } = require("alchemy-sdk");

const alchemy = new Alchemy({
  network: Network.SUBSTACK,
  apiKey: "your-api-key"
});

// Deploy subnet
await alchemy.nft.createSubnet({
  params: {
    subnetName: "My Subnet",
    minValidatorCount: 4,
    tokenSymbol: "TEST"
  }
});
```

### 5.2 Avalanche Subnet

```bash
# 1. Cài đặt Avalanche CLI
curl -sSfL https://install.avax.network | sh

# 2. Create subnet
avalanche subnet create mySubnet

# 3. Configure (EVM)
avalanche subnet configure mySubnet --vm evm

# 4. Deploy
avalanche subnet deploy mySubnet
```

### 5.3 AWS Managed Blockchain

```bash
# AWS CLI
aws managedblockchain create-network \
  --network-name "mySidechain" \
  --framework "HYPERLEDGER_FABRIC" \
  --framework-version "2.2" \
  --network-configuration '{"ThresholdAlgorithm":"MAJORITY","MemberConfigurationArn":"arn:aws:managedblockchain:..."}'
```

---

## 6. So sánh các phương pháp

### 6.1 Ma trận so sánh

```mermaid
flowchart LR
    subgraph Comparison["SO SÁNH PHƯƠNG PHÁP"]

        A[("FROM SCRATCH")]
        B[("FRAMEWORK")]
        C[("ROLLUP STACK")]
        D[("SaaS")]

        A -->|"Độ khó<br/>Cao"| A1[3-6 tháng]
        B -->|"Độ khó<br/>Trung bình"| B1[1-2 tháng]
        C -->|"Độ khó<br/>Trung bình"| C1[2-4 tuần]
        D -->|"Độ khó<br/>Thấp"| D1[1-2 tuần]

        A -->|"Tuỳ biến<br/>Cao nhất"| A2[Custom logic]
        B -->|"Tuỳ biến<br/>Trung bình"| B2[EVM + config]
        C -->|"Tuỳ biến<br/>Trung bình"| C2[Smart contracts]
        D -->|"Tuỳ biến<br/>Thấp"| D2[Limited]

        A -->|"Chi phí<br/>Cao"| A3[Infrastructure]
        B -->|"Chi phí<br/>Trung bình"| B3[Infrastructure]
        C -->|"Chi phí<br/>Trung bình"| C3[L1 costs]
        D -->|"Chi phí<br/>Cao (SaaS)"| D3[Subscription]
    end
```

### 6.2 Decision Tree

```mermaid
flowchart TD
    Start[Bạn cần gì?] --> Q1{Q1: Cần max<br/>customization?}
    Q1 -->|Yes| Q2{Q2: Có team<br/>blockchain<br/>expert?}
    Q2 -->|Yes| Scratch[From Scratch<br/>Besu/Polygon Edge]
    Q2 -->|No| Q3

    Q1 -->|No| Q3{Q3: Cần EVM<br/>compatible?}
    Q3 -->|Yes| Q4{Q4: Cần Layer 2<br/>security?}
    Q3 -->|No| Substrate[Substrate]

    Q4 -->|Yes| Rollup[Rollup Stack<br/>OP Stack/Arbitrum]
    Q4 -->|No| SaaS[SaaS Platform<br/>Alchemy/Avalanche]
```

---

## 7. Khuyến nghị cho NDA Chain

### 7.1 Phù hợp với NDA Chain

Dựa trên yêu cầu của NDA Chain (Permissioned, Enterprise, Besu-based):

```mermaid
flowchart TB
    subgraph Recommended["KHUYẾN NGHỊ CHO NDA CHAIN"]

        R1[("OPTION 1: Polygon Edge")]
        R2[("OPTION 2: Besu Extension")]
        R3[("OPTION 3: Arbitrum Orbit (Permissioned)")]

        R1 -->|"✓ EVM compatible"| R1A
        R1 -->|"✓ Permissioned"| R1B
        R1 -->|"✓ QBFT consensus"| R1C

        R2 -->|"✓ Native Besu"| R2A
        R2 -->|"✓ Same team"| R2B
        R2 -->|"✓ Enterprise"| R2C

        R3 -->|"✓ L2 security"| R3A
        R3 -->|"✓ Growing ecosystem"| R3B
        R3 -->|"✓ Permissioned mode"| R3C
    end
```

### 7.2 So sánh chi tiết cho NDA Chain

| Tiêu chí | Besu (Extend) | Polygon Edge | Arbitrum Orbit |
|----------|---------------|--------------|----------------|
| **Consensus** | QBFT (native) | IBFT | AnyTrust |
| **Permissioned** | Native | Via config | Orbit Chains |
| **Bridge** | Custom | Native | Native |
| **EVM** | Full | Full | Full |
| **Team expertise** | Same ecosystem | Different | Different |
| **Maintenance** | Low | Medium | Medium |
| **L1 Integration** | Flexible | Moderate | High |

### 7.3 Recommended Architecture cho NDA Chain

```mermaid
flowchart TB
    subgraph NDA["NDA CHAIN ECOSYSTEM"]

        L1[("L1: Ethereum / Mainnet")]

        subgraph Bridge["CROSS-CHAIN BRIDGE"]
            B1[Lock Contract<br/>on L1]
            B2[Relayer<br/>Network]
            B3[Mint Contract<br/>on NDA Chain]
        end

        NDA[("NDA CHAIN<br/>Sidechain")]

        subgraph NDAInternals["NDA CHAIN COMPONENTS"]
            N1[Validator Nodes<br/>Besu/QBFT]
            N2[RPC Layer]
            N3[System Contracts<br/>RoleControl<br/>AccountControl<br/>ValidatorControl]
            N4[Application Contracts<br/>Token Bridge<br/>DApps]
        end

        L1 <-->|"Lock/Unlock"| B1
        B1 <--> B2 <--> B3
        B3 <--> NDA

        NDA --> N1
        NDA --> N2
        NDA --> N3
        NDA --> N4
    end
```

### 7.4 Implementation Steps

**Bước 1: Chuẩn bị Infrastructure**
```bash
# 4+ validator nodes
# Minimum specs: 4 cores, 8GB RAM, 500GB SSD
# Network: P2P ports, RPC ports
```

**Bước 2: Deploy Bridge Contracts**
```solidity
// Simplified Bridge Contract
contract Bridge {
    mapping(address => mapping(uint256 => bool)) public processedNonces;

    function lockTokens(address token, uint256 amount) external {
        // Lock tokens on L1
        IERC20(token).transferFrom(msg.sender, address(this), amount);
        emit TokensLocked(msg.sender, token, amount);
    }

    function mintTokens(address token, address recipient, uint256 amount, uint256 nonce) external {
        require(!processedNonces[token][nonce], "Already processed");
        processedNonces[token][nonce] = true;

        IERC20(token).mint(recipient, amount);
        emit TokensMinted(recipient, token, amount, nonce);
    }
}
```

**Bước 3: Configure Relayer**
```javascript
const relayerConfig = {
  l1Rpc: process.env.L1_RPC,
  l2Rpc: process.env.L2_RPC,
  bridgeAddress: "0x...",
  relayerPrivateKey: process.env.RELAYER_KEY,
  confirmations: 12
};
```

**Bước 4: Test và Launch**
```bash
# Testnet validation
# Security audit
# Mainnet deployment
# Monitoring setup
```

---

## Tóm tắt

| Phương pháp | Khi nào sử dụng |
|-------------|-----------------|
| **From Scratch (Besu)** | Team có blockchain expertise, cần full control |
| **Polygon Edge** | Cần nhanh, EVM-compatible, developer-friendly |
| **Rollup Stack** | Cần L2 security, Ethereum integration |
| **SaaS** | Cần nhanh nhất, ít maintenance |

**Khuyến nghị cho NDA Chain:**
- **Best choice:** Polygon Edge hoặc Besu Extension
- **Alternative:** Arbitrum Orbit cho L2 integration
- **Key consideration:** Permissioned support, consensus compatibility

---

## Nguồn tham khảo

- [Hyperledger Besu Documentation](https://besu.hyperledger.org/)
- [Polygon Edge Documentation](https://docs.polygon.technology/edge/)
- [OP Stack Documentation](https://stack.optimism.io/)
- [Arbitrum Orbit Documentation](https://docs.arbitrum.io/orbit/overview)
- [Polygon CDK](https://polygon.technology/polygon-cdk)

---

*Document Version: 1.0*
*Last Updated: 2026-03-11*
