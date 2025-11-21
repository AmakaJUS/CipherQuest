# CipherQuest

A Bitcoin-native gaming platform built on the Stacks ecosystem that brings decentralized gameplay and real economic value to blockchain gaming.

## Overview

CipherQuest is a Web3 gaming protocol that enables players to complete quests, earn experience, level up, and claim rewards backed by Bitcoin. The game leverages Stacks' settlement on Bitcoin to provide true Bitcoin-native asset ownership and transparent, immutable game mechanics.

## Features

- **Player Progression System**: Track experience, levels, and quest completion
- **Quest Management**: Create, start, and complete quests with configurable rewards and difficulty
- **Reward System**: Earn STX tokens for completing quests
- **Transparent Mechanics**: All game logic is on-chain and verifiable
- **Bitcoin Settlement**: All rewards ultimately settle on Bitcoin through Stacks

## How It Works

1. **Initialize Account**: New players call `initialize-player` to create their profile
2. **Create Quests**: Admins create quests with rewards and difficulty levels
3. **Start Quest**: Players begin a quest and track progress
4. **Complete Quest**: Submit proof of completion to finish the quest and earn rewards
5. **Claim Rewards**: Withdraw earned STX to their wallet

## Smart Contract Architecture

### Data Maps

- **players**: Stores player stats (level, experience, balance, quests-completed)
- **quests**: Contains quest metadata (name, reward, difficulty, active status)
- **player-quest-progress**: Tracks individual quest completion per player

### Key Functions

#### Public Functions

- `initialize-player`: Create a new player account
- `create-quest(name, reward, difficulty)`: Create a new quest (admin only)
- `start-quest(quest-id)`: Begin a quest
- `complete-quest(quest-id, proof)`: Finish a quest and claim rewards
- `claim-rewards()`: Withdraw earned STX tokens

#### Read-Only Functions

- `get-player-stats(player)`: View a player's statistics
- `get-quest-details(quest-id)`: Get quest information
- `get-player-quest-progress(player, quest-id)`: Check quest progress
- `get-total-rewards-distributed()`: View total rewards claimed

## Getting Started

### Prerequisites

- Stacks wallet (Hiro Wallet recommended)
- STX testnet tokens for transactions
- Clarity contract deployment tool (Clarinet)

### Deployment

```bash
# Install Clarinet
npm install -g clarinet

# Create a new project
clarinet create cipherquest

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Example

```clarity
;; Initialize as a player
(contract-call? .cipherquest initialize-player)

;; Start a quest (assuming quest-id 0 exists)
(contract-call? .cipherquest start-quest u0)

;; Complete the quest
(contract-call? .cipherquest complete-quest u0 u100)

;; Check your stats
(contract-call? .cipherquest get-player-stats tx-sender)
```

## Roadmap

- Phase 1: Core quest and reward system (Current)
- Phase 2: Leaderboards and seasonal competitions
- Phase 3: NFT-based unique items and cosmetics
- Phase 4: Multiplayer cooperative quests
- Phase 5: Decentralized governance for quest creation

## Technical Stack

- **Smart Contracts**: Clarity (Stacks)
- **Settlement Layer**: Bitcoin
- **Blockchain Platform**: Stacks 2.0

## Security Considerations

- Admin-only functions are protected with authorization checks
- Quest validation prevents invalid reward claims
- Error codes provide clear feedback for contract interactions
- All state changes are atomic and verifiable on-chain

## Contributing

We welcome contributions! Please open an issue or submit a pull request with improvements.
