// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract DoSSecure {
    mapping(address => uint256) public payments;

    event PaymentAdded(address indexed user, uint256 amount);
    event PaymentWithdrawn(address indexed user, uint256 amount);

    function addPayment(address user) external payable {
        require(msg.value > 0, "Paiement invalide");

        payments[user] += msg.value;

        emit PaymentAdded(user, msg.value);
    }

    function withdraw() external {
        uint256 amount = payments[msg.sender];

        require(amount > 0, "Aucun paiement");

        // Mise à jour du solde avant le transfert.
        payments[msg.sender] = 0;

        emit PaymentWithdrawn(msg.sender, amount);

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfert echoue");
    }
}
