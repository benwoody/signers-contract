// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/Signers.sol";
import "../src/MockPriceFeed.sol";

contract DeployLocal is Script {
    function run() external {
        // Anvil default private key
        uint256 deployerPrivateKey = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

        vm.startBroadcast(deployerPrivateKey);

        // Deploy mock price feed with $3175 ETH price (8 decimals)
        MockPriceFeed mockPriceFeed = new MockPriceFeed(317500000000);
        console.log("MockPriceFeed deployed to:", address(mockPriceFeed));

        // Deploy Signers contract
        Signers signers = new Signers(address(mockPriceFeed));
        console.log("Signers deployed to:", address(signers));

        vm.stopBroadcast();
    }
}
