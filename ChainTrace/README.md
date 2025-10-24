# ChainTrace 📦

A decentralized supply chain tracking solution built on Stacks, ensuring product authenticity and complete transparency through Bitcoin's immutable security layer.

## Overview

ChainTrace empowers producers, distributors, retailers, and consumers to monitor items throughout their complete supply chain journey. Every milestone is permanently recorded on-chain and secured by Bitcoin, establishing an unalterable record of authenticity and custody.

## Features

- **Item Registration**: Producers can register items with source and target location details
- **Real-time State Tracking**: Update item state and location at each milestone
- **Custody Handovers**: Securely transfer items between supply chain participants
- **Complete Journey History**: Immutable audit trail of every item movement
- **Handler Authorization**: Producers can grant trust to authorized handlers
- **Bitcoin-Level Security**: All records finalized on Bitcoin through Stacks consensus

## Smart Contract Functions

### Public Functions

#### `register-item`
Register a new item in the supply chain.
```clarity
(register-item "Item Name" "Source Location" "Target Location")
```

#### `update-item-state`
Update item state and record a new milestone.
```clarity
(update-item-state item-id new-state "Location" "Remarks")
```

State codes:
- `0` - Registered
- `1` - Shipping
- `2` - Received
- `3` - Authenticated

#### `handover-item`
Transfer item custody to another party.
```clarity
(handover-item item-id next-custodian-principal "Location" "Handover remarks")
```

#### `grant-handler-trust`
Authorize trusted handlers to manage your items.
```clarity
(grant-handler-trust handler-principal)
```

#### `revoke-handler-trust`
Remove handler authorization.
```clarity
(revoke-handler-trust handler-principal)
```

### Read-Only Functions

#### `get-item`
Retrieve item information.
```clarity
(get-item item-id)
```

#### `get-milestone`
Get specific milestone details.
```clarity
(get-milestone item-id milestone-number)
```

#### `get-milestone-total`
Get total number of milestones for an item.
```clarity
(get-milestone-total item-id)
```

#### `check-handler-trust`
Check if an address is a trusted handler.
```clarity
(check-handler-trust handler-principal producer-principal)
```

## Use Cases

- **Agriculture**: Track farm-to-fork journey, verify organic certifications
- **Medical Supplies**: Ensure medication authenticity, prevent counterfeit drugs
- **High-Value Goods**: Verify authenticity of jewelry, watches, and collectibles
- **Manufacturing**: Track component sourcing and production assembly
- **Apparel**: Verify ethical sourcing and brand authenticity

## Architecture

```
Producer → Distributor → Warehouse → Retailer → Consumer
     ↓           ↓            ↓          ↓          ↓
[Register]  [Handover]   [Handover]  [Receive]  [Verify]
     ↓           ↓            ↓          ↓          ↓
         ← Stacks Blockchain (Clarity) ←
                     ↓
           Bitcoin (Security Layer)
```

## Getting Started

### Prerequisites
- Stacks Wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for transaction fees
- Clarinet for local development (optional)

### Example Usage

```clarity
;; 1. Producer registers an item
(contract-call? .chaintrace register-item 
    "Premium Arabica Coffee - Single Origin" 
    "Coffee Farm - Colombia" 
    "Retail Store - New York")
;; Returns: (ok u0) - item ID

;; 2. Update state when dispatched
(contract-call? .chaintrace update-item-state 
    u0 
    u1 
    "Distribution Center - Bogota" 
    "Dispatched from farm to distribution center")

;; 3. Handover to logistics partner
(contract-call? .chaintrace handover-item 
    u0 
    'ST1LOGISTICS... 
    "International Shipping Port" 
    "Transferred to international logistics")

;; 4. Query item details
(contract-call? .chaintrace get-item u0)
```

## Roadmap

- [x] **Phase 1**: Core smart contract development
- [ ] **Phase 2**: Web dashboard for item tracking
- [ ] **Phase 3**: Mobile application with QR/NFC scanning
- [ ] **Phase 4**: IoT sensor integration for automated updates
- [ ] **Phase 5**: NFT-based authenticity certificates
- [ ] **Phase 6**: Cross-chain interoperability layer

## Contributing

We welcome contributions from the community! 

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/new-feature`)
3. Commit your changes (`git commit -m 'Add new feature'`)
4. Push to the branch (`git push origin feature/new-feature`)
5. Open a Pull Request
