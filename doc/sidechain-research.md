# Nghiên cứu Sidechain: Khái niệm, Mục đích và Kiến trúc Tổng quát

---

## Mục lục

1. [Giới thiệu](#1-giới-thiệu)
2. [Sidechain là gì?](#2-sidechain-là-gì)
3. [Mục đích ra đời](#3-mục-đích-ra-đời)
4. [Sự khác biệt với Main Chain](#4-sự-khác-biệt-với-main-chain)
5. [Kiến trúc Tổng quát](#5-kiến-trúc-tổng-quát)
6. [Cơ chế Two-Way Peg](#6-cơ-chế-two-way-peg)
7. [Các loại Sidechain](#7-các-loại-sidechain)
8. [So sánh với Layer 2](#8-so-sánh-với-layer-2)
9. [Tóm tắt](#9-tóm-tắt)

---

## 1. Giới thiệu

Tài liệu này trình bày nghiên cứu về **sidechain** - một khái niệm quan trọng trong hệ sinh thái blockchain. Nội dung bao gồm định nghĩa, mục đích ra đời, sự khác biệt giữa sidechain và chain chính (main chain), cùng sơ đồ kiến trúc tổng quát.

---

## 2. Sidechain là gì?

### 2.1 Định nghĩa

**Sidechain** (chuỗi bên) là một blockchain độc lập chạy song song với main chain (chuỗi chính) và có khả năng tương tác với main chain thông qua cơ chế kết nối hai chiều (two-way peg).

Nói cách khác, sidechain là một blockchain riêng biệt nhưng được "gắn" vào main chain, cho phép tài sản và dữ liệu di chuyển giữa hai chuỗi một cách an toàn.

```mermaid
flowchart LR
    subgraph Main["MAIN CHAIN"]
        M[Blockchain chính<br/>ví dụ: Ethereum]
    end

    subgraph Side["SIDECHAIN"]
        S1[Sidechain A<br/>DeFi]
        S2[Sidechain B<br/>Gaming]
        S3[Sidechain C<br/>Enterprise]
    end

    M <-->|"Two-Way Peg"| S1
    M <-->|"Two-Way Peg"| S2
    M <-->|"Two-Way Peg"| S3
```

### 2.2 Đặc điểm cốt lõi

| Đặc điểm | Mô tả |
|----------|-------|
| **Độc lập** | Có blockchain riêng, consensus riêng, validator riêng |
| **Kết nối** | Giao tiếp với main chain qua cơ chế two-way peg |
| **Tương thích** | Thường tương thích với EVM (Ethereum Virtual Machine) |
| **Tuỳ biến** | Có thể có thông số kỹ thuật riêng (block time, gas limit, quyền truy cập) |

---

## 3. Mục đích ra đời

Sidechain ra đời để giải quyết các hạn chế của main chain trong nhiều tình huống cụ thể:

### 3.1 Mở rộng quy mô (Scalability)

Main chain như Ethereum thường phải hy sinh decentralization để đạt throughput cao. Sidechain cho phép:

- **Xử lý giao dịch riêng biệt**: Các giao dịch không làm tắc nghẽn main chain
- **Block time nhanh hơn**: Có thể giảm block time xuống vài mili giây
- **Gas fee thấp hơn**: Phí giao dịch trên sidechain thường rẻ hơn đáng kể

```mermaid
flowchart LR
    subgraph Before["KHÔNG CÓ SIDECHAIN"]
        direction TB
        T1[Giao dịch 1] -->|chờ| M[Main Chain]
        T2[Giao dịch 2] -->|chờ| M
        T3[Giao dịch 3] -->|chờ| M
        T4[Giao dịch N] -->|chờ| M
    end

    subgraph After["CÓ SIDECHAIN"]
        direction TB
        T1A[Giao dịch 1] --> S1[Sidechain A]
        T2A[Giao dịch 2] --> S2[Sidechain B]
        T3A[Giao dịch 3] --> S3[Sidechain C]
        M2[Main Chain] <--> S1
        M2 <--> S2
        M2 <--> S3
    end
```

### 3.2 Thử nghiệm tính năng mới

- Triển khai các tính năng thử nghiệm mà không ảnh hưởng đến main chain
- Thử nghiệm smart contract mới trong môi trường an toàn
- Đánh giá các cơ chế consensus mới

### 3.3 Phân tách mạng lưới (Network Segmentation)

- Tạo các blockchain riêng cho từng use case cụ thể (DeFi, Gaming, Supply Chain...)
- Các tổ chức có thể chạy private sidechain cho nội bộ
- Duy trì quyền riêng tư cho các giao dịch nhạy cảm

### 3.4 Tương thích và di chuyển

- Hỗ trợ các token không tương thích với main chain gốc
- Cho phép di chuyển tài sản giữa các blockchain khác nhau
- Duy trì khả năng tương thích ngược khi nâng cấp

---

## 4. Sự khác biệt với Main Chain

### 4.1 So sánh các thuộc tính

| Thuộc tính | Main Chain | Sidechain |
|------------|------------|-----------|
| **Quyền truy cập** | Thường Public (ai cũng join được) | Có thể Public hoặc Permissioned |
| **Consensus** | Thường PoW, PoS | Đa dạng (PoA, PBFT, QBFT...) |
| **Bảo mật** | Phụ thuộc vào toàn bộ network | Bảo mật riêng hoặc shared |
| **Block time** | Thường 12-15 giây (Ethereum) | Có thể nhanh hơn (1-2 giây) |
| **Gas fee** | Thường cao (congestion) | Thấp hơn đáng kể |
| **Data availability** | Luôn có sẵn | Có thể bị pruning |
| **Finality** | Thường >12 phút (finality) | Nhanh hơn |
| **State** | Full state luôn có | Có thể tối ưu storage |

### 4.2 Sự khác biệt về mô hình bảo mật

```mermaid
flowchart TB
    subgraph MainChain["MAIN CHAIN"]
        direction TB
        M1[Hàng nghìn Validator/Miner<br/>toàn cầu]
        M2[Chi phí tấn công 51%<br/>CỰC KỲ CAO]
        M3[Decentralization cao<br/>Performance thấp hơn]
    end

    subgraph Sidechain["SIDECHAIN"]
        direction TB
        S1[Số lượng Validator<br/>HẠN CHẾ]
        S2[Consensus nhẹ hơn<br/>PoA, QBFT...]
        S3[Performance cao hơn<br/>Bảo mật thấp hơn]
    end
```

**Main Chain:**
- Bảo mật bởi hàng nghìn validator/miner trên toàn cầu
- Chi phí tấn công 51% cực kỳ cao
- Decentralization cao nhưng performance thấp hơn

**Sidechain:**
- Bảo mật bởi số lượng validator hạn chế hơn
- Có thể sử dụng consensus nhẹ hơn (PoA, QBFT...)
- Trade-off: Performance cao hơn nhưng bảo mật thấp hơn

---

## 5. Kiến trúc Tổng quát

### 5.1 Sơ đồ hệ sinh thái

```mermaid
flowchart TB
    subgraph Ecosystem["BLOCKCHAIN ECOSYSTEM WITH SIDECHAINS"]
        MC[("MAIN CHAIN<br/>(e.g., Ethereum)")] -->|"Two-Way Peg"| B[("CROSS-CHAIN<br/>BRIDGE")]

        B -->|"DeFi<br/>High TVL"| SA[("SIDECHAIN A")]
        B -->|"Gaming<br/>NFT<br/>Low Fee"| SB[("SIDECHAIN B")]
        B -->|"Enterprise<br/>Private<br/>Permissioned"| SC[("SIDECHAIN C")]
    end
```

### 5.2 Kiến trúc chi tiết của Sidechain

```mermaid
flowchart TB
    subgraph App["APPLICATION LAYER"]
        A[DApps<br/>Wallets<br/>User Interfaces<br/>API Services]
    end

    subgraph RPC["RPC API LAYER"]
        R[Standard Ethereum APIs<br/>Custom Sidechain APIs]
    end

    subgraph Contracts["SMART CONTRACT LAYER"]
        direction LR
        BC[Bridge Contracts<br/>(Peg)]
        TC[Token Contracts<br/>(ERC-20/721)]
        AC[Application Contracts]
    end

    subgraph Consensus["CONSENSUS LAYER"]
        V[Validator Set<br/>PoA, PBFT, QBFT, PoS...]
    end

    subgraph Storage["STORAGE LAYER"]
        S[Block Data<br/>State Database<br/>Transaction History]
    end

    A -->|"JSON-RPC"| R
    R --> Contracts
    Contracts --> Consensus
    Consensus --> Storage
```

### 5.3 Kiến trúc Three-Layer

```mermaid
flowchart TB
    subgraph Layer1["LAYER 1 - MAIN CHAIN"]
        L1[Native Token<br/>Full State<br/>High Security<br/>Global Consensus]
    end

    subgraph Bridge["CROSS-CHAIN LAYER"]
        BR[Bridge Contracts<br/>Relayers<br/>Validators<br/>Proof Verification]
    end

    subgraph Layer2["LAYER 2 / SIDECHAIN"]
        L2[Application-specific<br/>Custom Consensus<br/>Low Fees<br/>Fast Finality]
    end

    L1 <-->|"Lock/Mint<br/>Burn/Release"| BR
    BR <-->|"Message Relay<br/>Proof"| L2
```

---

## 6. Cơ chế Two-Way Peg

Two-way peg là cơ chế cho phép tài sản di chuyển hai chiều giữa main chain và sidechain.

### 6.1 Forward Peg (Main → Sidechain)

```mermaid
sequenceDiagram
    participant User as User
    participant Main as Main Chain<br/>Bridge Contract
    participant Relayer as Relayer/Federation
    participant Side as Sidechain<br/>Bridge Contract

    User->>Main: 1. Lock tokens<br/>(lock(token, amount))
    Note over Main: Wait for confirmations<br/>(6-12 blocks)
    Main->>Relayer: 2. Notify lock transaction
    Relayer->>Relayer: 3. Validate & Sign
    Relayer->>Side: 4. Relay message + proof
    Side->>Side: 5. Verify proof
    Side->>User: 6. Mint wrapped tokens
```

**Các bước chi tiết:**
1. User lock token trên main chain (Bridge Contract)
2. Đợi xác nhận (6-12 blocks) để đảm bảo an toàn
3. Relayer/Federation xác thực và ký xác nhận
4. Gửi message + proof sang sidechain
5. Bridge trên sidechain verify proof và mint wrapped tokens
6. User nhận token trên sidechain

### 6.2 Backward Peg (Sidechain → Main)

```mermaid
sequenceDiagram
    participant User as User
    participant Side as Sidechain<br/>Bridge Contract
    participant Relayer as Relayer/Federation
    participant Main as Main Chain<br/>Bridge Contract

    User->>Side: 1. Burn tokens<br/>(burn(token, amount))
    Note over Side: Wait for confirmations
    Side->>Relayer: 2. Emit burn event
    Relayer->>Relayer: 3. Observe & Validate
    Relayer->>Main: 4. Relay message + proof
    Main->>Main: 5. Verify proof
    Main->>User: 6. Release locked tokens
```

**Các bước chi tiết:**
1. User burn token trên sidechain
2. Đợi xác nhận trên sidechain
3. Relayer quan sát và xác thựa burn event
4. Gửi proof về main chain
5. Bridge trên main chain verify proof
6. Giải phóng token đã lock
7. User nhận token trên main chain

### 6.3 Tổng quan Two-Way Peg

```mermaid
flowchart LR
    subgraph Forward["FORWARD PEG<br/>Main → Sidechain"]
        F1[Lock tokens<br/>on Main] --> F2[Wait<br/>Confirmations] --> F3[Relayer<br/>Validates] --> F4[Mint wrapped<br/>on Sidechain]
    end

    subgraph Backward["BACKWARD PEG<br/>Sidechain → Main"]
        B1[Burn tokens<br/>on Sidechain] --> B2[Wait<br/>Confirmations] --> B3[Relayer<br/>Validates] --> B4[Release locked<br/>on Main]
    end
```

### 6.4 Bridge Smart Contract Architecture

Để đảm bảo tính minh bạch, Bridge Smart Contract được thiết kế với các thành phần sau:

```mermaid
flowchart TB
    subgraph BridgeContract["BRIDGE SMART CONTRACT"]
        direction TB

        subgraph Core["CORE FUNCTIONS"]
            L[Lock<br/>Unlock]
            M[Mint<br/>Burn]
        end

        subgraph Security["SECURITY LAYER"]
            A[Access Control<br/>Only relayer]
            V[Verification<br/>Merkle Proof]
            T[Time Lock<br/>Delay period]
        end

        subgraph Transparency["TRANSPARENCY"]
            E[Events<br/>Full history]
            A2[Audit Trail<br/>All actions]
            S[State Root<br/>Public verification]
        end

        Core --> Security --> Transparency
    end
```

### 6.5 Smart Contract Components

```solidity
// Bridge Contract Interface
interface IBridge {
    // Events for transparency - anyone can listen
    event TokensLocked(
        address indexed sender,
        address indexed token,
        uint256 amount,
        bytes32 destinationChainId,
        uint256 nonce,
        uint256 timestamp
    );

    event TokensUnlocked(
        address indexed recipient,
        address indexed token,
        uint256 amount,
        uint256 sourceNonce,
        bytes32 sourceChainId
    );

    event RelayExecuted(
        bytes32 indexed messageId,
        bool success,
        bytes returnData
    );

    // View functions for transparency
    function lockedAmount(address token, address user) external view returns (uint256);
    function pendingTransfers(uint256 nonce) external view returns (bool);
    function relayerSet(address relayer) external view returns (bool);
    function messageHistory(bytes32 messageHash) external view returns (bool);
}
```

### 6.6 Tính minh bạch (Transparency)

Bridge Smart Contract đảm bảo tính minh bạch qua các cơ chế sau:

```mermaid
flowchart TB
    subgraph Transparency["CƠ CHẾ TÍNH MINH BẠCH"]

        subgraph Events["1. EVENTS (Sự kiện công khai)"]
            E1[Every action<br/>logged as event]
            E2[Indexable fields<br/>for searching]
            E3[Timestamp<br/>included]
        end

        subgraph Verification["2. VERIFICATION (Xác minh)"]
            V1[Merkle Proof<br/>verification]
            V2[Message hashing<br/>for integrity]
            V3[State root<br/>publication]
        end

        subgraph Audit["3. AUDIT TRAIL (Lịch sử)"]
            A1[All transfers<br/>traceable]
            A2[Sequential nonces<br/>prevents replay]
            A3[Source/dest<br/>chain tracking]
        end

        subgraph Public["4. PUBLIC STATE"]
            P1[Locked amounts<br/>viewable]
            P2[Relayer list<br/>verifiable]
            P3[Contract code<br/>on-chain]
        end

    end
```

**Các cơ chế chi tiết:**

| Cơ chế | Mô tả | Ai có thể kiểm tra |
|--------|-------|---------------------|
| **Events** | Mọi action đều emit event | Bất kỳ ai |
| **Merkle Proof** | Verify cross-chain message | Bất kỳ ai |
| **Sequential Nonces** | Ngăn replay attack | Hệ thống tự động |
| **Time Lock** | Delay trước khi execute | Người dùng |
| **Multi-relayer** | Nhiều relayer xác nhận | Hệ thống |

### 6.7 Luồng xác minh tính minh bạch (Verification Flow)

```mermaid
sequenceDiagram
    participant User as User
    participant MainBC as Main Chain<br/>Bridge Contract
    participant Relayer as Relayer Network
    participant Anyone as Anyone<br/>(Verifier)

    Note over Anyone: 1. OBSERVE - Listen to events
    MainBC->>MainBC: 2. Emit LockEvent<br/>(token, amount, nonce, dest)
    MainBC-->>Anyone: Event broadcasted

    Note over Anyone: 2. VERIFY - Check event exists
    Anyone->>MainBC: 3. Query getLockedAmount()
    MainBC-->>Anyone: Return locked amount

    Note over Anyone: 3. PROVE - Generate Merkle proof
    Relayer->>Anyone: 4. Provide Merkle proof

    Note over Anyone: 4. VALIDATE - Verify onsidechain
    Anyone->>Anyone: 5. Verify proof<br/>hashes match
    Anyone-->>User: 5. Verified! ✓
```

### 6.8 Merkle Proof Verification

```mermaid
flowchart TB
    subgraph MerkleTree["MERKLE TREE STRUCTURE"]
        direction TB
        Root["Root Hash<br/>0x1234...abcd"]
        Root --> L["Left: Hash(A+B)"]
        Root --> R["Right: Hash(C+D)"]
        L --> A["Leaf A<br/>TokenLock"]
        L --> B["Leaf B<br/>Nonce"]
        R --> C["Leaf C<br/>Recipient"]
        R --> D["Leaf D<br/>Amount"]
    end

    subgraph Verify["VERIFICATION PROCESS"]
        V1[User has:<br/>Leaf + Proof]
        V2[Calculate:<br/>hash(Leaf, proof path)]
        V3[Compare with<br/>stored Root]
        V4[Match = Valid<br/>Mismatch = Invalid]
    end
```

**Smart Contract Verification Code:**

```solidity
contract MerkleVerifier {
    function verifyProof(
        bytes32 root,
        bytes32[] memory proof,
        bytes32 leaf
    ) public pure returns (bool) {
        bytes32 computedHash = leaf;

        for (uint i = 0; i < proof.length; i++) {
            if (computedHash < proof[i]) {
                computedHash = keccak256(
                    abi.encodePacked(computedHash, proof[i])
                );
            } else {
                computedHash = keccak256(
                    abi.encodePacked(proof[i], computedHash)
                );
            }
        }

        return computedHash == root;
    }

    function processMessage(
        bytes32 messageId,
        address recipient,
        address token,
        uint256 amount,
        bytes32[] calldata proof,
        bytes32 root
    ) external {
        // Verify message hasn't been processed
        require(!messageHistory[messageId], "Already processed");

        // Build leaf hash
        bytes32 leaf = keccak256(
            abi.encode(messageId, recipient, token, amount)
        );

        // Verify Merkle proof
        require(verifyProof(root, proof, leaf), "Invalid proof");

        // Mark as processed
        messageHistory[messageId] = true;

        // Execute
        IERC20(token).transfer(recipient, amount);

        emit MessageProcessed(messageId, true);
    }
}
```

### 6.9 Time Lock & Challenge Period

Để tăng tính minh bạch và an toàn:

```mermaid
sequenceDiagram
    participant User as User
    participant Contract as Bridge Contract
    participant Relayer as Relayer
    participant Anyone as Community

    User->>Contract: Initiate cross-chain transfer
    Contract->>Contract: Record with pending status
    Contract-->>Anyone: Emit PendingEvent

    Note over Anyone: CHALLENGE PERIOD (e.g., 30 minutes)
    Anyone->>Contract: Can verify all parameters
    Anyone->>Anyone: Monitor for anomalies

    alt No challenges
        Relayer->>Contract: Execute after delay
        Contract->>User: Transfer completed
    else Challenge raised
        Anyone->>Contract: Raise challenge
        Contract->>Admin: Pause and investigate
    end
```

**Time Lock Parameters:**

| Tham sả | Giá trị đề xuất | Mục đích |
|---------|-----------------|----------|
| **Challenge Period** | 30 phút - 24 giờ | Thời gian để community kiểm tra |
| **Min Confirmations** | 6-12 blocks | Đảm bảo finality |
| **Max Amount** | Token-dependent | Giới hạn rủi ro |
| **Relayer Threshold** | 2/3 or more | Multi-party verification |

### 6.10 Public Dashboard & Monitoring

```mermaid
flowchart LR
    subgraph Dashboard["PUBLIC DASHBOARD"]

        subgraph Metrics["KEY METRICS"]
            M1[Total Value Locked<br/>TVL]
            M2[Daily Volume]
            M3[Success Rate]
            M4[Avg. Completion Time]
        end

        subgraph Monitoring["REAL-TIME MONITORING"]
            M5[Pending Transfers]
            M6[Relayer Status]
            M7[Challenge Status]
            M8[Gas Costs]
        end

        subgraph History["HISTORY"]
            H1[All Time Locks]
            H2[All Unlocks]
            H3[Failed Transactions]
        end

    end
```

**Các metrics công khai:**

- **TVL (Total Value Locked)**: Tổng giá trị đang lock trong bridge
- **Volume**: Khối lượng giao dịch theo thời gian
- **Success Rate**: Tỷ lệ giao dịch thành công
- **Pending**: Số giao dịch đang chờ xử lý
- **Relayer Performance**: Thời gian phản hồi của từng relayer

---

## 7. Các loại Sidechain

### 7.1 Phân loại theo cơ chế kết nối

| Loại | Mô tả | Ưu điểm | Nhược điểm |
|------|-------|---------|------------|
| **Federated (Liên đoàn)** | Các node được chọn xác nhận giao dịch cross-chain | Nhanh, ít phí | Phụ thuộc vào liên đoàn |
| **SPV (Simplified Payment Verification)** | Sử dụng proof từ sidechain để xác nhận | Phi tập trung hơn | Phức tạp, độ trễ cao |
| **Drivechain** | Miner main chain xác nhận sidechain | Full decentralization | Chưa được deploy rộng rãi |
| **Plasma** | Sử dụng Merkle tree để rollup | Scalability cao | Phức tạp về mặt kỹ thuật |

```mermaid
flowchart TB
    subgraph Connection["PHÂN LOẠI THEO CƠ CHẾ KẾT NỐI"]
        F[Federated<br/>Liên đoàn] -->|"Nhanh, ít phí"| R[Requires trusted nodes]
        SPV[SPV] -->|"Phi tập trung"| C[Phức tạp]
        D[Drivechain] -->|"Decentralization"| ND[Not widely deployed]
        P[Plasma] -->|"Scalability cao"| X[Phức tạp về kỹ thuật]
    end
```

### 7.2 Phân loại theo quyền truy cập

```mermaid
flowchart TB
    subgraph Access["PHÂN LOẠI THEO QUYỀN TRUY CẬP"]
        Public[Public Sidechain<br/>Ai cũng join] --> EG1[Polygon PoS<br/>Gnosis Chain]
        Perm[Permissioned Sidechain<br/>Cần permission] --> EG2[NDA Chain<br/>Hyperledger Besu]
        Priv[Private Sidechain<br/>Chỉ 1 org] --> EG3[Enterprise<br/>Internal chains]
    end
```

| Loại | Mô tả | Ví dụ |
|------|-------|-------|
| **Public Sidechain** | Ai cũng có thể tham gia | Polygon PoS, Gnosis Chain |
| **Permissioned Sidechain** | Cần permission để join | NDA Chain (Hyperledger Besu) |
| **Private Sidechain** | Chỉ một tổ chức vận hành | Enterprise internal chains |

---

## 8. So sánh với Layer 2

| Khía cạnh | Sidechain | Rollup (L2) | Plasma |
|-----------|-----------|-------------|--------|
| **Data availability** | On-chain (fully) | On-chain (compressed) | Off-chain |
| **Security** | Independent | Shared with L1 | Shared with L1 |
| **Finality** | Own consensus | L1 finality | Challenge period |
| **Exit mechanism** | Bridge | Fraud/Validity proof | Challenge period |
| **Use case** | App-specific chain | EVM scaling | High-frequency |

```mermaid
flowchart LR
    subgraph L1["LAYER 1 - MAIN CHAIN"]
        L[Full Security<br/>Global Consensus]
    end

    subgraph L2Sol["LAYER 2 SOLUTIONS"]
        direction TB
        S[Sidechain<br/>Independent]
        R[Rollup<br/>L1 Security]
        P[Plasma<br/>L1 Security]
    end

    L -->|"Security"| S
    L -->|"Security shared"| R
    L -->|"Security shared"| P
```

---

## 9. Tóm tắt

```mermaid
flowchart TB
    subgraph Summary["TÓM TẮT"]
        direction TB
        def[Sidechain = Blockchain độc lập<br/>chạy song song với main chain<br/>kết nối qua Two-Way Peg]

        purpose["""MỤC ĐÍCH:
• Mở rộng quy mô (Scalability)
• Thử nghiệm tính năng mới
• Phân tách mạng lưới
• Tương thích & di chuyển"""]

        diff["""KHÁC GÌ MAIN CHAIN:
• Consensus nhẹ hơn
• Block time nhanh hơn
• Gas fee thấp hơn
• Bảo mật thấp hơn
• Permissioned có thể"""]

        arch["""KIẾN TRÚC:
Application → RPC API → Smart Contract
→ Consensus → Storage"""]

        peg["""TWO-WAY PEG:
Forward: Lock → Confirm → Relay → Mint
Backward: Burn → Confirm → Relay → Release"""]
    end

    def --> purpose --> diff --> arch --> peg
```

**Key Points:**

1. **Sidechain là gì?**
   - Blockchain độc lập chạy song song với main chain
   - Kết nối qua two-way peg (lock/mint & burn/release)

2. **Sinh ra để làm gì?**
   - Mở rộng quy mô (throughput cao, gas thấp)
   - Thử nghiệm tính năng mới an toàn
   - Phân tách use case (DeFi, Gaming, Enterprise...)
   - Tương thích và di chuyển tài sản

3. **Khác gì main chain?**
   - Trade-off: Performance cao ↔ Bảo mật thấp hơn
   - Có thể permissioned (không cần public)
   - Consensus nhẹ hơn (PoA, QBFT thay vì PoW/PoS)

4. **Kiến trúc tổng quát:**
   - Application Layer → RPC API Layer → Smart Contract Layer → Consensus Layer → Storage Layer
   - Kết nối với main chain qua Bridge Contracts + Relayers

---

## Nguồn tham khảo

- [Alchemy - What is a Sidechain](https://www.alchemy.com/digest/what-is-a-sidechain)
- [Ethereum Documentation - Sidechains](https://ethereum.org/en/developers/docs/scaling/sidechains/)
- [CoinDesk - Blockchain Sidechains Explained](https://www.coindesk.com/learn/blockchain/sidechains-explained)

---

*Document Version: 1.0*
*Last Updated: 2026-03-11*
