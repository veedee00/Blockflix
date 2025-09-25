[README.md](https://github.com/user-attachments/files/22537961/README.md)

# Blockflix Subscription Contract

A Clarity smart contract for managing subscription-based access to premium content on the Stacks blockchain.

## Overview

This contract implements a subscription system where users pay STX tokens to gain time-limited access to premium features. Subscriptions are tracked using blockchain block heights as timestamps.

## Features

### Core Functionality
- **Paid Subscriptions**: Users pay 1 STX per month for access
- **Block-based Timing**: Uses Stacks block height for subscription expiry (5000 blocks ≈ 1 month)
- **Access Control**: Protected functions require active subscriptions
- **Subscription Management**: Check status, expiry, and remaining time

### Constants
- `PRICE-PER-MONTH`: 1,000,000 microSTX (1 STX) per month
- Error codes for different failure scenarios

## Data Structure

```clarity
subscriptions: Map<Principal, {expires-at: uint}>
```
Stores subscription data with user addresses as keys and expiry block heights as values.

## Public Functions

### `subscribe(months: uint) -> (response uint uint)`
Purchase a subscription for the specified number of months.
- **Parameters**: `months` - Number of months to subscribe
- **Payment**: Automatically transfers STX from caller to contract
- **Returns**: Block height when subscription expires
- **Errors**: Invalid months, insufficient payment

### `access-premium-content() -> (response string uint)`
Example protected function requiring active subscription.
- **Returns**: Success message if user has valid subscription
- **Errors**: Forbidden if no active subscription

## Read-Only Functions

### `is-subscribed(user: principal) -> bool`
Check if a user has an active subscription.

### `get-subscription-expiry(user: principal) -> (optional {expires-at: uint})`
Get subscription details for a user.

### `get-price-per-month() -> uint`
Returns the current subscription price (1 STX in microSTX).

### `calculate-cost(months: uint) -> uint`
Calculate total cost for given number of months.

### `get-remaining-blocks(user: principal) -> (optional uint)`
Get remaining subscription time in blocks.

## Error Codes

- `ERR-INSUFFICIENT-PAYMENT` (400): Payment issues
- `ERR-FORBIDDEN` (403): Access denied - no active subscription
- `ERR-INVALID-MONTHS` (422): Invalid subscription duration

## Usage Example

```clarity
;; Subscribe for 3 months (costs 3 STX)
(contract-call? .blockflix subscribe u3)

;; Check if user has active subscription
(contract-call? .blockflix is-subscribed 'SP1ABC...)

;; Access premium content (requires active subscription)
(contract-call? .blockflix access-premium-content)
```

## Technical Details

- **Block Time Assumption**: ~5000 blocks per month
- **Payment Method**: STX transfers to contract address
- **Subscription Overwrites**: New subscriptions replace existing ones
- **Time Reference**: Uses `stacks-block-height` for all timing calculations

## Security Features

- Input validation for subscription duration
- Automatic payment verification
- Access control for premium functions
- Consistent error handling
