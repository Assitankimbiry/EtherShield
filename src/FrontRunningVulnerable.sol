// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract FrontRunningVulnerable {
    address public winner;
    uint256 public constant PRICE = 1 ether;

    function buy() external payable {
        require(msg.value == PRICE, "Prix incorrect");
        require(winner == address(0), "Article deja vendu");

        winner = msg.sender;
    }
}
