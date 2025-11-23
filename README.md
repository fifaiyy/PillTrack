# PillTrack

A blockchain-based pharmaceutical batch tracking system using NFTs on the Stacks blockchain. PillTrack provides irrefutable, on-chain anti-counterfeiting proof by assigning a unique non-fungible token (NFT) to each pharmaceutical batch.

## Overview

PillTrack is a Clarity smart contract that enables pharmaceutical manufacturers to register product batches as NFTs, creating an immutable record of authenticity on the blockchain. This system helps combat counterfeit medications by providing transparent, verifiable tracking throughout the pharmaceutical supply chain.

## Features

- **NFT-Based Batch Tracking**: Each pharmaceutical batch is represented as a unique NFT following the SIP-009 standard
- **Manufacturer Authorization**: Role-based access control ensuring only authorized manufacturers can mint batch tokens
- **Comprehensive Batch Metadata**: Store critical information including product name, manufacture date, expiry date, and quantity
- **Verification System**: Built-in verification mechanism with history tracking for quality assurance
- **Ownership Transfer**: Enable secure transfer of batch ownership throughout the supply chain
- **Immutable Records**: Leverage blockchain technology to create tamper-proof pharmaceutical records
- **Batch Lifecycle Management**: Support for burning tokens when batches are consumed or expired

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Standard**: SIP-009 (Stacks Non-Fungible Token)
- **Token Type**: Non-Fungible Token (NFT)

### Data Structures

#### Batch Information
Each batch NFT contains the following metadata:
- `manufacturer`: Principal address of the authorized manufacturer
- `product-name`: ASCII string (max 100 characters)
- `manufacture-date`: Block height timestamp
- `expiry-date`: Block height timestamp
- `quantity`: Number of units in the batch
- `verification-status`: Boolean indicating verification state
- `created-at`: Block height when batch was created

#### Verification History
Verification records include:
- `verified-by`: Principal address of the verifier
- `verified-at`: Block height when verification occurred
- `verification-notes`: ASCII string notes (max 200 characters)

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Not token owner
- `u102`: Batch already exists
- `u103`: Batch not found
- `u104`: Unauthorized manufacturer
- `u105`: Invalid manufacturer
- `u106`: Batch already verified

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/blockchain/stacks-cli) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PillTrack
```

2. Navigate to the contract directory:
```bash
cd PillTrack_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Start local development environment:
```bash
clarinet integrate
```

## Usage Examples

### Authorizing a Manufacturer

Only the contract owner can authorize manufacturers:

```clarity
(contract-call? .PillTrack authorize-manufacturer 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Minting a New Batch

Authorized manufacturers can mint new batch tokens:

```clarity
(contract-call? .PillTrack mint-batch
    "Aspirin 500mg"      ;; product-name
    u1000                ;; manufacture-date (block height)
    u2000                ;; expiry-date (block height)
    u10000)              ;; quantity
```

### Transferring Batch Ownership

Transfer a batch NFT to another principal:

```clarity
(contract-call? .PillTrack transfer-batch
    u1                                              ;; batch-id
    tx-sender                                       ;; sender
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)    ;; recipient
```

### Verifying a Batch

The contract owner can verify batches for authenticity:

```clarity
(contract-call? .PillTrack verify-batch
    u1                                          ;; batch-id
    "Verified by FDA - All tests passed")       ;; verification-notes
```

### Querying Batch Information

Read batch details:

```clarity
(contract-call? .PillTrack get-batch-info u1)
```

### Checking Verification Status

Check if a batch has been verified:

```clarity
(contract-call? .PillTrack is-batch-verified u1)
```

### Viewing Verification History

Retrieve verification history for a batch:

```clarity
(contract-call? .PillTrack get-verification-history u1)
```

## Contract Functions Documentation

### Public Functions

#### authorize-manufacturer
```clarity
(define-public (authorize-manufacturer (manufacturer principal)))
```
**Access**: Contract owner only
**Description**: Authorizes a principal to mint new batch NFTs
**Parameters**:
- `manufacturer`: Principal address to authorize
**Returns**: `(ok bool)` on success, error code on failure

#### revoke-manufacturer
```clarity
(define-public (revoke-manufacturer (manufacturer principal)))
```
**Access**: Contract owner only
**Description**: Revokes manufacturer authorization
**Parameters**:
- `manufacturer`: Principal address to revoke
**Returns**: `(ok bool)` on success, error code on failure

#### mint-batch
```clarity
(define-public (mint-batch (product-name (string-ascii 100)) (manufacture-date uint) (expiry-date uint) (quantity uint)))
```
**Access**: Authorized manufacturers only
**Description**: Creates a new batch NFT with associated metadata
**Parameters**:
- `product-name`: Name of the pharmaceutical product
- `manufacture-date`: Manufacturing date (block height)
- `expiry-date`: Expiration date (block height)
- `quantity`: Number of units in the batch
**Returns**: `(ok uint)` with batch ID on success, error code on failure

#### transfer-batch
```clarity
(define-public (transfer-batch (batch-id uint) (sender principal) (recipient principal)))
```
**Access**: Token owner only
**Description**: Transfers batch NFT ownership
**Parameters**:
- `batch-id`: ID of the batch to transfer
- `sender`: Current owner address
- `recipient`: New owner address
**Returns**: `(ok bool)` on success, error code on failure

#### verify-batch
```clarity
(define-public (verify-batch (batch-id uint) (notes (string-ascii 200))))
```
**Access**: Contract owner only
**Description**: Marks a batch as verified and records verification details
**Parameters**:
- `batch-id`: ID of the batch to verify
- `notes`: Verification notes and details
**Returns**: `(ok bool)` on success, error code on failure

#### burn-batch
```clarity
(define-public (burn-batch (batch-id uint)))
```
**Access**: Token owner only
**Description**: Permanently destroys a batch NFT
**Parameters**:
- `batch-id`: ID of the batch to burn
**Returns**: `(ok bool)` on success, error code on failure

### Read-Only Functions

#### get-last-token-id
```clarity
(define-read-only (get-last-token-id))
```
**Description**: Returns the ID of the most recently minted batch
**Returns**: `(ok uint)` with the last batch ID

#### get-token-uri
```clarity
(define-read-only (get-token-uri (batch-id uint)))
```
**Description**: Returns token URI (currently returns none)
**Parameters**:
- `batch-id`: ID of the batch
**Returns**: `(ok none)`

#### get-owner
```clarity
(define-read-only (get-owner (batch-id uint)))
```
**Description**: Returns the owner of a batch NFT
**Parameters**:
- `batch-id`: ID of the batch
**Returns**: `(ok (optional principal))` with owner address or none

#### get-batch-info
```clarity
(define-read-only (get-batch-info (batch-id uint)))
```
**Description**: Returns comprehensive batch metadata
**Parameters**:
- `batch-id`: ID of the batch
**Returns**: `(ok (optional {...}))` with batch information or none

#### get-verification-history
```clarity
(define-read-only (get-verification-history (batch-id uint)))
```
**Description**: Returns verification details for a batch
**Parameters**:
- `batch-id`: ID of the batch
**Returns**: `(ok (optional {...}))` with verification history or none

#### is-authorized-manufacturer
```clarity
(define-read-only (is-authorized-manufacturer (manufacturer principal)))
```
**Description**: Checks if a principal is an authorized manufacturer
**Parameters**:
- `manufacturer`: Principal address to check
**Returns**: `bool` indicating authorization status

#### is-batch-verified
```clarity
(define-read-only (is-batch-verified (batch-id uint)))
```
**Description**: Checks if a batch has been verified
**Parameters**:
- `batch-id`: ID of the batch
**Returns**: `(ok bool)` indicating verification status

#### get-contract-owner
```clarity
(define-read-only (get-contract-owner))
```
**Description**: Returns the contract owner's principal address
**Returns**: `(ok principal)` with contract owner address

## Deployment Guide

### Testnet Deployment

1. Configure your Testnet settings in `PillTrack_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet console
```

### Mainnet Deployment

1. Configure your Mainnet settings in `PillTrack_contract/settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to Mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

2. Authorize initial manufacturers:
```clarity
(contract-call? .PillTrack authorize-manufacturer '<manufacturer-principal>')
```

3. Test basic operations on testnet before mainnet deployment

4. Document the contract address for integration purposes

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to authorize/revoke manufacturers and verify batches
- **Authorized Manufacturers**: Can only mint new batches; cannot verify or modify authorization
- **Token Owners**: Can transfer and burn their own batch tokens only

### Best Practices

1. **Manufacturer Authorization**: Carefully vet all manufacturers before authorization. Revoke access immediately if compromise is suspected.

2. **Verification Process**: Implement a rigorous off-chain verification process before calling the verify-batch function on-chain.

3. **Private Key Management**: Use hardware wallets or secure key management systems for the contract owner account.

4. **Date Management**: Ensure manufacture and expiry dates are accurate. Use block heights for timestamp consistency.

5. **Batch Burning**: Only burn batches when appropriate (expired, recalled, or consumed). This action is irreversible.

6. **Transfer Validation**: Verify recipient addresses before transferring batch ownership to prevent loss of assets.

### Known Limitations

- Token URI functionality is not implemented (returns none)
- Verification can only be performed once per batch
- No built-in mechanism to update batch information after minting
- Block height is used for timestamps; convert appropriately for real-world dates

### Audit Recommendations

Before production deployment, consider:

1. Professional smart contract security audit
2. Formal verification of critical functions
3. Comprehensive test coverage including edge cases
4. Integration testing with intended off-chain systems
5. Load testing for high-volume scenarios

## Integration

### Frontend Integration

Use [Stacks.js](https://github.com/hirosystems/stacks.js) to interact with the contract:

```javascript
import { callReadOnlyFunction, makeContractCall } from '@stacks/transactions';

// Read batch information
const batchInfo = await callReadOnlyFunction({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'PillTrack',
  functionName: 'get-batch-info',
  functionArgs: [uintCV(1)],
  network: new StacksTestnet(),
  senderAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
});
```

### Supply Chain Integration

Integrate PillTrack with existing supply chain management systems:

1. Mint batch tokens when products are manufactured
2. Transfer tokens as products move through distribution
3. Query batch information at each checkpoint
4. Verify authenticity by checking on-chain verification status

## License

[Specify your license here]

## Contributing

[Specify contribution guidelines here]

## Support

For questions and support:
- Open an issue in the repository
- Contact: [Your contact information]

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
