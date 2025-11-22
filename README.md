# WellnessDerivs

A Clarity smart contract for the Stacks blockchain that implements a derivatives system for wellness tokens. The contract tracks digital wellness behaviors through authorized on-chain oracles and mints derivative tokens based on verified screen time reduction and digital detox adoption metrics.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions Documentation](#contract-functions-documentation)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

WellnessDerivs is a blockchain-based incentive system that rewards users for improving their digital wellness habits. The contract uses a dual-token architecture where authorized oracles submit verified behavioral data, and users can mint derivative NFTs representing their wellness achievements. Each derivative is backed by fungible wellness tokens, with the amount calculated based on the user's screen time reduction and digital detox performance.

### Key Concepts

- **Wellness Tokens (FT)**: Fungible tokens representing quantified wellness achievements
- **Wellness Derivatives (NFT)**: Non-fungible tokens that represent specific wellness milestones with metadata
- **Authorized Oracles**: Trusted entities that submit verified behavioral data on-chain
- **Metrics Tracking**: On-chain storage of screen time reduction percentages and consecutive detox days
- **Threshold-Based Minting**: Users must meet minimum requirements to mint derivatives

## Features

### Dual Token System

- **Fungible Wellness Tokens**: Transferable tokens that quantify wellness achievements with 6 decimal precision
- **Non-Fungible Derivatives**: Unique NFTs that encapsulate specific wellness milestones with immutable metadata

### Oracle-Based Metrics Tracking

- Permissioned oracle system with owner-controlled registration
- Oracles submit wellness metrics for users including:
  - **Screen Time Reduction**: Percentage reduction (0-100%)
  - **Detox Days**: Consecutive days of digital detox
- Oracle statistics tracking for reputation and accountability
- Block height timestamps for all metric updates

### Smart Derivative Minting

Users can mint derivative NFTs when meeting minimum thresholds:
- Minimum 20% screen time reduction
- Minimum 7 consecutive detox days
- Dynamic token calculation rewarding higher performance
- Automatic minting of both NFT and associated wellness tokens

### Dynamic Token Calculation

Wellness tokens are algorithmically calculated using the formula:

```
wellness-tokens = base-amount × (1 + screen-reduction/100) × (1 + detox-days × 3/100)
```

Where:
- `base-amount` = 1,000,000 (1 token with 6 decimals)
- Higher screen time reduction and more detox days yield more tokens

### Comprehensive Tracking

- User derivative portfolios (up to 100 derivatives per user)
- Total wellness tokens minted across the system
- Derivative metadata including minting block height and active status
- Oracle submission history and activity status

### Token Management

- Transfer wellness tokens between users
- Burn derivatives and their associated wellness tokens
- Query user balances and qualification status

## Technical Specifications

### Blockchain Platform

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Type**: Smart Contract with Fungible and Non-Fungible Token capabilities

### Token Definitions

```clarity
(define-fungible-token wellness-token)
(define-non-fungible-token wellness-derivative uint)
```

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `min-screen-time-reduction` | 20 (u20) | Minimum screen time reduction percentage required |
| `min-detox-days` | 7 (u7) | Minimum consecutive detox days required |
| `base-token-amount` | 1,000,000 (u1000000) | Base wellness token amount (1 token with 6 decimals) |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-authorized` | Caller not authorized for this operation |
| u102 | `err-invalid-oracle` | Oracle is not valid |
| u103 | `err-invalid-amount` | Invalid token amount |
| u104 | `err-derivative-exists` | Derivative already exists |
| u105 | `err-derivative-not-found` | Derivative not found or inactive |
| u106 | `err-insufficient-balance` | Insufficient token balance |
| u107 | `err-oracle-not-registered` | User has no metrics from registered oracle |
| u108 | `err-invalid-metrics` | Submitted metrics are invalid |
| u109 | `err-threshold-not-met` | User metrics do not meet minimum thresholds |

### Data Structures

#### User Wellness Metrics

```clarity
{
  screen-time-reduction: uint,  // Percentage reduction (0-100)
  detox-days: uint,              // Number of consecutive detox days
  last-updated: uint,            // Block height of last update
  oracle: principal              // Oracle that submitted the data
}
```

#### Derivative Data

```clarity
{
  owner: principal,
  wellness-tokens: uint,         // Amount of wellness tokens this derivative represents
  screen-time-reduction: uint,   // Reduction percentage at minting
  detox-days: uint,              // Detox days at minting
  minted-at: uint,               // Block height when minted
  active: bool                   // Whether derivative is still active
}
```

#### Oracle Stats

```clarity
{
  submissions: uint,
  active: bool
}
```

## Installation

### Prerequisites

- Node.js (v18 or higher)
- Clarinet CLI
- Stacks wallet (for deployment)

### Setup

1. Clone the repository:

```bash
git clone <repository-url>
cd WellnessDerivs
```

2. Install dependencies:

```bash
cd WellnessDerivs_contract
npm install
```

3. Verify contract compilation:

```bash
clarinet check
```

### Running Tests

Execute the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for development:

```bash
npm run test:watch
```

## Usage Examples

### For Contract Owners

#### 1. Register an Oracle

```clarity
(contract-call? .WellnessDerivs register-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 2. Deactivate an Oracle

```clarity
(contract-call? .WellnessDerivs deactivate-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 3. Toggle Oracle Registration

```clarity
(contract-call? .WellnessDerivs toggle-oracle-registration)
```

### For Oracles

#### Submit Wellness Metrics for a User

```clarity
;; Submit metrics: 25% screen time reduction, 10 detox days
(contract-call? .WellnessDerivs submit-wellness-metrics
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  u25
  u10)
```

### For Users

#### 1. Check Qualification Status

```clarity
(contract-call? .WellnessDerivs qualifies-for-derivative tx-sender)
```

#### 2. View Current Metrics

```clarity
(contract-call? .WellnessDerivs get-user-metrics tx-sender)
```

#### 3. Mint a Derivative

```clarity
(contract-call? .WellnessDerivs mint-derivative)
```

Response: Returns the derivative ID (e.g., `(ok u1)`)

#### 4. Check Wellness Token Balance

```clarity
(contract-call? .WellnessDerivs get-wellness-balance tx-sender)
```

#### 5. Transfer Wellness Tokens

```clarity
(contract-call? .WellnessDerivs transfer-wellness-tokens
  u500000  ;; 0.5 tokens
  tx-sender
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

#### 6. View Your Derivatives

```clarity
(contract-call? .WellnessDerivs get-user-derivatives tx-sender)
```

#### 7. View Derivative Details

```clarity
(contract-call? .WellnessDerivs get-derivative-data u1)
```

#### 8. Burn a Derivative

```clarity
(contract-call? .WellnessDerivs burn-derivative u1)
```

### For Everyone (Read-Only)

#### Check if an Address is an Authorized Oracle

```clarity
(contract-call? .WellnessDerivs is-authorized-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Oracle Statistics

```clarity
(contract-call? .WellnessDerivs get-oracle-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Total Wellness Tokens Minted

```clarity
(contract-call? .WellnessDerivs get-total-wellness-minted)
```

#### Get Derivative Owner

```clarity
(contract-call? .WellnessDerivs get-derivative-owner u1)
```

## Contract Functions Documentation

### Public Functions

#### Oracle Management (Owner Only)

##### `register-oracle`

Registers a new authorized oracle.

**Parameters:**
- `oracle` (principal): The principal address of the oracle to register

**Returns:** `(response bool uint)`

**Access:** Contract owner only

**Errors:**
- `err-owner-only` (u100): Caller is not the contract owner
- `err-not-authorized` (u101): Oracle registration is disabled

---

##### `deactivate-oracle`

Deactivates an existing oracle.

**Parameters:**
- `oracle` (principal): The principal address of the oracle to deactivate

**Returns:** `(response bool uint)`

**Access:** Contract owner only

**Errors:**
- `err-owner-only` (u100): Caller is not the contract owner

---

##### `toggle-oracle-registration`

Enables or disables oracle registration.

**Parameters:** None

**Returns:** `(response bool uint)`

**Access:** Contract owner only

**Errors:**
- `err-owner-only` (u100): Caller is not the contract owner

---

#### Wellness Metrics Management

##### `submit-wellness-metrics`

Submits wellness metrics for a user.

**Parameters:**
- `user` (principal): The user's principal address
- `screen-time-reduction` (uint): Percentage reduction (0-100)
- `detox-days` (uint): Number of consecutive detox days

**Returns:** `(response bool uint)`

**Access:** Authorized oracles only

**Errors:**
- `err-not-authorized` (u101): Caller is not an authorized oracle
- `err-invalid-metrics` (u108): Screen time reduction exceeds 100%

---

##### `mint-derivative`

Mints a derivative NFT based on the caller's wellness metrics.

**Parameters:** None (uses tx-sender)

**Returns:** `(response uint uint)` - The newly minted derivative ID

**Access:** Any user with qualifying metrics

**Errors:**
- `err-oracle-not-registered` (u107): User has no recorded metrics
- `err-threshold-not-met` (u109): Metrics don't meet minimum requirements
- `err-derivative-exists` (u104): User has reached maximum derivatives (100)

**Side Effects:**
- Mints a wellness-derivative NFT
- Mints wellness tokens to the user
- Updates derivative-nonce
- Updates total-wellness-tokens-minted
- Adds derivative ID to user's derivative list

---

##### `burn-derivative`

Burns a derivative NFT and its associated wellness tokens.

**Parameters:**
- `derivative-id` (uint): The ID of the derivative to burn

**Returns:** `(response bool uint)`

**Access:** Derivative owner only

**Errors:**
- `err-derivative-not-found` (u105): Derivative doesn't exist or is already burned
- `err-not-authorized` (u101): Caller is not the derivative owner

**Side Effects:**
- Burns the wellness-derivative NFT
- Burns the associated wellness tokens
- Marks derivative as inactive

---

##### `transfer-wellness-tokens`

Transfers wellness tokens from sender to recipient.

**Parameters:**
- `amount` (uint): Amount of tokens to transfer
- `sender` (principal): Sender's principal address (must be tx-sender)
- `recipient` (principal): Recipient's principal address

**Returns:** `(response bool uint)`

**Access:** Token owner only

**Errors:**
- `err-not-authorized` (u101): Caller is not the sender
- `err-invalid-amount` (u103): Amount is zero
- `err-insufficient-balance` (u106): Sender has insufficient balance

---

### Read-Only Functions

##### `get-user-metrics`

Retrieves wellness metrics for a user.

**Parameters:**
- `user` (principal): The user's principal address

**Returns:** `(optional {...})` - User wellness metrics or none

---

##### `get-derivative-data`

Retrieves data for a specific derivative.

**Parameters:**
- `derivative-id` (uint): The derivative ID

**Returns:** `(optional {...})` - Derivative data or none

---

##### `get-user-derivatives`

Lists all derivative IDs owned by a user.

**Parameters:**
- `user` (principal): The user's principal address

**Returns:** `(list 100 uint)` - List of derivative IDs (empty list if none)

---

##### `is-authorized-oracle`

Checks if a principal is an authorized oracle.

**Parameters:**
- `oracle` (principal): The principal address to check

**Returns:** `bool` - true if authorized, false otherwise

---

##### `get-oracle-stats`

Retrieves statistics for an oracle.

**Parameters:**
- `oracle` (principal): The oracle's principal address

**Returns:** `(optional {...})` - Oracle stats or none

---

##### `get-wellness-balance`

Gets the wellness token balance for an account.

**Parameters:**
- `account` (principal): The account's principal address

**Returns:** `(response uint uint)` - Token balance

---

##### `get-total-wellness-minted`

Gets the total number of wellness tokens minted across all users.

**Parameters:** None

**Returns:** `(response uint uint)` - Total tokens minted

---

##### `get-derivative-owner`

Gets the owner of a derivative NFT.

**Parameters:**
- `derivative-id` (uint): The derivative ID

**Returns:** `(response (optional principal) uint)` - Owner principal or none

---

##### `qualifies-for-derivative`

Checks if a user qualifies to mint a derivative.

**Parameters:**
- `user` (principal): The user's principal address

**Returns:** `(response bool uint)` - true if user meets thresholds, false otherwise

---

### Private Functions

##### `calculate-wellness-tokens`

Calculates the number of wellness tokens based on metrics.

**Formula:**
```
tokens = base-amount × (100 + screen-reduction) × (100 + detox-days × 3) / 10000
```

**Parameters:**
- `screen-reduction` (uint): Screen time reduction percentage
- `detox-days` (uint): Number of detox days

**Returns:** `uint` - Calculated token amount

**Example Calculations:**
- 20% reduction, 7 days: 1,000,000 × 120 × 121 / 10,000 = 1,452,000 tokens
- 50% reduction, 30 days: 1,000,000 × 150 × 190 / 10,000 = 2,850,000 tokens

## Deployment Guide

### Local Development with Clarinet

1. Start a local Clarinet console:

```bash
clarinet console
```

2. Deploy the contract in the console:

```clarity
(contract-call? .WellnessDerivs register-oracle tx-sender)
```

### Testnet Deployment

1. Configure your `Clarinet.toml` with testnet settings:

```toml
[network]
name = "testnet"
```

2. Deploy to testnet:

```bash
clarinet deploy --testnet
```

3. Note the deployed contract address for integration.

### Mainnet Deployment

1. Ensure thorough testing on testnet.

2. Update configuration for mainnet:

```toml
[network]
name = "mainnet"
```

3. Deploy to mainnet:

```bash
clarinet deploy --mainnet
```

4. Verify contract deployment on Stacks Explorer.

### Post-Deployment Steps

1. **Register Initial Oracles**: Immediately register trusted oracle addresses:

```clarity
(contract-call? .WellnessDerivs register-oracle '<oracle-principal>)
```

2. **Verify Oracle Registration**: Confirm oracles are properly registered:

```clarity
(contract-call? .WellnessDerivs is-authorized-oracle '<oracle-principal>)
```

3. **Test Oracle Submissions**: Have oracles submit test metrics to verify functionality.

4. **Monitor Contract**: Set up monitoring for contract interactions and token minting events.

## Security Notes

### Access Control

- **Owner Privileges**: The contract owner (deployer) has exclusive rights to:
  - Register new oracles
  - Deactivate oracles
  - Toggle oracle registration
  - These privileges cannot be transferred or revoked

- **Oracle Permissions**: Only authorized oracles can:
  - Submit wellness metrics for users
  - Update existing user metrics
  - Oracle authorization can be revoked by the owner

- **User Permissions**: Users can only:
  - Mint derivatives based on their own metrics
  - Transfer their own wellness tokens
  - Burn their own derivatives

### Validation and Constraints

- **Metrics Validation**: Screen time reduction is capped at 100% to prevent invalid data
- **Threshold Enforcement**: Users must meet minimum requirements before minting
- **NFT Limit**: Each user can hold a maximum of 100 derivatives to prevent unbounded list growth
- **Amount Validation**: Token transfers must be greater than zero

### Oracle Trust Model

- **Centralized Trust**: The system relies on authorized oracles for data integrity
- **Oracle Reputation**: Oracle statistics are tracked for accountability
- **Single Oracle per User**: Each user's metrics are associated with one oracle (the last submitter)
- **No Oracle Slashing**: The contract does not implement automatic oracle penalties

### Potential Risks

1. **Oracle Manipulation**: Malicious or compromised oracles could submit false metrics
   - **Mitigation**: Careful oracle selection and monitoring of oracle statistics

2. **Owner Centralization**: The contract owner has significant control
   - **Mitigation**: Use a multi-sig wallet or DAO for owner operations in production

3. **Metric Gaming**: Users might manipulate behavior tracking systems
   - **Mitigation**: Use robust off-chain tracking with multiple data sources

4. **Derivative Limit**: Users reaching the 100 derivative limit cannot mint more
   - **Mitigation**: Encourage users to burn inactive derivatives

### Best Practices

1. **Oracle Management**:
   - Use multiple independent oracles for data redundancy
   - Regularly audit oracle submissions
   - Implement off-chain oracle reputation systems

2. **Owner Operations**:
   - Use hardware wallets for owner keys
   - Consider multi-sig ownership for production deployments
   - Implement governance processes for oracle registration

3. **User Education**:
   - Clearly communicate minimum thresholds
   - Explain token calculation formulas
   - Provide tools to check qualification status

4. **Monitoring**:
   - Track total tokens minted
   - Monitor oracle activity patterns
   - Alert on unusual minting patterns

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Economic modeling of token distribution
- Stress testing with high transaction volumes
- Review of oracle integration security

## License

ISC

---

**Contract Version**: 1.0.0
**Clarity Version**: 3
**Stacks Blockchain**: Compatible with Stacks 2.0+

For questions, issues, or contributions, please refer to the project repository.
