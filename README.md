# Virtual World IP Registry

A decentralized intellectual property registry smart contract for metaverse environments and virtual world design ownership, built on the Stacks blockchain using Clarity.

## Overview

Virtual World IP Registry enables creators to register, manage, and transfer intellectual property rights for virtual world designs in metaverse environments. The contract provides immutable proof of ownership, licensing management, and secure transfer mechanisms for digital assets.

## Features

- **IP Registration**: Register virtual world designs with unique content hashes to prevent duplication
- **Ownership Management**: Secure ownership tracking with transfer capabilities
- **Metadata Storage**: Store design names, descriptions, and metadata URIs on-chain
- **Licensing System**: Define and manage licensing terms including commercial use and transferability
- **Content Verification**: Hash-based content verification to ensure uniqueness
- **Ownership History**: Block height tracking for registration and updates
- **Query Functions**: Comprehensive read-only functions for registry lookups

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### IP Registry Entry
```clarity
{
    owner: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    metadata-uri: (string-ascii 256),
    registered-at: uint,
    last-updated: uint
}
```

#### License Entry
```clarity
{
    license-type: (string-ascii 50),
    terms: (string-utf8 1000),
    is-transferable: bool,
    is-commercial: bool
}
```

### Error Codes

- `u100` - Owner-only operation
- `u101` - Registry not found
- `u102` - IP already exists (duplicate content hash)
- `u103` - Unauthorized operation
- `u104` - Invalid transfer
- `u105` - Invalid metadata

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd virtual-world
```

2. Navigate to the contract directory:
```bash
cd virtual-world_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a New IP

```clarity
(contract-call? .virtual-world register-ip
    "Cyber City Alpha"
    u"A futuristic cyberpunk cityscape with neon architecture"
    "ipfs://QmX7Y8Z9..."
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
;; Returns: (ok u1)
```

### Transfer IP Ownership

```clarity
(contract-call? .virtual-world transfer-ip
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
;; Returns: (ok true)
```

### Update Metadata

```clarity
(contract-call? .virtual-world update-metadata
    u1
    u"Updated description with new features"
    "ipfs://QmNewHash..."
)
;; Returns: (ok true)
```

### Set Licensing Terms

```clarity
(contract-call? .virtual-world set-license
    u1
    "CC-BY-NC-4.0"
    u"Non-commercial use allowed with attribution"
    true
    false
)
;; Returns: (ok true)
```

### Query IP Registry

```clarity
(contract-call? .virtual-world get-ip-registry u1)
;; Returns: (ok (some {owner: ..., name: ..., ...}))

(contract-call? .virtual-world get-ip-license u1)
;; Returns: (ok (some {license-type: ..., terms: ..., ...}))

(contract-call? .virtual-world get-total-registrations)
;; Returns: (ok u5)
```

## Contract Functions Documentation

### Public Functions

#### `register-ip`
Registers a new intellectual property entry for a virtual world design.

**Parameters:**
- `name` (string-ascii 100): Name of the virtual world design
- `description` (string-utf8 500): Detailed description
- `metadata-uri` (string-ascii 256): URI pointing to additional metadata (e.g., IPFS)
- `content-hash` (buff 32): Unique hash of the content for verification

**Returns:** `(response uint uint)` - Registry ID on success

**Validations:**
- Name must not be empty
- Metadata URI must not be empty
- Content hash must be unique (not previously registered)

#### `transfer-ip`
Transfers ownership of an IP registry to a new principal.

**Parameters:**
- `registry-id` (uint): ID of the registry to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be current owner
- New owner must be different from current owner
- Registry must exist

#### `update-metadata`
Updates the description and metadata URI of an existing registry.

**Parameters:**
- `registry-id` (uint): ID of the registry to update
- `description` (string-utf8 500): New description
- `metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be the owner
- Metadata URI must not be empty

#### `set-license`
Sets or updates licensing terms for an IP registry.

**Parameters:**
- `registry-id` (uint): ID of the registry
- `license-type` (string-ascii 50): Type of license (e.g., "CC-BY-NC-4.0")
- `terms` (string-utf8 1000): Detailed licensing terms
- `is-transferable` (bool): Whether the license can be transferred
- `is-commercial` (bool): Whether commercial use is allowed

**Returns:** `(response bool uint)`

**Validations:**
- Caller must be the owner
- License type must not be empty

### Read-Only Functions

#### `get-ip-registry`
Retrieves complete registry information for a given ID.

**Parameters:** `registry-id` (uint)
**Returns:** `(response (optional {registry-data}) uint)`

#### `get-ip-license`
Retrieves license information for a given registry ID.

**Parameters:** `registry-id` (uint)
**Returns:** `(response (optional {license-data}) uint)`

#### `get-registry-by-hash`
Looks up a registry ID by its content hash.

**Parameters:** `content-hash` (buff 32)
**Returns:** `(response (optional uint) uint)`

#### `get-owner-registry-count`
Returns the number of registries owned by a principal.

**Parameters:** `owner` (principal)
**Returns:** `(response uint uint)`

#### `get-total-registrations`
Returns the total number of IP registrations in the system.

**Returns:** `(response uint uint)`

#### `is-ip-owner`
Checks if a principal is the owner of a specific registry.

**Parameters:**
- `registry-id` (uint)
- `account` (principal)

**Returns:** `(response bool uint)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

1. Verify contract deployment on explorer:
   - Testnet: https://explorer.hiro.so/?chain=testnet
   - Mainnet: https://explorer.hiro.so/?chain=mainnet

2. Test basic functions:
```bash
clarinet console
```

3. Perform a test registration to confirm functionality

## Security Notes

### Best Practices

- **Content Hash Verification**: Always compute and verify content hashes before registration
- **Metadata Storage**: Store large files off-chain (IPFS recommended) and only reference URIs on-chain
- **Ownership Verification**: Always verify ownership before attempting transfers or updates
- **Immutable Content Hash**: Content hashes cannot be changed after registration to maintain integrity

### Security Considerations

1. **Ownership Control**: Only the registry owner can transfer or update their IP entries
2. **Duplicate Prevention**: Content hash mapping prevents duplicate registrations of the same design
3. **No Admin Functions**: Contract owner has no special privileges after deployment
4. **Transfer Validation**: Transfers require explicit owner authorization and validate new owner address
5. **Metadata Validation**: All metadata inputs are validated for non-empty values

### Known Limitations

- Registry entries cannot be deleted, only transferred
- Content hash cannot be updated after registration
- Name field limited to ASCII characters (100 chars max)
- Description limited to 500 UTF-8 characters
- Metadata URI limited to 256 ASCII characters
- License terms limited to 1000 UTF-8 characters

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Extended testnet testing period
- Community review of licensing logic
- Gas optimization analysis
- Edge case testing for all public functions

## Development

### Running Tests

```bash
clarinet test
```

### Interactive Console

```bash
clarinet console
```

### Contract Check

```bash
clarinet check
```

## License

This project is available for use under the terms specified in the repository license.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## Support

For issues, questions, or contributions, please open an issue in the repository.
