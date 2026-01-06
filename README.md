
## Overview

MerchX is a blockchain-based authentication system designed to verify the authenticity of limited-edition event merchandise through non-fungible tokens (NFTs). Each physical item from exclusive drops receives a corresponding digital proof on the Stacks blockchain, creating an immutable record of ownership and authenticity.

## Purpose

Event merchandise, particularly from concerts, festivals, sports events, and exclusive brand collaborations, often faces counterfeiting issues. MerchX solves this by:

- **Authenticating Limited Drops**: Every piece of merchandise is paired with a unique NFT proof at creation
- **Verifying Ownership**: Transfer of physical items can be tracked through NFT ownership
- **Preventing Counterfeits**: Only merchandise with valid blockchain proofs are considered authentic
- **Building Provenance**: Complete history of ownership from initial drop to current holder

## How It Works

### For Event Organizers

1. Register as an authorized event organizer on the platform
2. Create event drops with specific merchandise details (name, description, quantity)
3. Mint NFT proofs for each physical item produced
4. Distribute physical merchandise with embedded/attached proof identifiers

### For Merchandise Owners

1. Receive physical merchandise with unique proof identifier
2. Verify authenticity by checking the blockchain record
3. Transfer ownership when selling or gifting the item
4. View complete history of the merchandise lineage

### For Buyers/Collectors

1. Check if merchandise has an associated NFT proof before purchasing
2. Request transfer from current owner
3. Verify the proof hasn't been reported as lost or stolen
4. Access full provenance information

## Core Features

- **Event Organizer Registration**: Authorized entities can register to create merchandise drops
- **Drop Creation**: Define event details, merchandise specifics, and quantity limits
- **NFT Proof Minting**: Generate unique blockchain proofs for each physical item
- **Ownership Transfer**: Secure transfer mechanism between verified users
- **Authenticity Verification**: Public verification of any proof identifier
- **Proof Reporting**: Mark items as lost, stolen, or compromised
- **Provenance Tracking**: Complete ownership history for transparency
- **Drop Statistics**: Real-time data on minting progress and availability

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, MerchX leverages:

- **SIP-009 NFT Standard**: Compatible with ecosystem wallets and marketplaces
- **Principal-based Ownership**: Secure identity verification through blockchain addresses
- **Immutable Records**: Permanent storage of all authentication data
- **Efficient Indexing**: Fast lookup of proofs, drops, and organizer information

## Use Cases

- **Music Festival Merchandise**: Authenticate official tour merchandise and limited vinyl releases
- **Sports Event Collectibles**: Verify championship memorabilia and signed items
- **Fashion Collaborations**: Protect exclusive streetwear drops and designer partnerships
- **Conference Swag**: Validate attendance and participation through branded merchandise
- **Gaming Convention Exclusives**: Authenticate limited-edition collectibles and promotional items

## Security Features

- Contract owner controls for administrative functions
- Organizer authorization system to prevent unauthorized drops
- Transfer validation to ensure only legitimate owners can move proofs
- Proof status tracking for reported compromised items
- Block-height timestamping for all significant events

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet (for deployment)
- Node.js environment (for testing)

### Installation

```bash
git clone <repository-url>
cd merchx
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Smart Contract Interface

The MerchX contract provides public functions for:

- Organizer registration and management
- Event drop creation and configuration
- NFT proof minting for merchandise
- Ownership transfers between users
- Proof verification and status checking
- Reporting compromised proofs

## License

MIT License - See LICENSE file for details

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

---

**MerchX** - Bringing authenticity to the physical world through blockchain verification.
