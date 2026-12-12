// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/FrontRunningSecure.sol";

contract FrontRunningSecureTest is Test {
    FrontRunningSecure public market;

    address public alice = address(0x1111);
    address public eve = address(0x2222);

    bytes32 public aliceSecret = keccak256("alice-secret");
    bytes32 public eveSecret = keccak256("eve-secret");

    function setUp() public {
        market = new FrontRunningSecure();

        vm.deal(alice, 2 ether);
        vm.deal(eve, 2 ether);
    }

    function testFrontRunningBlocked() public {
        // Alice et Eve enregistrent leurs engagements.
        vm.prank(alice);
        market.commit(
            keccak256(abi.encodePacked(alice, aliceSecret))
        );

        vm.prank(eve);
        market.commit(
            keccak256(abi.encodePacked(eve, eveSecret))
        );

        // Eve essaie de révéler le secret d'Alice.
        vm.prank(eve);
        vm.expectRevert("Engagement invalide");
        market.reveal{value: 1 ether}(aliceSecret);

        // Alice révèle son propre secret.
        vm.prank(alice);
        market.reveal{value: 1 ether}(aliceSecret);

        // Vérification : Alice est la gagnante.
        assertEq(market.winner(), alice);
    }

    function testSellerCanWithdrawPayment() public {
        vm.prank(alice);
        market.commit(
            keccak256(abi.encodePacked(alice, aliceSecret))
        );

        vm.prank(alice);
        market.reveal{value: 1 ether}(aliceSecret);

        market.withdrawPayment();

        assertEq(address(market).balance, 0);
        assertTrue(market.paymentWithdrawn());
    }
    receive() external payable {}
}
