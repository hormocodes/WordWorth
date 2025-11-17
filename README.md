# WordWorth - Decentralized Tipping for Content Creators

A Clarity smart contract built on the Stacks blockchain that enables direct, transparent tipping for bloggers, writers, and newsletter authors.

## Overview

WordWorth creates a decentralized tipping economy where readers can directly support their favorite content creators with STX tokens. Every tip is recorded on-chain for complete transparency, and creators maintain full control over their earnings.

## Features

### For Content Creators
- **Simple Registration**: One-time registration to start receiving tips
- **Direct Payments**: Tips are sent directly to your wallet (minus a small platform fee)
- **Earning Statistics**: Track total earnings and number of tips received
- **Profile Control**: Toggle your active status at any time
- **Transparent History**: All tips are permanently recorded on-chain

### For Supporters
- **Easy Tipping**: Send STX tips with a personal message (up to 280 characters)
- **Low Fees**: Only 2% platform fee
- **Tip History**: Track all tips you've sent
- **Message Support**: Include a note with your tip to show appreciation

### Platform Features
- **Transparent Fee Structure**: 2% platform fee automatically distributed
- **Global Statistics**: View total tips sent and number of creators
- **Immutable Records**: All transactions recorded with timestamps
- **Secure**: Built with Clarity for maximum security and predictability

## Smart Contract Functions

### Public Functions

#### `register-creator`
Register as a content creator to receive tips.
```clarity
(contract-call? .wordworth register-creator)
```
- **Returns**: `(ok true)` on successful registration, `(ok false)` if already registered
- **Cost**: Transaction fee only

#### `send-tip`
Send a tip to a registered creator.
```clarity
(contract-call? .wordworth send-tip <creator-principal> <amount> <message>)
```
- **Parameters**:
  - `creator`: Principal address of the content creator
  - `amount`: Amount of STX to tip (in microSTX)
  - `message`: Optional message up to 280 characters
- **Returns**: `(ok tip-id)` - unique identifier for the tip
- **Fee**: 2% platform fee + transaction fee
- **Example**: `(contract-call? .wordworth send-tip 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000000 u"Great article!")`

#### `toggle-creator-status`
Toggle your creator status between active and inactive.
```clarity
(contract-call? .wordworth toggle-creator-status)
```
- **Returns**: `(ok true)`
- **Note**: Only the creator can toggle their own status

### Read-Only Functions

#### `get-creator-info`
Get information about a creator.
```clarity
(contract-call? .wordworth get-creator-info <creator-principal>)
```
- **Returns**: Creator profile with total received, tip count, and active status

#### `get-tip-details`
Get details of a specific tip by ID.
```clarity
(contract-call? .wordworth get-tip-details <tip-id>)
```
- **Returns**: Tip information including sender, recipient, amount, message, and timestamp

#### `get-total-tips-sent`
Get the total number of tips sent through the platform.
```clarity
(contract-call? .wordworth get-total-tips-sent)
```

#### `get-total-creators`
Get the total number of registered creators.
```clarity
(contract-call? .wordworth get-total-creators)
```

#### `get-user-tips-sent`
Get total amount of tips sent by a specific user.
```clarity
(contract-call? .wordworth get-user-tips-sent <user-principal>)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-unauthorized` | Caller is not authorized for this action |
| u101 | `err-invalid-amount` | Tip amount must be greater than 0 |
| u102 | `err-transfer-failed` | STX transfer failed |
| u103 | `err-creator-not-found` | Creator is not registered |

## Fee Structure

- **Platform Fee**: 2% (200 basis points out of 10,000)
- **Example**: On a 1 STX tip, 0.02 STX goes to platform, 0.98 STX goes to creator

## Data Structures

### Creator Profile
```clarity
{
  total-received: uint,  // Total STX received (in microSTX)
  tip-count: uint,       // Number of tips received
  active: bool           // Whether creator is accepting tips
}
```

### Tip Record
```clarity
{
  from: principal,              // Tipper's address
  to: principal,                // Creator's address
  amount: uint,                 // Amount sent to creator (after fee)
  message: (string-utf8 280),   // Optional message
  timestamp: uint               // Block height when tip was sent
}
```

## Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the contract owner and receives platform fees
3. Creators can immediately register and start receiving tips

## Integration Guide

### For Web Applications

```javascript
// Example using @stacks/transactions
import { makeContractCall, standardPrincipalCV, uintCV, stringUtf8CV } from '@stacks/transactions';

// Send a tip
const txOptions = {
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'wordworth',
  functionName: 'send-tip',
  functionArgs: [
    standardPrincipalCV('ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG'),
    uintCV(1000000), // 1 STX in microSTX
    stringUtf8CV('Thank you for the great content!')
  ],
  network: stacksNetwork,
  // ... other options
};
```

## Security Considerations

- All STX transfers are atomic - either the entire transaction succeeds or fails
- Creator registration is permanent (cannot be unregistered)
- Tips are non-refundable once sent
- Contract owner is set at deployment and cannot be changed
- Platform fee is hardcoded at 2% (can be updated with admin function)

## Use Cases

1. **Blog Tipping**: Integrate into blogs for reader appreciation
2. **Newsletter Support**: Allow subscribers to tip authors
3. **Content Platforms**: Build a creator economy on Stacks
4. **Microtransactions**: Enable small, frequent tips for quality content
5. **Community Building**: Foster direct creator-supporter relationships

## Future Enhancements

Potential features for future versions:
- Subscription-based recurring tips
- Creator profiles with metadata
- Tip leaderboards
- Multiple payment tokens
- Withdrawal batching for gas optimization
- Creator verification system

## Support

For questions, issues, or contributions, please open an issue on the project repository.

---