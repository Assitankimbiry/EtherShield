// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AccessControlSecure.sol";

contract AccessControlSecureTest is Test {

    AccessControlSecure public target;

    address public attacker = address(0x1234);

    function setUp() public {
        target = new AccessControlSecure();
    }

    // Le propriétaire peut modifier les frais
    function testOwnerCanChangeFee() public {
        target.setFee(20);

        assertEq(target.fee(), 20);
    }

    // Un utilisateur non autorisé ne peut pas modifier les frais
    function testUnauthorizedUserCannotChangeFee() public {
        vm.prank(attacker);

        vm.expectRevert("Acces refuse");

        target.setFee(100);

        assertEq(target.fee(), 5);
    }
}
