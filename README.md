# Anti-Bot Token (ABT)

A SIP-010 compliant fungible token smart contract built on the Stacks blockchain with comprehensive anti-bot protection mechanisms.

## Overview

Anti-Bot Token implements multiple layers of protection to prevent automated trading bots and malicious actors from manipulating token transactions. This contract provides a secure foundation for token launches while maintaining full SIP-010 standard compliance.

## Features

### SIP-010 Compliance
- Fully implements the SIP-010 fungible token standard
- Compatible with all Stacks wallets and DEXs
- Standard transfer, balance, and metadata functions

### Anti-Bot Mechanisms

#### 1. **Transfer Cooldown**
- Configurable cooldown period between transfers (default: 10 blocks)
- Prevents rapid-fire bot transactions
- Whitelist and contract owner bypass this restriction

#### 2. **Maximum Transfer Limit**
- Per-transaction transfer limit (default: 10,000 tokens)
- Prevents large dumps by automated systems
- Configurable by contract owner
- Whitelist and contract owner bypass this restriction

#### 3. **Blacklist System**
- Block specific addresses from trading
- Immediate enforcement on all transfers
- Owner-controlled management

#### 4. **Whitelist System**
- Optional whitelist-only trading mode
- Allows trusted addresses to trade freely
- Bypasses cooldown and transfer limits
- Perfect for initial distribution phase

#### 5. **Trading Pause**
- Global trading enable/disable switch
- Useful for initial setup and emergency situations
- Whitelist addresses can trade even when paused

## Token Specifications

- **Name:** AntiBotToken
- **Symbol:** ABT
- **Decimals:** 6
- **Total Supply:** 1,000,000,000,000 (1 trillion with 6 decimals)
- **Network:** Stacks Blockchain

## Smart Contract Functions

### SIP-010 Standard Functions

#### `get-name`
Returns the token name.
```clarity
(contract-call? .anti-bot-token get-name)
```

#### `get-symbol`
Returns the token symbol.
```clarity
(contract-call? .anti-bot-token get-symbol)
```

#### `get-decimals`
Returns the number of decimals.
```clarity
(contract-call? .anti-bot-token get-decimals)
```

#### `get-balance`
Returns the balance of a specified account.
```clarity
(contract-call? .anti-bot-token get-balance 'SP...)
```

#### `get-total-supply`
Returns the total token supply.
```clarity
(contract-call? .anti-bot-token get-total-supply)
```

#### `transfer`
Transfers tokens from sender to recipient.
```clarity
(contract-call? .anti-bot-token transfer u1000000 tx-sender 'SP... none)
```

### Anti-Bot Query Functions

#### `is-blacklisted`
Check if an address is blacklisted.
```clarity
(contract-call? .anti-bot-token is-blacklisted 'SP...)
```

#### `is-whitelisted`
Check if an address is whitelisted.
```clarity
(contract-call? .anti-bot-token is-whitelisted 'SP...)
```

#### `get-last-transfer-block`
Get the last block height when an address transferred tokens.
```clarity
(contract-call? .anti-bot-token get-last-transfer-block 'SP...)
```

#### `get-transfer-cooldown`
Get the current cooldown period in blocks.
```clarity
(contract-call? .anti-bot-token get-transfer-cooldown)
```

#### `get-max-transfer-per-tx`
Get the maximum transfer amount per transaction.
```clarity
(contract-call? .anti-bot-token get-max-transfer-per-tx)
```

#### `is-trading-enabled`
Check if trading is currently enabled.
```clarity
(contract-call? .anti-bot-token is-trading-enabled)
```

### Admin Functions (Owner Only)

#### `add-to-blacklist`
Add an address to the blacklist.
```clarity
(contract-call? .anti-bot-token add-to-blacklist 'SP...)
```

#### `remove-from-blacklist`
Remove an address from the blacklist.
```clarity
(contract-call? .anti-bot-token remove-from-blacklist 'SP...)
```

#### `add-to-whitelist`
Add an address to the whitelist.
```clarity
(contract-call? .anti-bot-token add-to-whitelist 'SP...)
```

#### `remove-from-whitelist`
Remove an address from the whitelist.
```clarity
(contract-call? .anti-bot-token remove-from-whitelist 'SP...)
```

#### `set-transfer-cooldown`
Update the transfer cooldown period.
```clarity
(contract-call? .anti-bot-token set-transfer-cooldown u15)
```

#### `set-max-transfer-per-tx`
Update the maximum transfer limit.
```clarity
(contract-call? .anti-bot-token set-max-transfer-per-tx u50000000000)
```

#### `enable-trading`
Enable public trading.
```clarity
(contract-call? .anti-bot-token enable-trading)
```

#### `pause-trading`
Pause public trading.
```clarity
(contract-call? .anti-bot-token pause-trading)
```

#### `enable-whitelist`
Enable whitelist-only mode.
```clarity
(contract-call? .anti-bot-token enable-whitelist)
```

#### `disable-whitelist`
Disable whitelist-only mode.
```clarity
(contract-call? .anti-bot-token disable-whitelist)
```

#### `mint`
Mint tokens to a recipient (owner only).
```clarity
(contract-call? .anti-bot-token mint u1000000000000 'SP...)
```

#### `set-token-uri`
Set the token metadata URI.
```clarity
(contract-call? .anti-bot-token set-token-uri (some u"https://example.com/token-metadata.json"))
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function can only be called by contract owner |
| u101 | err-not-token-owner | Sender doesn't own the tokens being transferred |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-transfer-cooldown | Transfer attempted before cooldown period expired |
| u104 | err-max-transfer-exceeded | Transfer amount exceeds maximum limit |
| u105 | err-blacklisted | Address is blacklisted |
| u106 | err-not-whitelisted | Address is not whitelisted (when whitelist is enabled) |
| u107 | err-trading-paused | Trading is currently paused |

## Deployment Guide

### Prerequisites
- Stacks CLI installed
- Testnet or mainnet STX for deployment
- Clarinet for local testing (optional)

### Steps

1. **Test Locally (Recommended)**
   ```bash
   clarinet console
   ```

2. **Deploy to Testnet**
   ```bash
   stacks deploy anti-bot-token.clar --network testnet
   ```

3. **Initial Configuration**
   ```clarity
   ;; Mint initial supply
   (contract-call? .anti-bot-token mint u1000000000000 tx-sender)
   
   ;; Add trusted addresses to whitelist
   (contract-call? .anti-bot-token add-to-whitelist 'SP...)
   
   ;; Configure anti-bot parameters
   (contract-call? .anti-bot-token set-transfer-cooldown u10)
   (contract-call? .anti-bot-token set-max-transfer-per-tx u10000000000)
   
   ;; Enable trading when ready
   (contract-call? .anti-bot-token enable-trading)
   ```

4. **Deploy to Mainnet**
   ```bash
   stacks deploy anti-bot-token.clar --network mainnet
   ```

## Usage Scenarios

### Scenario 1: Initial Token Launch
1. Deploy contract with trading paused and whitelist enabled
2. Mint total supply to owner
3. Add early investors/team to whitelist
4. Distribute tokens to whitelisted addresses
5. Disable whitelist when ready for public trading
6. Enable trading

### Scenario 2: Preventing Bot Manipulation
1. Set appropriate cooldown (e.g., 10-20 blocks)
2. Set maximum transfer limit based on desired liquidity
3. Monitor for suspicious activity
4. Add malicious actors to blacklist

### Scenario 3: Emergency Response
1. Detect unusual trading patterns
2. Pause trading immediately
3. Investigate and identify bad actors
4. Add to blacklist
5. Resume trading

## Security Considerations

- **Owner Key Security:** The contract owner has significant control. Use a hardware wallet or multisig for the owner address.
- **Whitelist Management:** Carefully vet addresses before adding to whitelist.
- **Cooldown Configuration:** Balance between bot prevention and user experience.
- **Transfer Limits:** Set limits appropriate for your tokenomics and market cap.

## Testing

Run the included test suite with Clarinet:

```bash
clarinet test
```

Key test scenarios:
- SIP-010 compliance
- Transfer cooldown enforcement
- Maximum transfer limits
- Blacklist/whitelist functionality
- Trading pause mechanism
- Owner-only function protection

## Integration Examples

### DEX Integration
```clarity
;; DEXs should be added to whitelist for optimal trading
(contract-call? .anti-bot-token add-to-whitelist .dex-contract)
```

### Wallet Integration
Standard SIP-010 implementation allows seamless integration with:
- Hiro Wallet
- Xverse
- Leather Wallet
- And all other Stacks-compatible wallets

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass
- New features include appropriate tests
- Documentation is updated