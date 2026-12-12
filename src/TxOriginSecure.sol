// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract TxOriginSecure {

    address public immutable owner;

    uint256 public balance;

    constructor() {
        owner = msg.sender;
    }

    function deposit() external payable {
        balance += msg.value;
    }

    function withdrawAll() external {
        require(msg.sender == owner, "Acces refuse");

        uint256 amount = address(this).balance;

        (bool success, ) = payable(owner).call{value: amount}("");

        require(success, "Transfert echoue");
    }
}
