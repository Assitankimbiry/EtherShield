// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AccessControlSecure {

    address public owner;

    uint256 public fee = 5;

    constructor() {
        owner = msg.sender;
    }

    // Seul le propriétaire peut modifier les frais
    modifier onlyOwner() {
        require(msg.sender == owner, "Acces refuse");
        _;
    }

    function setFee(uint256 newFee) external onlyOwner {
        require(newFee <= 100, "Frais invalides");

        fee = newFee;
    }
}
