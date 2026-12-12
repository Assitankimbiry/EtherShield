// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract DoSVulnerable {
    address[] public users;
    mapping(address => uint256) public payments;

    function addUser(address user) external payable {
        require(msg.value > 0, "Paiement invalide");

        users.push(user);
        payments[user] += msg.value;
    }

    function distribute() external {
        for (uint256 i = 0; i < users.length; i++) {
            address payable user = payable(users[i]);
            uint256 amount = payments[user];

            if (amount > 0) {
                (bool success, ) = user.call{value: amount}("");
                require(success, "Transfert echoue");

                payments[user] = 0;
            }
        }
    }
}
