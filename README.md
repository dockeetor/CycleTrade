# CycleTrade

A circular economy protocol built on the Stacks blockchain that tokenizes waste-to-energy conversion, recycling infrastructure, and closed-loop manufacturing through synthetic instruments. CycleTrade enables transparent tracking and trading of environmental assets while incentivizing sustainable practices through carbon credits.

## Overview

CycleTrade creates a decentralized marketplace for circular economy assets, allowing organizations to tokenize their waste management and recycling operations as tradeable instruments. The protocol tracks material flows, energy generation, and carbon offsets, rewarding participants with verifiable carbon credits.

## Features

- **Asset Tokenization**: Create synthetic instruments representing waste-to-energy plants, recycling facilities, and closed-loop manufacturing systems
- **Three Asset Types**:
  - Waste-to-Energy Conversion (Type 1)
  - Recycling Infrastructure (Type 2)
  - Closed-Loop Manufacturing (Type 3)
- **Fractional Ownership**: Transfer and trade asset shares with other participants
- **Carbon Credit System**: Automatic carbon credit issuance based on verified environmental impact
- **Real-Time Metrics**: Track energy output (kWh), material input/output (kg), and carbon offsets
- **Efficiency Calculations**: Built-in metrics to measure material conversion efficiency
- **Transaction History**: Complete audit trail of all asset transfers and trades
- **User Profiles**: Track individual contributions to the circular economy
- **Asset Lifecycle Management**: Activate/deactivate assets as needed

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Platform Fee**: 2.5% (250 basis points, adjustable up to 10%)
- **Share System**: 100 shares per asset (representing percentage ownership)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/CycleTrade.git
cd CycleTrade
```

2. Navigate to the contract directory:
```bash
cd CycleTrade_contract
```

3. Install dependencies:
```bash
clarinet install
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

### Register as a User

```clarity
(contract-call? .CycleTrade register-user)
```

### Create a Waste-to-Energy Asset

```clarity
(contract-call? .CycleTrade create-asset
    u1  ;; asset-type: waste-to-energy
    "Solar Waste Plant"  ;; name
    u"Municipal waste-to-energy facility generating renewable electricity"  ;; description
    u1000000  ;; value in microSTX
    u500  ;; carbon-offset in kg CO2
    u5000  ;; energy-output in kWh
    u10000  ;; material-input in kg
    u8000  ;; material-output in kg
)
```

### Create a Recycling Infrastructure Asset

```clarity
(contract-call? .CycleTrade create-asset
    u2  ;; asset-type: recycling
    "Plastic Recycling Hub"  ;; name
    u"Advanced plastic sorting and recycling facility"  ;; description
    u750000  ;; value in microSTX
    u300  ;; carbon-offset in kg CO2
    u0  ;; energy-output (not applicable)
    u15000  ;; material-input in kg
    u12000  ;; material-output in kg
)
```

### Transfer Asset Shares

```clarity
(contract-call? .CycleTrade transfer-shares
    u1  ;; asset-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
    u25  ;; shares (25% ownership)
)
```

### Update Asset Metrics

```clarity
(contract-call? .CycleTrade update-asset-metrics
    u1  ;; asset-id
    u1000  ;; additional energy-output in kWh
    u2000  ;; additional material-input in kg
    u1800  ;; additional material-output in kg
    u100  ;; additional-carbon-offset in kg CO2
)
```

### Transfer Carbon Credits

```clarity
(contract-call? .CycleTrade transfer-carbon-credits
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
    u50  ;; amount of carbon credits
)
```

### Query Asset Information

```clarity
;; Get asset details
(contract-call? .CycleTrade get-asset u1)

;; Get user's holdings in an asset
(contract-call? .CycleTrade get-asset-holdings u1 tx-sender)

;; Get user profile
(contract-call? .CycleTrade get-user-profile tx-sender)

;; Get carbon credit balance
(contract-call? .CycleTrade get-carbon-credits tx-sender)

;; Calculate asset efficiency
(contract-call? .CycleTrade calculate-efficiency u1)

;; Get total platform statistics
(contract-call? .CycleTrade get-total-assets)
(contract-call? .CycleTrade get-total-carbon-credits)
```

## Contract Functions Documentation

### Public Functions

#### `register-user`
Initializes a user profile in the CycleTrade ecosystem.
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Errors**: `err-already-exists (u102)` if user already registered

#### `create-asset`
Creates a new circular economy asset with specified parameters.
- **Parameters**:
  - `asset-type` (uint): 1=Waste-to-Energy, 2=Recycling, 3=Closed-Loop
  - `name` (string-ascii 50): Asset name
  - `description` (string-utf8 256): Asset description
  - `value` (uint): Asset value in microSTX
  - `carbon-offset` (uint): Initial carbon offset in kg CO2
  - `energy-output` (uint): Energy generated in kWh
  - `material-input` (uint): Input materials in kg
  - `material-output` (uint): Output materials in kg
- **Returns**: `(response uint uint)` - Asset ID on success
- **Errors**:
  - `err-invalid-amount (u105)` if value is zero
  - `err-not-found (u101)` if invalid asset type

#### `transfer-shares`
Transfers ownership shares of an asset to another user.
- **Parameters**:
  - `asset-id` (uint): The asset identifier
  - `recipient` (principal): Recipient's address
  - `shares` (uint): Number of shares to transfer (1-100)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-not-found (u101)` if asset doesn't exist
  - `err-asset-inactive (u106)` if asset is deactivated
  - `err-insufficient-balance (u103)` if insufficient shares
  - `err-invalid-amount (u105)` if shares is zero

#### `update-asset-metrics`
Updates operational metrics for an asset (owner only).
- **Parameters**:
  - `asset-id` (uint): The asset identifier
  - `energy-output` (uint): Additional energy output in kWh
  - `material-input` (uint): Additional material input in kg
  - `material-output` (uint): Additional material output in kg
  - `additional-carbon-offset` (uint): Additional carbon offset in kg CO2
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-not-found (u101)` if asset doesn't exist
  - `err-unauthorized (u104)` if caller is not owner
  - `err-asset-inactive (u106)` if asset is deactivated

#### `deactivate-asset`
Deactivates an asset, preventing further transfers (owner only).
- **Parameters**: `asset-id` (uint)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-not-found (u101)` if asset doesn't exist
  - `err-unauthorized (u104)` if caller is not owner

#### `reactivate-asset`
Reactivates a previously deactivated asset (owner only).
- **Parameters**: `asset-id` (uint)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-not-found (u101)` if asset doesn't exist
  - `err-unauthorized (u104)` if caller is not owner

#### `transfer-carbon-credits`
Transfers carbon credits from one user to another.
- **Parameters**:
  - `recipient` (principal): Recipient's address
  - `amount` (uint): Amount of carbon credits to transfer
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-insufficient-balance (u103)` if insufficient balance
  - `err-invalid-amount (u105)` if amount is zero

#### `set-platform-fee`
Updates the platform fee percentage (owner only).
- **Parameters**: `new-fee` (uint): New fee in basis points (max 1000 = 10%)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-owner-only (u100)` if caller is not contract owner
  - `err-invalid-percentage (u107)` if fee exceeds 10%

### Read-Only Functions

#### `get-asset`
Retrieves complete details of an asset.
- **Parameters**: `asset-id` (uint)
- **Returns**: `(response (optional {...}) uint)`

#### `get-asset-holdings`
Gets the share holdings for a specific user and asset.
- **Parameters**: `asset-id` (uint), `holder` (principal)
- **Returns**: `(response (optional {shares: uint}) uint)`

#### `get-user-profile`
Retrieves user profile information.
- **Parameters**: `user` (principal)
- **Returns**: `(response (optional {...}) uint)`

#### `get-carbon-credits`
Gets the carbon credit balance for a user.
- **Parameters**: `user` (principal)
- **Returns**: `(response {balance: uint} uint)`

#### `get-transaction`
Retrieves transaction details by ID.
- **Parameters**: `tx-id` (uint)
- **Returns**: `(response (optional {...}) uint)`

#### `get-total-assets`
Returns the total number of assets created.
- **Returns**: `(response uint uint)`

#### `get-total-carbon-credits`
Returns the total carbon credits issued by the platform.
- **Returns**: `(response uint uint)`

#### `get-platform-fee`
Returns the current platform fee percentage.
- **Returns**: `(response uint uint)`

#### `calculate-efficiency`
Calculates the material conversion efficiency ratio for an asset.
- **Parameters**: `asset-id` (uint)
- **Returns**: `(response uint uint)` - Efficiency as basis points (10000 = 100%)

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet and ensure you have testnet STX:
```bash
stacks-cli balance
```

2. Update the testnet configuration in `settings/Testnet.toml` with your deployment address.

3. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly before mainnet deployment.

2. Update mainnet settings in `settings/Mainnet.toml`:
```toml
[network]
name = "mainnet"
```

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

4. Verify the contract on a Stacks explorer:
   - [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

1. Verify contract deployment and get the contract address.
2. Test all public functions with small amounts.
3. Register the contract owner account.
4. Set up monitoring for contract events.

## Security Notes

### Access Control
- **Contract Owner Privileges**: Only the contract owner can modify platform fees
- **Asset Owner Rights**: Asset creators have exclusive rights to update metrics and activate/deactivate their assets
- **Share Transfer Validation**: All transfers validate sufficient balance and asset status

### Data Validation
- All monetary values must be greater than zero
- Asset types are restricted to predefined constants (1, 2, or 3)
- Platform fees are capped at 10% maximum
- Share transfers validate asset activity status

### Known Considerations

1. **Share Precision**: The contract uses a 100-share system. For more granular ownership, consider implementing a decimal-based system in future versions.

2. **Iteration Limitations**: The `get-user-total-value` function is simplified. Clarity's lack of iteration means calculating aggregate values across multiple assets requires off-chain indexing.

3. **Transaction History**: Transaction records are stored on-chain but may require indexing services for efficient historical queries.

4. **Carbon Credit Verification**: The contract relies on asset owners to honestly report carbon offsets. Consider integrating with third-party verification oracles for production use.

5. **Platform Fees**: While fees are configurable, the current implementation does not include fee collection mechanisms. Implement fee withdrawal in future versions if needed.

### Audit Recommendations

Before production use:
- Conduct a professional security audit
- Implement comprehensive test coverage
- Set up monitoring and alerting systems
- Consider adding pausability for emergency situations
- Implement governance mechanisms for parameter updates
- Add event emission for better off-chain tracking

## Project Structure

```
CycleTrade/
├── README.md
└── CycleTrade_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── tsconfig.json
    ├── contracts/
    │   └── CycleTrade.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── .vscode/
        ├── settings.json
        └── tasks.json
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Asset or resource not found |
| u102 | err-already-exists | User or resource already exists |
| u103 | err-insufficient-balance | Insufficient shares or credits |
| u104 | err-unauthorized | Caller not authorized for action |
| u105 | err-invalid-amount | Amount must be greater than zero |
| u106 | err-asset-inactive | Asset is deactivated |
| u107 | err-invalid-percentage | Percentage exceeds allowed range |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

This project is available for use under standard open source licensing terms. Please review the LICENSE file for specific terms.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Review existing documentation
- Check the Stacks community forums

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contracts. Special thanks to the Stacks community and the circular economy movement for inspiring this protocol.
