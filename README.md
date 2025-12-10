# Signers

An on-chain guestbook smart contract. Visitors sign with their Ethereum wallet, and the contract captures the ETH price at the moment of signing using Chainlink Price Feeds.

## Deployed Contract

**Mainnet:** [`0x42c410D1995D2609197A3c1F504e8b834BE046Ee`](https://etherscan.io/address/0x42c410D1995D2609197A3c1F504e8b834BE046Ee)

## Live Demo

- [benwoodall.com/signers/](https://benwoodall.com/signers/)
- [benwoodall.eth.limo/signers/](https://benwoodall.eth.limo/signers/)
- [bendoubleu.eth.limo/signers/](https://bendoubleu.eth.limo/signers/)
- [bendoubleu.llyxx.me/signers/](https://bendoubleu.llyxx.me/signers/)

## Features

- One signature per address (no duplicates)
- Captures ETH/USD price at signing time via Chainlink
- Batch getter for efficient pagination
- Events for indexing
- No admin functions (fully decentralized)

## Tech Stack

- Solidity ^0.8.20
- Foundry (Forge, Anvil, Cast)
- Chainlink Price Feeds

## Development

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

### Install Dependencies

```bash
forge install
```

### Build

```bash
forge build
```

### Test

```bash
forge test
```

### Test with Verbosity

```bash
forge test -vvv
```

### Gas Report

```bash
forge test --gas-report
```

### Local Development

```bash
# Start local node
anvil

# Deploy with mock price feed (in another terminal)
forge script script/DeployLocal.s.sol --rpc-url http://localhost:8545 --broadcast
```

## Deployment

### Using Keystore (Recommended)

```bash
# Import your key (one-time setup)
cast wallet import mykey --interactive

# Deploy to Sepolia
forge script script/Deploy.s.sol \
  --rpc-url https://ethereum-sepolia-rpc.publicnode.com \
  --account mykey \
  --sender YOUR_ADDRESS \
  --broadcast \
  --verify

# Deploy to Mainnet
forge script script/Deploy.s.sol \
  --rpc-url https://ethereum-rpc.publicnode.com \
  --account mykey \
  --sender YOUR_ADDRESS \
  --broadcast \
  --verify
```

## Contract Interface

```solidity
// Sign the guestbook
function sign() external;

// Check if address has signed
function hasSigned(address) external view returns (bool);

// Get total signature count
function getSignatureCount() external view returns (uint256);

// Get single signature
function getSignature(uint256 index) external view returns (
    address signer,
    uint256 timestamp,
    uint256 ethPriceUSD
);

// Batch get signatures (for pagination)
function getSignatures(uint256 startIndex, uint256 count) external view returns (
    address[] memory signers,
    uint256[] memory timestamps,
    uint256[] memory ethPrices
);
```

## Chainlink Price Feeds

- **Mainnet ETH/USD:** `0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419`
- **Sepolia ETH/USD:** `0x694AA1769357215DE4FAC081bf1f309aDC325306`

## License

MIT
