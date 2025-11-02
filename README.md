# Decentralized Domain System

A blockchain-based domain name system with true ownership. Features human-readable addresses, subdomain creation, domain trading, and censorship-resistant website hosting for decentralized web infrastructure.

## Overview

This project implements a decentralized naming system on the Stacks blockchain using Clarity smart contracts. Users can register human-readable domain names, resolve them to blockchain addresses, create subdomains, and trade domains in a completely decentralized manner without centralized control or censorship.

## Features

### Domain Registry Contract
- **Domain Registration**: Register unique domains with ownership records on the blockchain
- **DNS-like Resolution**: Resolve human-readable names to blockchain addresses
- **Renewal Management**: Handle domain renewals and expiration mechanisms
- **Subdomain Support**: Create and manage unlimited subdomains under owned domains
- **Trading System**: Transfer domain ownership between parties
- **Censorship Resistance**: No single point of failure or central authority

## Smart Contracts

### domain-registry.clar
The core contract that powers the decentralized domain name system:
- Registers domains with unique names and ownership records
- Maps domain names to blockchain addresses
- Manages domain expiration and renewal logic
- Supports hierarchical subdomain creation
- Enables marketplace integration for domain trading
- Maintains DNS-like resolution capabilities

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Framework

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd decentralized-domain-system

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
clarinet test
```

## Contract Architecture

### Data Structures
- **Domain Registry**: Maps domain names to owner addresses
- **Resolution Map**: Links domain names to target addresses
- **Expiration Tracking**: Manages domain renewal dates
- **Subdomain Hierarchy**: Parent-child domain relationships

### Key Functions
- `register-domain`: Claim a new domain name
- `resolve-domain`: Lookup address for a domain
- `renew-domain`: Extend domain registration period
- `create-subdomain`: Add subdomain under owned domain
- `transfer-domain`: Change domain ownership

## Domain Naming Rules

- Lowercase alphanumeric characters
- Hyphens allowed (not at start or end)
- Length: 3-64 characters
- No profanity or restricted terms
- First-come, first-served registration

## Security

- Ownership verified on-chain for all operations
- Domain names are immutable once registered
- Renewal required to maintain ownership
- Subdomain control restricted to parent domain owner
- No centralized admin privileges

## Use Cases

- Decentralized identity systems
- Blockchain address aliasing
- Censorship-resistant website hosting
- Decentralized application naming
- Cross-platform identity resolution

## Roadmap

- [ ] Implement domain marketplace
- [ ] Add DNS record types support
- [ ] Integrate with decentralized storage
- [ ] Cross-chain domain resolution
- [ ] Mobile wallet integration
- [ ] Domain auction system

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - see LICENSE file for details

## Support

For questions and support, please open an issue in the GitHub repository.
