// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract SignatureReplaySecure {
    address public immutable signer;

    mapping(address => uint256) public balances;
    mapping(address => uint256) public nonces;

    constructor() {
        signer = msg.sender;
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdrawWithSignature(
        uint256 amount,
        uint256 nonce,
        bytes memory signature
    ) external {
        require(nonce == nonces[msg.sender], "Nonce invalide");

        bytes32 messageHash = keccak256(
            abi.encodePacked(msg.sender, amount, nonce)
        );

        bytes32 ethSignedMessageHash = keccak256(
            abi.encodePacked(
                "\x19Ethereum Signed Message:\n32",
                messageHash
            )
        );

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }

        address recovered = ecrecover(
            ethSignedMessageHash,
            v,
            r,
            s
        );

        require(recovered == signer, "Signature invalide");
        require(balances[msg.sender] >= amount, "Solde insuffisant");

        // Incrementation du nonce pour empecher le rejeu
        nonces[msg.sender]++;

        // Mise a jour du solde avant le transfert
        balances[msg.sender] -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Echec du transfert");
    }
}
