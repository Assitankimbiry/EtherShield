// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AccessControlVulnerable {

    // Frais de la plateforme : 5 %
    uint256 public fee = 5;

    // Tout utilisateur peut modifier les frais
    function setFee(uint256 newFee) external {
        require(newFee <= 100, "Frais invalides");

        fee = newFee;
    }
}
