
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VaultVulnerable {

    mapping(address => uint256) public balances;

    function deposit() external payable {
        require(msg.value > 0, "Montant invalide");

        balances[msg.sender] += msg.value;
    }

    // Version volontairement vulnerable
    function withdraw() external {
        uint256 amount = balances[msg.sender];

        require(amount > 0, "Solde insuffisant");

        // Transfert avant la mise a jour du solde
        (bool success, ) = msg.sender.call{value: amount}("");

        require(success, "Echec du transfert");

        // Le solde est mis a jour trop tard
        balances[msg.sender] = 0;
    }
}
