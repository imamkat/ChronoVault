# ChronoVault 

**Decentralized Time-Locked Memory Storage on Stacks Blockchain**

ChronoVault is an innovative smart contract that enables users to preserve their digital memories with immutable cryptographic timestamps on the Stacks blockchain. Each memory is sealed with a unique signature and permanently recorded with blockchain-verified time proof.

##  Features

- **Cryptographic Memory Sealing**: Store memory signatures with tamper-proof blockchain timestamps
- **Permanent Time Proof**: Each memory includes block height and precise timestamp
- **Custodian Rights**: Only memory owners can update their memory labels
- **Batch Preservation**: Seal multiple memories in a single transaction
- **Fee-Based System**: Transparent preservation costs with owner-controlled pricing
- **Memory Authentication**: Verify any memory's existence and details instantly

##  Use Cases

- Digital time capsules
- Proof of existence for creative works
- Family memory preservation
- Historical event documentation
- Personal milestone recording
- Corporate record keeping

##  Core Functions

### User Functions

- `seal-memory`: Preserve a single memory with signature and label
- `authenticate-memory`: Verify a memory's existence and retrieve details
- `revise-label`: Update the label of your preserved memory
- `seal-memory-collection`: Batch preserve up to 10 memories at once

### Query Functions

- `retrieve-memory-info`: Get complete details of a sealed memory
- `get-memory-custodian`: Find who owns a specific memory
- `is-memory-sealed`: Quick check if a memory signature exists
- `get-preserver-total`: Count how many memories a user has preserved
- `get-preservation-cost`: Current fee for sealing memories
- `get-vault-overview`: Complete vault statistics

### Admin Functions (Vault Master Only)

- `adjust-preservation-cost`: Update the preservation fee
- `switch-vault-status`: Enable/disable the vault
- `extract-funds`: Withdraw accumulated fees

##  Cost Structure

- Default preservation cost: **1.5 STX** per memory
- Batch operations: Cost scales linearly with number of memories
- All fees support vault maintenance and operations

##  Getting Started

### Prerequisites

- Stacks wallet
- STX tokens for preservation fees
- SHA-256 hash of your memory content

### Sealing Your First Memory

1. Generate a SHA-256 hash of your memory content
2. Call `seal-memory` with your memory signature and descriptive label
3. Pay the preservation fee (1.5 STX default)
4. Receive immutable proof with timestamp

### Example

```clarity
(contract-call? .chronovault seal-memory 
  0x1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b
  "My First Digital Memory - 2025")
```

##  Security Features

- Owner-only memory label updates
- Duplicate prevention (each signature can only be sealed once)
- Vault master controls for emergency situations
- Transparent fee structure
- Immutable preservation records

##  Statistics Tracking

ChronoVault maintains comprehensive statistics:
- Total memories sealed globally
- Individual preserver memory counts
- Total investment per preserver
- Operational status and current fees

## Technical Details

- **Contract Language**: Clarity
- **Blockchain**: Stacks
- **Signature Format**: 32-byte buffer (SHA-256 compatible)
- **Label Length**: Up to 256 ASCII characters
- **Batch Limit**: 10 memories per transaction

## Read-Only Functions

All query functions are free to call:
- No gas fees for verification
- Instant memory authentication
- Public transparency for all sealed memories

## Roadmap

- [ ] Multi-signature memory sealing
- [ ] Time-release memory unsealing
- [ ] Memory transfer capabilities
- [ ] Enhanced metadata support
- [ ] Memory collections/galleries
