// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/TxOriginSecure.sol";

contract TxOriginSecureAttacker {

    TxOriginSecure public target;

    constructor(address _target) {
        target = TxOriginSecure(_target);
    }

    function attack() external {
        target.withdrawAll();
    }
}

contract TxOriginSecureTest is Test {

    TxOriginSecure public target;
    TxOriginSecureAttacker public attacker;

    address public owner = address(0x1111);

    function setUp() public {
        vm.deal(owner, 10 ether);

        vm.prank(owner);
        target = new TxOriginSecure();

        attacker = new TxOriginSecureAttacker(address(target));

        vm.prank(owner);
        target.deposit{value: 5 ether}();
    }

    function testAttackBlocked() public {

        // Vérifier que le coffre contient 5 ETH
        assertEq(address(target).balance, 5 ether);

        // Le propriétaire appelle le contrat intermédiaire
        vm.prank(owner, owner);

        // L'appel doit échouer
        vm.expectRevert("Acces refuse");
        attacker.attack();

        // Les fonds doivent rester dans le coffre
        assertEq(address(target).balance, 5 ether);
    }
}
