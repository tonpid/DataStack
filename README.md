# DataStack

Next-gen storage token covering DNA data storage, holographic memory, and quantum storage research.

## Overview

DataStack is a fungible token smart contract built on the Stacks blockchain that manages and incentivizes next-generation storage technologies. The platform facilitates research funding, storage provider registration, and community-driven advancement of cutting-edge storage solutions including DNA data storage, holographic memory, and quantum storage.

## Features

- **SIP-010 Compliant Token**: Fully compliant with the SIP-010 fungible token standard
- **Storage Provider Registration**: Register and manage storage providers across three technology types
- **Research Project Funding**: Create and contribute to research projects for advanced storage technologies
- **Decentralized Governance**: Community-driven funding mechanism for storage research
- **Contribution Tracking**: Transparent tracking of all research contributions
- **Security Controls**: Contract pause functionality and owner-restricted operations

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: SIP-010 Fungible Token
- **Token Name**: DataStack Token
- **Token Symbol**: DSTACK
- **Decimals**: 6
- **Max Supply**: 1,000,000,000,000,000 (1 quadrillion tokens)

### Storage Technology Types

The contract supports three types of next-generation storage technologies:

1. **DNA Storage** (Type 1): Biological data storage using DNA sequences
2. **Holographic Memory** (Type 2): Three-dimensional holographic data storage
3. **Quantum Storage** (Type 3): Quantum-based information storage systems

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14.0.0 or higher (optional, for TypeScript testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DataStack
```

2. Navigate to the contract directory:
```bash
cd DataStack_contract
```

3. Install dependencies (if using TypeScript):
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Token Operations

#### Transfer Tokens
```clarity
(contract-call? .DataStack transfer u1000000 tx-sender 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM none)
```

#### Check Balance
```clarity
(contract-call? .DataStack get-balance tx-sender)
```

#### Mint Tokens (Owner Only)
```clarity
(contract-call? .DataStack mint u1000000000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Burn Tokens
```clarity
(contract-call? .DataStack burn u500000)
```

### Storage Provider Operations

#### Register as Storage Provider
```clarity
;; Register as DNA storage provider with 1TB capacity
(contract-call? .DataStack register-storage-provider u1 u1000000000000)

;; Register as holographic storage provider with 5TB capacity
(contract-call? .DataStack register-storage-provider u2 u5000000000000)

;; Register as quantum storage provider with 10TB capacity
(contract-call? .DataStack register-storage-provider u3 u10000000000000)
```

#### Update Provider Capacity
```clarity
(contract-call? .DataStack update-provider-capacity u2000000000000)
```

#### Deactivate Provider
```clarity
(contract-call? .DataStack deactivate-provider)
```

#### Get Provider Information
```clarity
(contract-call? .DataStack get-storage-provider 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Research Project Operations

#### Create Research Project
```clarity
;; Create DNA storage research project requiring 10M DSTACK tokens
(contract-call? .DataStack create-research-project u1 u10000000000000)

;; Create holographic memory research project requiring 25M DSTACK tokens
(contract-call? .DataStack create-research-project u2 u25000000000000)
```

#### Contribute to Research
```clarity
;; Contribute 1M tokens to project #1
(contract-call? .DataStack contribute-to-research u1 u1000000000000)
```

#### Close Research Project (Researcher Only)
```clarity
(contract-call? .DataStack close-research-project u1)
```

#### Get Project Information
```clarity
;; Get project details
(contract-call? .DataStack get-research-project u1)

;; Get contribution details
(contract-call? .DataStack get-contribution u1 tx-sender)

;; Get total number of projects
(contract-call? .DataStack get-total-research-projects)
```

## Contract Functions Documentation

### SIP-010 Standard Functions

#### `transfer`
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfer tokens from sender to recipient. Requires sender authorization.

**Parameters:**
- `amount`: Number of tokens to transfer
- `sender`: Address sending the tokens
- `recipient`: Address receiving the tokens
- `memo`: Optional transaction memo (max 34 bytes)

**Returns:** `(response bool uint)`

#### `get-name`
```clarity
(define-read-only (get-name))
```
Returns the token name.

**Returns:** `(response (string-ascii 32) uint)`

#### `get-symbol`
```clarity
(define-read-only (get-symbol))
```
Returns the token symbol.

**Returns:** `(response (string-ascii 10) uint)`

#### `get-decimals`
```clarity
(define-read-only (get-decimals))
```
Returns the number of decimal places.

**Returns:** `(response uint uint)`

#### `get-balance`
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the token balance of an account.

**Parameters:**
- `account`: Principal address to query

**Returns:** `(response uint uint)`

#### `get-total-supply`
```clarity
(define-read-only (get-total-supply))
```
Returns the total token supply currently in circulation.

**Returns:** `(response uint uint)`

#### `get-token-uri`
```clarity
(define-read-only (get-token-uri))
```
Returns the token metadata URI.

**Returns:** `(response (optional (string-utf8 256)) uint)`

### Storage Provider Functions

#### `register-storage-provider`
```clarity
(define-public (register-storage-provider (storage-type uint) (capacity-bytes uint)))
```
Register as a storage provider for a specific technology type.

**Parameters:**
- `storage-type`: Type of storage (1=DNA, 2=Holographic, 3=Quantum)
- `capacity-bytes`: Storage capacity in bytes

**Returns:** `(response bool uint)`

**Errors:**
- `u105`: Invalid storage type
- `u103`: Invalid amount (capacity must be > 0)
- `u106`: Already registered

#### `update-provider-capacity`
```clarity
(define-public (update-provider-capacity (new-capacity uint)))
```
Update storage capacity for an existing provider.

**Parameters:**
- `new-capacity`: New capacity in bytes

**Returns:** `(response bool uint)`

**Errors:**
- `u107`: Not registered
- `u103`: Invalid amount

#### `deactivate-provider`
```clarity
(define-public (deactivate-provider))
```
Deactivate your storage provider status.

**Returns:** `(response bool uint)`

**Errors:**
- `u107`: Not registered

#### `get-storage-provider`
```clarity
(define-read-only (get-storage-provider (provider principal)))
```
Get storage provider information.

**Parameters:**
- `provider`: Principal address of the provider

**Returns:** `(optional { storage-type: uint, capacity-bytes: uint, registered-at: uint, is-active: bool })`

### Research Project Functions

#### `create-research-project`
```clarity
(define-public (create-research-project (storage-type uint) (funding-required uint)))
```
Create a new research project for funding.

**Parameters:**
- `storage-type`: Type of storage technology (1=DNA, 2=Holographic, 3=Quantum)
- `funding-required`: Amount of DSTACK tokens needed

**Returns:** `(response uint uint)` - Returns the project ID

**Errors:**
- `u105`: Invalid storage type
- `u103`: Invalid amount

#### `contribute-to-research`
```clarity
(define-public (contribute-to-research (project-id uint) (amount uint)))
```
Contribute DSTACK tokens to a research project.

**Parameters:**
- `project-id`: ID of the research project
- `amount`: Number of tokens to contribute

**Returns:** `(response bool uint)`

**Errors:**
- `u103`: Invalid amount
- `u107`: Project not found or inactive
- `u102`: Insufficient balance

#### `close-research-project`
```clarity
(define-public (close-research-project (project-id uint)))
```
Close a research project (only callable by the project researcher).

**Parameters:**
- `project-id`: ID of the research project

**Returns:** `(response bool uint)`

**Errors:**
- `u107`: Project not found
- `u101`: Not the project owner

#### `get-research-project`
```clarity
(define-read-only (get-research-project (project-id uint)))
```
Get research project details.

**Parameters:**
- `project-id`: ID of the research project

**Returns:** `(optional { project-id: uint, researcher: principal, storage-type: uint, funding-required: uint, funding-received: uint, is-active: bool, created-at: uint })`

#### `get-contribution`
```clarity
(define-read-only (get-contribution (project-id uint) (contributor principal)))
```
Get contribution details for a specific contributor to a project.

**Parameters:**
- `project-id`: ID of the research project
- `contributor`: Principal address of the contributor

**Returns:** `(optional { amount: uint, contributed-at: uint })`

### Administrative Functions

#### `mint`
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mint new tokens (only callable by contract owner).

**Parameters:**
- `amount`: Number of tokens to mint
- `recipient`: Address to receive the minted tokens

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not contract owner
- `u103`: Invalid amount

#### `burn`
```clarity
(define-public (burn (amount uint)))
```
Burn tokens from caller's balance.

**Parameters:**
- `amount`: Number of tokens to burn

**Returns:** `(response bool uint)`

**Errors:**
- `u103`: Invalid amount
- `u102`: Insufficient balance

#### `set-token-uri`
```clarity
(define-public (set-token-uri (new-uri (string-utf8 256))))
```
Set the token metadata URI (only callable by contract owner).

**Parameters:**
- `new-uri`: New URI string

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not contract owner

#### `set-contract-paused`
```clarity
(define-public (set-contract-paused (paused bool)))
```
Pause or unpause contract operations (only callable by contract owner).

**Parameters:**
- `paused`: True to pause, false to unpause

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not contract owner

### Utility Read-Only Functions

#### `get-total-research-projects`
```clarity
(define-read-only (get-total-research-projects))
```
Returns the total number of research projects created.

**Returns:** `(response uint uint)`

#### `get-contract-owner`
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner's principal address.

**Returns:** `(response principal uint)`

#### `is-contract-paused`
```clarity
(define-read-only (is-contract-paused))
```
Check if contract operations are paused.

**Returns:** `(response bool uint)`

#### `get-storage-type-name`
```clarity
(define-read-only (get-storage-type-name (storage-type uint)))
```
Get the human-readable name for a storage type.

**Parameters:**
- `storage-type`: Storage type ID (1, 2, or 3)

**Returns:** `(response (string-ascii 32) uint)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-token-owner` | Caller is not the token owner |
| u102 | `err-insufficient-balance` | Insufficient token balance |
| u103 | `err-invalid-amount` | Invalid amount (must be > 0) |
| u104 | `err-transfer-failed` | Token transfer failed |
| u105 | `err-storage-type-invalid` | Invalid storage type |
| u106 | `err-already-registered` | Already registered as storage provider |
| u107 | `err-not-registered` | Not registered or not found |

## Deployment Guide

### Development Environment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract DataStack DataStack_contract/contracts/DataStack.clar
```

3. Mint initial tokens for testing:
```clarity
(contract-call? .DataStack mint u1000000000000 tx-sender)
```

### Testnet Deployment

1. Configure your testnet settings in `DataStack_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet test
```

### Mainnet Deployment

1. Configure mainnet settings in `DataStack_contract/settings/Mainnet.toml`

2. Review and audit the contract thoroughly before deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on explorer

### Post-Deployment Steps

1. Set token metadata URI:
```clarity
(contract-call? .DataStack set-token-uri u"https://your-metadata-url.com/datastack.json")
```

2. Mint initial token supply:
```clarity
(contract-call? .DataStack mint u<initial-supply> '<recipient-address>)
```

3. Transfer ownership if necessary or implement multi-sig governance

## Security Notes

### Access Control

- **Owner-Only Functions**: `mint`, `set-token-uri`, and `set-contract-paused` are restricted to the contract owner
- **Transfer Authorization**: Token transfers require sender authorization to prevent unauthorized movements
- **Project Control**: Only project researchers can close their own research projects

### Best Practices

1. **Contract Pause**: The contract owner can pause all transfer operations in case of emergency
2. **Immutable Owner**: The contract owner is set at deployment and cannot be changed
3. **Balance Checks**: All token operations verify sufficient balance before execution
4. **Input Validation**: All functions validate inputs (amounts > 0, valid storage types, etc.)
5. **Contribution Tracking**: All research contributions are permanently recorded on-chain

### Known Limitations

- The contract owner is immutable and set to `tx-sender` at deployment
- No built-in multi-signature or governance mechanism for administrative functions
- Storage provider registration is permanent (can only be deactivated, not deleted)
- Research project funding is non-refundable once contributed

### Audit Recommendations

Before mainnet deployment, consider:

1. Professional smart contract audit by a reputable security firm
2. Comprehensive unit and integration testing
3. Stress testing with maximum supply scenarios
4. Review of all administrative functions and access controls
5. Implementation of emergency response procedures
6. Multi-signature wallet integration for owner functions

## Testing

Run the test suite:

```bash
clarinet test
```

Run specific tests with TypeScript (if configured):

```bash
npm test
```

Check contract syntax:

```bash
clarinet check
```

## Project Structure

```
DataStack/
├── README.md
└── DataStack_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── tsconfig.json
    ├── contracts/
    │   └── DataStack.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── .vscode/
        ├── settings.json
        └── tasks.json
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and research purposes. Please review and modify according to your specific needs and legal requirements.

## Support

For questions, issues, or contributions, please open an issue in the project repository.

## Roadmap

Future enhancements may include:

- Multi-signature governance for administrative functions
- Automated reward distribution for storage providers
- Integration with decentralized storage networks
- Enhanced research project milestone tracking
- Token staking mechanisms for storage providers
- Decentralized governance voting system
- Cross-chain bridge support
- Advanced analytics and reporting features

## References

- [Stacks Blockchain](https://www.stacks.co/)
- [Clarity Language](https://clarity-lang.org/)
- [SIP-010 Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
