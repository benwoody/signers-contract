// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

/// @title Signers - An on-chain guestbook
/// @author benwoodall.eth
/// @notice Allows visitors to sign with their wallet, capturing the ETH price at the moment of signing
/// @dev Uses Chainlink Price Feeds for ETH/USD price data
contract Signers {
    /// @notice Chainlink price feed for ETH/USD
    AggregatorV3Interface internal priceFeed;

    /// @notice Represents a single signature entry
    /// @param signer The address that signed
    /// @param timestamp Unix timestamp when the signature was recorded
    /// @param ethPriceUSD ETH price in USD with 8 decimals (from Chainlink)
    struct Signature {
        address signer;
        uint256 timestamp;
        uint256 ethPriceUSD;
    }

    /// @notice Array of all signatures in chronological order
    Signature[] public signatures;

    /// @notice Tracks whether an address has already signed
    mapping(address => bool) public hasSigned;

    /// @notice Emitted when a new signature is recorded
    /// @param signer The address that signed
    /// @param timestamp Unix timestamp of the signature
    /// @param ethPriceUSD ETH price at time of signing (8 decimals)
    /// @param totalSigners Total number of signers after this signature
    event Signed(
        address indexed signer,
        uint256 timestamp,
        uint256 ethPriceUSD,
        uint256 totalSigners
    );

    /// @notice Initializes the contract with a Chainlink price feed
    /// @param _priceFeed Address of the Chainlink ETH/USD price feed
    constructor(address _priceFeed) {
        priceFeed = AggregatorV3Interface(_priceFeed);
    }

    /// @notice Sign the guestbook with your wallet
    /// @dev Each address can only sign once. Captures current ETH price from Chainlink.
    function sign() external {
        require(!hasSigned[msg.sender], "Already signed");

        (, int256 price, , , ) = priceFeed.latestRoundData();

        signatures.push(
            Signature({
                signer: msg.sender,
                timestamp: block.timestamp,
                ethPriceUSD: uint256(price)
            })
        );

        hasSigned[msg.sender] = true;

        emit Signed(msg.sender, block.timestamp, uint256(price), signatures.length);
    }

    /// @notice Get the total number of signatures
    /// @return The count of all signatures
    function getSignatureCount() external view returns (uint256) {
        return signatures.length;
    }

    /// @notice Get a single signature by index
    /// @param index The index of the signature (0-based)
    /// @return signer The address that signed
    /// @return timestamp Unix timestamp of the signature
    /// @return ethPriceUSD ETH price at time of signing (8 decimals)
    function getSignature(
        uint256 index
    )
        external
        view
        returns (address signer, uint256 timestamp, uint256 ethPriceUSD)
    {
        require(index < signatures.length, "Index out of bounds");
        Signature memory sig = signatures[index];
        return (sig.signer, sig.timestamp, sig.ethPriceUSD);
    }

    /// @notice Get multiple signatures in a batch for efficient pagination
    /// @param startIndex The starting index (0-based)
    /// @param count Maximum number of signatures to return
    /// @return signers Array of signer addresses
    /// @return timestamps Array of signature timestamps
    /// @return ethPrices Array of ETH prices at signing time
    function getSignatures(
        uint256 startIndex,
        uint256 count
    )
        external
        view
        returns (
            address[] memory signers,
            uint256[] memory timestamps,
            uint256[] memory ethPrices
        )
    {
        uint256 total = signatures.length;
        require(startIndex < total, "Start index out of bounds");

        uint256 endIndex = startIndex + count;
        if (endIndex > total) {
            endIndex = total;
        }

        uint256 resultCount = endIndex - startIndex;
        signers = new address[](resultCount);
        timestamps = new uint256[](resultCount);
        ethPrices = new uint256[](resultCount);

        for (uint256 i = 0; i < resultCount; i++) {
            Signature memory sig = signatures[startIndex + i];
            signers[i] = sig.signer;
            timestamps[i] = sig.timestamp;
            ethPrices[i] = sig.ethPriceUSD;
        }
    }
}
