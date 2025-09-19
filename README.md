# DemographicsPlay

A Clarity smart contract for the Stacks blockchain that enables the creation and trading of synthetic assets tracking demographic trends and aging population investments.

## Overview

DemographicsPlay provides a decentralized platform for creating synthetic assets that represent exposure to demographic indicators such as population growth rates, median age, dependency ratios, and life expectancy. This innovative approach allows investors to gain exposure to demographic trends that affect economic and social outcomes.

## Features

- **Synthetic Asset Creation**: Create custom demographic assets with unique names, symbols, and descriptions
- **Token Minting & Transfer**: Mint and transfer synthetic asset tokens between users
- **Oracle Price Feeds**: Integrate external price oracles for real-time asset pricing
- **Demographic Metrics Tracking**: Store and update key demographic indicators for each asset
- **Access Control**: Role-based permissions for asset creators, oracles, and contract owner
- **Contract Management**: Owner controls for enabling/disabling contract functionality

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: Fungible tokens with custom asset tracking
- **Architecture**: Modular design with separate data maps for assets, balances, oracles, and metrics

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0+
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)
- Node.js v16+ (for development tools)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/DemographicsPlay.git
cd DemographicsPlay
```

2. Navigate to the contract directory:
```bash
cd DemographicsPlay_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Demographic Asset

```clarity
;; Create an asset tracking Japan's aging population
(contract-call? .DemographicsPlay create-asset
  "Japan Aging Index"
  "JAI"
  "Synthetic asset tracking Japan's demographic aging trends"
  u1000000) ;; Initial price in micro-STX
```

### Minting Tokens

```clarity
;; Mint 1000 tokens to a recipient
(contract-call? .DemographicsPlay mint-tokens
  u1 ;; asset-id
  u1000 ;; amount
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7) ;; recipient
```

### Updating Demographic Metrics

```clarity
;; Update demographic data for an asset
(contract-call? .DemographicsPlay update-demographics
  u1 ;; asset-id
  -5 ;; population-growth-rate (negative indicates decline)
  u48 ;; median-age
  u67 ;; dependency-ratio
  u84) ;; life-expectancy
```

### Transferring Tokens

```clarity
;; Transfer tokens between users
(contract-call? .DemographicsPlay transfer-tokens
  u1 ;; asset-id
  u500 ;; amount
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 ;; sender
  'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE) ;; recipient
```

## Contract Functions

### Public Functions

#### Asset Management
- `create-asset(name, symbol, description, initial-price)` - Create a new demographic asset
- `mint-tokens(asset-id, amount, recipient)` - Mint tokens for an asset (creator only)
- `transfer-tokens(asset-id, amount, sender, recipient)` - Transfer tokens between users

#### Price & Oracle Management
- `update-price(asset-id, new-price)` - Update asset price (oracle/creator/owner only)
- `set-oracle(asset-id, oracle)` - Set price oracle for an asset (creator/owner only)

#### Demographic Data
- `update-demographics(asset-id, pop-growth, median-age, dependency-ratio, life-expectancy)` - Update demographic metrics (oracle/creator/owner only)

#### Contract Control
- `set-contract-enabled(enabled)` - Enable/disable contract (owner only)

### Read-Only Functions

- `get-asset-info(asset-id)` - Retrieve complete asset information
- `get-balance(asset-id, owner)` - Get token balance for a specific user and asset
- `get-price(asset-id)` - Get current asset price
- `get-demographics(asset-id)` - Get demographic metrics for an asset
- `get-oracle(asset-id)` - Get oracle information for an asset
- `get-contract-status()` - Get contract enabled status and metadata
- `get-total-assets()` - Get total number of created assets

### Data Structures

#### Asset Structure
```clarity
{
  name: (string-ascii 64),
  symbol: (string-ascii 16),
  description: (string-ascii 256),
  current-price: uint,
  total-supply: uint,
  creator: principal,
  created-at: uint
}
```

#### Demographic Metrics
```clarity
{
  population-growth-rate: int,    ;; Can be negative
  median-age: uint,
  dependency-ratio: uint,         ;; Dependents per 100 working-age people
  life-expectancy: uint,
  last-updated: uint
}
```

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Test contract functions:
```clarity
(contract-call? .DemographicsPlay get-contract-status)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- **Contract Owner**: Can enable/disable contract, set oracles, and update prices
- **Asset Creators**: Can mint tokens, set oracles, and update demographics for their assets
- **Oracles**: Can update prices and demographic data for assets they're assigned to

### Security Considerations

1. **Oracle Trust**: Price and demographic data updates rely on trusted oracles
2. **Creator Permissions**: Asset creators have significant control over their assets
3. **Contract Pause**: Owner can disable contract functionality in emergencies
4. **Input Validation**: All functions include parameter validation and error handling

### Error Codes
- `u100` - Owner only operation
- `u101` - Not token owner
- `u102` - Insufficient balance
- `u103` - Asset not found
- `u104` - Invalid price
- `u105` - Asset already exists
- `u106` - Unauthorized operation

### Best Practices

1. **Oracle Management**: Use multiple oracles for critical price feeds
2. **Access Review**: Regularly review oracle and creator permissions
3. **Price Validation**: Implement additional price validation in oracle systems
4. **Monitoring**: Monitor contract events and demographic data updates
5. **Emergency Procedures**: Maintain procedures for contract pause/unpause

## Development

### Project Structure
```
DemographicsPlay_contract/
├── contracts/
│   └── DemographicsPlay.clar    # Main contract
├── settings/
│   ├── Devnet.toml             # Development settings
│   ├── Testnet.toml            # Testnet configuration
│   └── Mainnet.toml            # Mainnet configuration
├── tests/                      # Test files
├── Clarinet.toml              # Project configuration
└── package.json               # Node.js dependencies
```

### Testing

Run the test suite:
```bash
clarinet test
```

Check contract with static analysis:
```bash
clarinet check
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the terms specified in the repository license file.

## Support

For questions, issues, or contributions, please refer to the project's GitHub repository or contact the development team.