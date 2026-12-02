// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SignatureReplayVulnerable {

    address public signer;

    mapping(address => uint256) public balances;

    constructor() {
        signer = msg.sender;
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdrawWithSignature(
        uint256 amount,
        bytes memory signature
    ) external {

        // Création du message signé
        bytes32 messageHash = keccak256(
            abi.encodePacked(msg.sender, amount)
        );

        // Conversion en Ethereum Signed Message
        bytes32 ethSignedMessageHash = keccak256(
            abi.encodePacked(
                "\x19Ethereum Signed Message:\n32",
                messageHash
            )
        );

        // Récupération de l'adresse du signataire
        bytes memory sig = signature;

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }

        address recovered = ecrecover(
            ethSignedMessageHash,
            v,
            r,
            s
        );

        require(recovered == signer, "Signature invalide");
        require(balances[msg.sender] >= amount, "Solde insuffisant");

        balances[msg.sender] -= amount;

        payable(msg.sender).transfer(amount);
    }
}
