// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TxOriginVulnerable {

    address public owner;

    uint256 public balance;

    constructor() {
        owner = msg.sender;
    }

    function deposit() external payable {
        balance += msg.value;
    }

    function withdrawAll() external {
        // Mauvaise vérification d'identité
        require(tx.origin == owner, "Acces refuse");

        uint256 amount = address(this).balance;

        (bool success, ) = tx.origin.call{value: amount}("");

        require(success, "Transfert echoue");
    }
}
