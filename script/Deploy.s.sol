// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/Signers.sol";

contract DeploySigners is Script {
    // Chainlink ETH/USD Price Feed on Ethereum Mainnet
    address constant MAINNET_ETH_USD_FEED = 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419;

    // Chainlink ETH/USD Price Feed on Sepolia Testnet
    address constant SEPOLIA_ETH_USD_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    function run() external returns (Signers) {
        // Determine price feed based on chain
        address priceFeed;
        if (block.chainid == 1) {
            priceFeed = MAINNET_ETH_USD_FEED;
        } else if (block.chainid == 11155111) {
            priceFeed = SEPOLIA_ETH_USD_FEED;
        } else {
            revert("Unsupported chain");
        }

        // Uses keystore wallet passed via --account flag
        vm.startBroadcast();

        Signers signers = new Signers(priceFeed);

        vm.stopBroadcast();

        console.log("Signers deployed to:", address(signers));
        console.log("Using price feed:", priceFeed);

        return signers;
    }
}
