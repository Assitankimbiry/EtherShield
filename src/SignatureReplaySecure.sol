// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

contract SignatureReplaySecure {
    address public immutable signer;

    mapping(address => uint256) public balances;
    mapping(address => uint256) public nonces;

    bytes32 private constant DOMAIN_TYPEHASH =
        keccak256(
            "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
        );

    bytes32 private constant WITHDRAW_TYPEHASH =
        keccak256(
            "Withdraw(address user,uint256 amount,uint256 nonce,uint256 deadline)"
        );

    bytes32 private constant NAME_HASH = keccak256("EtherShield");
    bytes32 private constant VERSION_HASH = keccak256("1");

    constructor() {
        signer = msg.sender;
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                NAME_HASH,
                VERSION_HASH,
                block.chainid,
                address(this)
            )
        );
    }

    function withdrawWithSignature(
        uint256 amount,
        uint256 nonce,
        uint256 deadline,
        bytes memory signature
    ) external {
        require(block.timestamp <= deadline, "Signature expiree");
        require(nonce == nonces[msg.sender], "Nonce invalide");

        bytes32 structHash = keccak256(
            abi.encode(
                WITHDRAW_TYPEHASH,
                msg.sender,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                domainSeparator(),
                structHash
            )
        );

        require(signature.length == 65, "Signature invalide");

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
           r := mload(add(signature, 32))
           s := mload(add(signature, 64))
           v := byte(0, mload(add(signature, 96)))
        }

        // Vérification de v 
        require(v == 27 || v == 28, "Parametre v invalide");

       // Protection contre la malléabilité de la signature
       require(
         uint256(s) <=
            0x7fffffffffffffffffffffffffffffff5d576e7357a4501ddfe92f46681b20a0,
         "Signature malleable"
       );

       address recovered = ecrecover(digest, v, r, s);

       require(
          recovered != address(0) && recovered == signer,
          "Signature invalide"
       );
        require(balances[msg.sender] >= amount, "Solde insuffisant");

        nonces[msg.sender]++;
        balances[msg.sender] -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Echec du transfert");
    }
}
