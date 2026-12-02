
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Vault.sol";

// Contrat qui simule l'attaquant
contract Attacker {
    Vault public vault;

    constructor(address _vault) {
        vault = Vault(_vault);
    }

    // Recevoir les ETH envoyes par le Vault
    receive() external payable {
        if (address(vault).balance >= 1 ether) {
            vault.withdraw();
        }
    }

    // Demarrer l'attaque
    function attack() external payable {
        vault.deposit{value: 1 ether}();
        vault.withdraw();
    }
}

// Contrat de test
contract VaultTest is Test {
    Vault public vault;
    Attacker public attacker;

    function setUp() public {
        vault = new Vault();
        attacker = new Attacker(address(vault));

        // Financer le test
        vm.deal(address(this), 6 ether);
   

        // Alice depose 5 ETH
        vault.deposit{value: 5 ether}();
    }

    function testReentrancyAttackBlocked() public {
    // L'attaquant tente de voler les ETH
    (bool success, ) = address(attacker).call{value: 1 ether}(
        abi.encodeCall(Attacker.attack, ())
    );

    // L'attaque doit echouer
    assertFalse(success, "L'attaque aurait du echouer");

    // Les 5 ETH d'Alice doivent rester dans le Vault
    assertEq(address(vault).balance, 5 ether);

    // L'attaquant ne doit rien recevoir
    assertEq(address(attacker).balance, 0);

    // Son solde doit rester a zero
    assertEq(vault.balances(address(attacker)), 0);
    }

    function testDeposit() public {

      vm.deal(address(this), 7 ether);
      
      vault.deposit{value: 2 ether}();

      assertEq(vault.balances(address(this)), 7 ether);
      assertEq(address(vault).balance, 7 ether);
      }

    function testDepositZeroReverts() public {
      vm.expectRevert("Montant invalide");

      vault.deposit{value: 0}();
      }
    function testWithdraw() public {
      uint256 initialBalance = address(this).balance;

      vault.withdraw();

      assertEq(vault.balances(address(this)), 0);
      assertEq(address(vault).balance, 0);
      assertEq(address(this).balance, initialBalance + 5 ether);
      }
    receive() external payable {}

    function testWithdrawWithoutBalanceReverts() public {
      address user = address(0x1234);

      vm.prank(user);
      vm.expectRevert("Solde insuffisant");

      vault.withdraw();
      } 
}
