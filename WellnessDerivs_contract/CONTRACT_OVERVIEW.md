# WellnessDerivs Smart Contract

## Overview
A Clarity smart contract for the Stacks blockchain that implements a derivatives system for wellness tokens. The contract tracks digital wellness behaviors through on-chain oracles and mints derivative tokens based on screen time reduction and digital detox adoption.

## Key Features

### 1. **Dual Token System**
- **Wellness Tokens (FT)**: Fungible tokens representing wellness achievements
- **Wellness Derivatives (NFT)**: Non-fungible tokens that represent specific wellness milestones

### 2. **Oracle-Based Metrics Tracking**
- Authorized oracles submit wellness metrics for users
- Tracks two key metrics:
  - **Screen Time Reduction**: Percentage reduction (0-100%)
  - **Detox Days**: Consecutive days of digital detox

### 3. **Derivative Minting**
Users can mint derivative NFTs when they meet minimum thresholds:
- Minimum 20% screen time reduction
- Minimum 7 consecutive detox days

### 4. **Dynamic Token Calculation**
Wellness tokens are calculated based on:
```
base-amount × (1 + screen-reduction/100) × (1 + detox-days × 3/100)
```

## Main Functions

### Public Functions

#### Oracle Management (Owner Only)
- `register-oracle`: Register a new authorized oracle
- `deactivate-oracle`: Deactivate an existing oracle
- `toggle-oracle-registration`: Enable/disable oracle registration

#### Wellness Metrics
- `submit-wellness-metrics`: Oracle submits user wellness data
- `mint-derivative`: User mints a derivative NFT based on their metrics
- `burn-derivative`: Burn a derivative and its associated tokens

#### Token Transfers
- `transfer-wellness-tokens`: Transfer wellness tokens between users

### Read-Only Functions
- `get-user-metrics`: Get wellness metrics for a user
- `get-derivative-data`: Get data for a specific derivative
- `get-user-derivatives`: List all derivatives owned by a user
- `is-authorized-oracle`: Check if an address is an authorized oracle
- `get-oracle-stats`: Get statistics for an oracle
- `get-wellness-balance`: Get wellness token balance
- `qualifies-for-derivative`: Check if user meets minting requirements

## Usage Flow

1. **Contract owner** registers authorized oracles
2. **Oracles** submit wellness metrics for users
3. **Users** check if they qualify for minting
4. **Users** mint derivative NFTs (receives both NFT + wellness tokens)
5. **Users** can transfer wellness tokens or burn derivatives

## Constants

- `min-screen-time-reduction`: 20% (u20)
- `min-detox-days`: 7 days (u7)
- `base-token-amount`: 1,000,000 (1 token with 6 decimals)

## Error Codes

- `u100`: Owner only
- `u101`: Not authorized
- `u102`: Invalid oracle
- `u103`: Invalid amount
- `u104`: Derivative exists
- `u105`: Derivative not found
- `u106`: Insufficient balance
- `u107`: Oracle not registered
- `u108`: Invalid metrics
- `u109`: Threshold not met

## Contract Status
✅ Compiled successfully with Clarity 3
✅ Ready for deployment on Stacks blockchain
