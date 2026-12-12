// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract FrontRunningSecure {
    address public immutable seller;
    address public winner;

    uint256 public constant PRICE = 1 ether;
    bool public paymentWithdrawn;

    mapping(address => bytes32) public commitments;
    mapping(address => bool) public revealed;

    event Committed(address indexed buyer, bytes32 commitment);
    event WinnerSelected(address indexed winner);
    event PaymentWithdrawn(address indexed seller, uint256 amount);

    constructor() {
        seller = msg.sender;
    }

    function commit(bytes32 commitment) external {
        require(commitment != bytes32(0), "Engagement invalide");
        require(commitments[msg.sender] == bytes32(0), "Deja engage");
        require(winner == address(0), "Article deja vendu");

        commitments[msg.sender] = commitment;

        emit Committed(msg.sender, commitment);
    }

    function reveal(bytes32 secret) external payable {
        require(commitments[msg.sender] != bytes32(0), "Aucun engagement");
        require(!revealed[msg.sender], "Deja revele");
        require(msg.value == PRICE, "Prix incorrect");
        require(winner == address(0), "Article deja vendu");

        bytes32 expected = keccak256(
            abi.encodePacked(msg.sender, secret)
        );

        require(expected == commitments[msg.sender], "Engagement invalide");

        revealed[msg.sender] = true;
        winner = msg.sender;
        delete commitments[msg.sender];

        emit WinnerSelected(msg.sender);
    }

    function withdrawPayment() external {
        require(msg.sender == seller, "Acces refuse");
        require(winner != address(0), "Aucun gagnant");
        require(!paymentWithdrawn, "Paiement deja retire");

        paymentWithdrawn = true;

        emit PaymentWithdrawn(seller, PRICE);

        (bool success, ) = payable(seller).call{value: PRICE}("");
        require(success, "Transfert echoue");
        }
}
