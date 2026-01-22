# Tokenized Fund System

A complete blockchain-based tokenized fund system that enforces compliance by cryptographically linking every on-chain transaction to off-chain database records. This system extends ERC-20 to require metadata hashes on all state-changing operations.

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   NestJS API    │    │  FundToken      │    │   Database      │
│   (Backend)     │◄──►│  Smart Contract │◄──►│   (Off-chain)   │
│                 │    │                 │    │                 │
│ • REST Endpoints│    │ • ERC-20 +      │    │ • User records  │
│ • ethers.js v6  │    │   metadata req  │    │ • Transactions  │
│ • Swagger docs  │    │ • Compliance    │    │ • Audit trail   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
        │                       │                       │
        └───────────────────────┼───────────────────────┘
                                ▼
                       ┌─────────────────┐
                       │   Blockchain    │
                       │   (Ethereum)    │
                       └─────────────────┘
```

## Project Structure

```
poc/
├── contracts/                    # Foundry project
│   ├── src/
│   │   └── FundToken.sol         # ERC-20 token with compliance
│   ├── test/
│   │   └── FundToken.t.sol       # Comprehensive test suite
│   ├── script/
│   │   └── FundToken.s.sol       # Deployment script
│   └── foundry.toml              # Foundry configuration
│
├── backend/                      # NestJS API server
│   ├── src/
│   │   ├── blockchain/
│   │   │   ├── blockchain.controller.ts  # REST endpoints
│   │   │   ├── blockchain.service.ts     # Contract interaction
│   │   │   └── blockchain.module.ts      # Module definition
│   │   ├── app.module.ts         # Main app module
│   │   └── main.ts               # App bootstrap + Swagger
│   ├── .env.example              # Environment template
│   └── package.json              # Dependencies
│
└── README.md                     # This file
```

## Key Features

### 🔒 Compliance Enforcement
- **Mandatory Metadata**: Every token operation requires a cryptographic hash
- **Blocked Standard Functions**: Standard ERC-20 functions revert to prevent unaudited transfers
- **Cryptographic Linking**: On-chain transactions linked to off-chain compliance data

### 🛠 Technical Implementation
- **Overloaded Functions**: Smart contract demonstrates proper function overloading
- **ethers.js v6**: Backend shows correct pattern for calling overloaded functions
- **Event-Driven**: All operations emit custom events for indexing and auditing

### 📚 API Documentation
- **Swagger UI**: Interactive API documentation at `/api`
- **Input Validation**: Comprehensive DTO validation
- **Error Handling**: Proper HTTP status codes and error responses

## Quick Start

### Prerequisites

- **Foundry**: For smart contract development and testing
- **Node.js 18+**: For the backend API
- **npm**: Package manager
- **Ethereum Network**: Local (Anvil), testnet, or mainnet

### 1. Smart Contract Setup

```bash
cd contracts

# Install dependencies
forge install

# Run tests
forge test -vv

# Deploy locally
anvil &
forge script script/FundToken.s.sol --rpc-url http://127.0.0.1:8545 --broadcast
```

### 2. Backend API Setup

```bash
cd ../backend

# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env with your contract address and private key

# Start development server
npm run start:dev
```

### 3. Access API Documentation

- **API Server**: http://localhost:3000
- **Swagger Documentation**: http://localhost:3000/api

## Usage Examples

### Generate Metadata Hash

Before any token operation, generate a compliance hash:

```bash
curl -X POST http://localhost:3000/blockchain/generate-metadata-hash \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user_12345",
    "txId": "tx_98765",
    "timestamp": 1704067200,
    "region": "US-WEST"
  }'
```

### Mint Tokens (Admin Only)

```bash
curl -X POST http://localhost:3000/blockchain/mint \
  -H "Content-Type: application/json" \
  -d '{
    "to": "0x742d35Cc6634C0532925a3b844Bc454e4438f44e",
    "amount": 1000,
    "metadataHash": "0x1234567890abcdef..."
  }'
```

### Transfer Tokens

```bash
curl -X POST http://localhost:3000/blockchain/transfer \
  -H "Content-Type: application/json" \
  -d '{
    "to": "0x742d35Cc6634C0532925a3b844Bc454e4438f44e",
    "amount": 250,
    "metadataHash": "0x9876543210fedcba..."
  }'
```

## Critical Implementation Details

### Overloaded Function Calls in ethers.js v6

The system demonstrates the essential pattern for calling overloaded smart contract functions:

```typescript
// ❌ INCORRECT - Ambiguous function error
await contract.transfer(to, amount, hash);

// ✅ CORRECT - Use full function signature
await contract['transfer(address,uint256,bytes32)'](to, amount, hash);
```

### Metadata Hash Generation

Hashes are generated using the same algorithm as Solidity:

```typescript
const hash = ethers.keccak256(
  ethers.solidityPacked(
    ['string', 'string', 'uint256', 'string'],
    [userId, txId, timestamp, region]
  )
);
```

### Smart Contract Events

All operations emit custom events for compliance tracking:

```solidity
event TransferWithMetadata(
    address indexed from,
    address indexed to,
    uint256 amount,
    bytes32 indexed metadataHash
);
```

## Testing

### Smart Contract Tests

```bash
cd contracts
forge test -vv
```

Tests cover:
- ✅ Standard function blocking
- ✅ Overloaded function success
- ✅ Event emission verification
- ✅ Access control (only owner can mint)
- ✅ Balance and supply validation

### API Tests

```bash
cd backend
npm run test:e2e
```

## Deployment

### Local Development

1. Start local Ethereum network:
```bash
anvil
```

2. Deploy contract:
```bash
cd contracts
forge script script/FundToken.s.sol --rpc-url http://127.0.0.1:8545 --broadcast --private-key $PRIVATE_KEY
```

3. Update backend `.env` with contract address

4. Start API server:
```bash
cd backend
npm run start:dev
```

### Production Deployment

1. Deploy contract to testnet/mainnet using your preferred method
2. Update environment variables
3. Deploy backend using Docker or cloud platform
4. Configure reverse proxy and SSL

## Security Considerations

- **Private Key Protection**: Never commit private keys to version control
- **Rate Limiting**: Implement API rate limiting in production
- **Input Sanitization**: All inputs are validated and sanitized
- **Error Handling**: Sensitive information not exposed in errors
- **HTTPS Only**: Always use encrypted connections

## Compliance Architecture

The system ensures every token transaction is auditable:

1. **Pre-Transaction**: Backend generates metadata hash from database fields
2. **On-Chain**: Contract verifies metadata hash is provided
3. **Post-Transaction**: Events emitted for indexing and monitoring
4. **Off-Chain**: Database records link to on-chain transactions

## Contributing

1. Follow existing code style and patterns
2. Add comprehensive tests for new features
3. Update API documentation for endpoint changes
4. Include proper error handling and validation
5. Update this README for significant changes

## License

MIT License - see individual project LICENSE files for details.

## Architecture Flow

```mermaid
sequenceDiagram
    participant Client
    participant API as NestJS API
    participant Contract as FundToken
    participant DB as Database

    Client->>API: Request operation (mint/burn/transfer)
    API->>DB: Fetch compliance data
    API->>API: Generate metadataHash
    API->>Contract: Call overloaded function with hash
    Contract->>Contract: Execute operation + emit event
    Contract-->>API: Transaction receipt
    API-->>Client: Success response

    Note over DB,Contract: Cryptographic link ensures<br/>compliance and auditability
```

## Support

For questions or issues:
- Check the API documentation at `/api`
- Review the test suites for usage examples
- Examine the smart contract events for transaction tracking