// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DoSSecure.sol";

contract DoSSecureTest is Test {
    DoSSecure public distributor;

    address public alice = address(0x1111);
    MaliciousReceiver public attacker;

    function setUp() public {
        distributor = new DoSSecure();
        attacker = new MaliciousReceiver();

        vm.deal(alice, 2 ether);
    }

    function testAliceCanWithdrawDespiteMaliciousUser() public {
        // Alice et le contrat malveillant ont chacun un paiement.
        distributor.addPayment{value: 1 ether}(alice);
        distributor.addPayment{value: 1 ether}(address(attacker));

        uint256 balanceBefore = alice.balance;

        // Alice récupère son paiement indépendamment.
        vm.prank(alice);
        distributor.withdraw();

        assertEq(alice.balance, balanceBefore + 1 ether);
        assertEq(distributor.payments(alice), 0);

        // Le paiement du contrat malveillant reste indépendant.
        assertEq(distributor.payments(address(attacker)), 1 ether);
    }

    function testMaliciousUserCannotBlockAlice() public {
        distributor.addPayment{value: 1 ether}(alice);
        distributor.addPayment{value: 1 ether}(address(attacker));

        // Le retrait du contrat malveillant échoue.
        vm.expectRevert("Transfert echoue");
        vm.prank(address(attacker));
        distributor.withdraw();

        // Alice peut toujours récupérer son paiement.
        vm.prank(alice);
        distributor.withdraw();

        assertEq(distributor.payments(alice), 0);
    }
}

contract MaliciousReceiver {
    receive() external payable {
        revert("Je refuse ETH");
    }
}
