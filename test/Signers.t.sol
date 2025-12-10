// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Signers.sol";
import "../src/MockPriceFeed.sol";

contract SignersTest is Test {
    Signers public signers;
    MockPriceFeed public priceFeed;

    address public alice = address(0x1);
    address public bob = address(0x2);

    // Redeclare event for expectEmit
    event Signed(
        address indexed signer,
        uint256 timestamp,
        uint256 ethPriceUSD,
        uint256 totalSigners
    );

    function setUp() public {
        priceFeed = new MockPriceFeed(317500000000); // $3175
        signers = new Signers(address(priceFeed));
    }

    function testSign() public {
        vm.prank(alice);
        signers.sign();

        assertEq(signers.getSignatureCount(), 1);
        assertTrue(signers.hasSigned(alice));
    }

    function testCannotSignTwice() public {
        vm.prank(alice);
        signers.sign();

        vm.prank(alice);
        vm.expectRevert("Already signed");
        signers.sign();
    }

    function testMultipleSigners() public {
        vm.prank(alice);
        signers.sign();

        vm.prank(bob);
        signers.sign();

        assertEq(signers.getSignatureCount(), 2);
    }

    function testGetSignature() public {
        vm.prank(alice);
        signers.sign();

        (address signer, uint256 timestamp, uint256 price) = signers.getSignature(0);
        assertEq(signer, alice);
        assertGt(timestamp, 0);
        assertEq(price, 317500000000);
    }

    function testGetSignatures() public {
        vm.prank(alice);
        signers.sign();

        vm.prank(bob);
        signers.sign();

        (
            address[] memory addrs,
            uint256[] memory timestamps,
            uint256[] memory prices
        ) = signers.getSignatures(0, 2);

        assertEq(addrs.length, 2);
        assertEq(addrs[0], alice);
        assertEq(addrs[1], bob);
        assertEq(prices[0], 317500000000);
        assertEq(prices[1], 317500000000);
        assertGt(timestamps[0], 0);
        assertGt(timestamps[1], 0);
    }

    function testSignedEvent() public {
        vm.prank(alice);
        vm.expectEmit(true, false, false, true);
        emit Signed(alice, block.timestamp, 317500000000, 1);
        signers.sign();
    }

    function testPriceRecorded() public {
        priceFeed.setPrice(350000000000); // $3500

        vm.prank(alice);
        signers.sign();

        (address signer, , uint256 price) = signers.getSignature(0);
        assertEq(signer, alice);
        assertEq(price, 350000000000);
    }

    function testGetSignatureOutOfBounds() public {
        vm.expectRevert("Index out of bounds");
        signers.getSignature(0);
    }

    function testGetSignaturesOutOfBounds() public {
        vm.expectRevert("Start index out of bounds");
        signers.getSignatures(0, 10);
    }

    function testGetSignaturesPartialBatch() public {
        vm.prank(alice);
        signers.sign();

        // Request more than available
        (address[] memory addrs, , ) = signers.getSignatures(0, 10);

        // Should only return 1
        assertEq(addrs.length, 1);
    }

    function testGetSignaturesPagination() public {
        // Create 5 signers
        for (uint256 i = 1; i <= 5; i++) {
            vm.prank(address(uint160(i)));
            signers.sign();
        }

        // Get first 2
        (address[] memory first, , ) = signers.getSignatures(0, 2);
        assertEq(first.length, 2);
        assertEq(first[0], address(1));
        assertEq(first[1], address(2));

        // Get next 2
        (address[] memory second, , ) = signers.getSignatures(2, 2);
        assertEq(second.length, 2);
        assertEq(second[0], address(3));
        assertEq(second[1], address(4));

        // Get last 1
        (address[] memory third, , ) = signers.getSignatures(4, 2);
        assertEq(third.length, 1);
        assertEq(third[0], address(5));
    }
}
