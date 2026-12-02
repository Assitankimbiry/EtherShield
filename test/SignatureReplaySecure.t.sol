// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SignatureReplaySecure.sol";

contract SignatureReplaySecureTest is Test {
    SignatureReplaySecure public target;

    uint256 signerPrivateKey = 0xA11CE;
    address signer;
    address public user = address(0xBEEF);

    function setUp() public {
        signer = vm.addr(signerPrivateKey);

        vm.prank(signer);
        target = new SignatureReplaySecure();

        vm.deal(user, 2 ether);

        vm.prank(user);
        target.deposit{value: 2 ether}();
    }

    function testSignatureReplayBlocked() public {
        uint256 amount = 1 ether;
        uint256 nonce = 0;

        bytes32 messageHash = keccak256(
            abi.encodePacked(user, amount, nonce)
        );

        bytes32 ethSignedMessageHash = keccak256(
            abi.encodePacked(
                "\x19Ethereum Signed Message:\n32",
                messageHash
            )
        );

        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(signerPrivateKey, ethSignedMessageHash);

        bytes memory signature = abi.encodePacked(r, s, v);

        // Premier retrait : doit reussir
        vm.prank(user);
        target.withdrawWithSignature(amount, nonce, signature);

        assertEq(target.balances(user), 1 ether);
        assertEq(target.nonces(user), 1);

        // Deuxieme retrait avec la meme signature : doit echouer
        vm.prank(user);
        vm.expectRevert("Nonce invalide");
        target.withdrawWithSignature(amount, nonce, signature);

        // Verification : le solde reste a 1 ETH
        assertEq(target.balances(user), 1 ether);
        assertEq(address(target).balance, 1 ether);
    }
}
