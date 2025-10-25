# Video Game Asset Marketplace

A decentralized cross-game digital asset marketplace built on Stacks blockchain for trading in-game items, skins, and characters between players.

## Overview

This platform enables players to trade digital game assets with provable ownership, fraud prevention, and transparent price discovery. The system supports creator royalties on resales, game studio integrations, rarity verification, and even asset rental for temporary use.

## Key Features

### Asset Registry
- **Provable Ownership**: Each in-game item is registered as a unique digital asset with complete trading history
- **Comprehensive Metadata**: Track item stats, rarity tier, acquisition method, and visual appearance
- **Authenticity Verification**: Cryptographic proof linked to game studio issuance prevents counterfeits
- **Cross-Game Portability**: Items can be used across multiple compatible titles (developer opt-in)
- **Price Discovery**: Complete ownership history and previous sale prices for informed trading
- **Asset Rental**: Owners can temporarily lease assets to other players for fees
- **Bundle Trading**: Package multiple items as collections for trade

### Trading Engine
- **Secure P2P Trading**: Escrow protection ensures both parties fulfill obligations before asset transfer
- **Multiple Trading Models**: Fixed price listings, auctions, and direct swap negotiations
- **Market Analytics**: Price trends, trading volume, and rarity distribution data
- **Creator Royalties**: Game studios and artists receive percentage of resale value perpetually
- **Fraud Prevention**: Identity verification, trade limits for new accounts, suspicious pattern detection
- **Game Integration**: Purchases automatically appear in player inventory
- **Gift System**: Transfer items between friends with security measures against theft

## Smart Contracts

### asset-registry.clar
Manages the registration, metadata, and lifecycle of in-game digital assets including ownership tracking, rental mechanisms, and cross-game portability.

### trading-engine.clar
Handles all trading operations including peer-to-peer exchanges, escrow services, market analytics, royalty enforcement, and fraud prevention.

## Technology Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- [Node.js](https://nodejs.org/) v16+

### Installation

```bash
# Clone the repository
git clone https://github.com/OluOgunleye/video-game-asset-marketplace.git

# Navigate to project directory
cd video-game-asset-marketplace

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
clarinet test tests/asset-registry_test.ts
```

## Contract Architecture

The system is built with two core contracts that work independently:

1. **Asset Registry**: Central repository for all digital assets with metadata and ownership tracking
2. **Trading Engine**: Marketplace functionality handling trades, auctions, and transactions

## Use Cases

- **Players**: Buy, sell, and trade in-game items with confidence
- **Game Studios**: Earn royalties on secondary market sales
- **Content Creators**: Monetize custom items and skins
- **Collectors**: Invest in rare digital assets across multiple games
- **Casual Players**: Rent high-value items for temporary use

## Security Features

- Cryptographic proof of authenticity
- Escrow-based trading to prevent fraud
- Identity verification for traders
- Suspicious activity detection
- Account theft prevention mechanisms
- Trade limits for new accounts

## Roadmap

- [ ] Multi-game studio partnerships
- [ ] Mobile app integration
- [ ] Advanced analytics dashboard
- [ ] Social trading features
- [ ] DAO governance for platform decisions
- [ ] Layer 2 scaling solutions

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting PRs.

## License

MIT License - see LICENSE file for details

## Contact

For questions and support, please open an issue in the GitHub repository.

---

Built with ❤️ for the gaming community on Stacks blockchain
