
// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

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

    function getSignature(
        uint256 amount,
        uint256 nonce,
        uint256 deadline
    ) internal view returns (bytes memory) {
        bytes32 structHash = keccak256(
            abi.encode(
                keccak256(
                    "Withdraw(address user,uint256 amount,uint256 nonce,uint256 deadline)"
                ),
                user,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                target.domainSeparator(),
                structHash
            )
        );

        (uint8 v, bytes32 r, bytes32 s) =
            vm.sign(signerPrivateKey, digest);

        return abi.encodePacked(r, s, v);
    }

    function testSignatureReplayBlocked() public {
        uint256 amount = 1 ether;
        uint256 nonce = 0;
        uint256 deadline = block.timestamp + 1 hours;

        bytes memory signature = getSignature(amount, nonce, deadline);

        vm.prank(user);
        target.withdrawWithSignature(amount, nonce, deadline, signature);

        assertEq(target.balances(user), 1 ether);
        assertEq(target.nonces(user), 1);

        vm.prank(user);
        vm.expectRevert("Nonce invalide");
        target.withdrawWithSignature(amount, nonce, deadline, signature);

        assertEq(target.balances(user), 1 ether);
    }

    function testExpiredSignatureRejected() public {
        uint256 amount = 1 ether;
        uint256 nonce = 0;
        uint256 deadline = block.timestamp + 1 hours;

        bytes memory signature = getSignature(amount, nonce, deadline);

        vm.warp(deadline + 1);

        vm.prank(user);
        vm.expectRevert("Signature expiree");
        target.withdrawWithSignature(amount, nonce, deadline, signature);

        assertEq(target.balances(user), 2 ether);
    }

    function testSignatureCannotBeReusedOnAnotherContract() public {
        SignatureReplaySecure other;

        vm.prank(signer);
        other = new SignatureReplaySecure();

        vm.deal(user, 2 ether);
        vm.prank(user);
        other.deposit{value: 2 ether}();

        uint256 amount = 1 ether;
        uint256 nonce = 0;
        uint256 deadline = block.timestamp + 1 hours;

        bytes memory signature = getSignature(amount, nonce, deadline);

        vm.prank(user);
        vm.expectRevert("Signature invalide");
        other.withdrawWithSignature(amount, nonce, deadline, signature);

        assertEq(other.balances(user), 2 ether);
    }

    function testInvalidSignatureLengthRejected() public {
        bytes memory signature = hex"1234";

        vm.prank(user);
        vm.expectRevert("Signature invalide");
        target.withdrawWithSignature(
            1 ether,
            0,
            block.timestamp + 1 hours,
            signature
        );
    }

    function testInvalidVRejected() public {
        bytes memory signature = new bytes(65);

        vm.prank(user);
        vm.expectRevert("Parametre v invalide");
        target.withdrawWithSignature(
            1 ether,
            0,
            block.timestamp + 1 hours,
            signature
        );
    }
    function testMalleableSignatureRejected() public {
    uint256 amount = 1 ether;
    uint256 nonce = 0;
    uint256 deadline = block.timestamp + 1 hours;

    bytes memory signature = getSignature(amount, nonce, deadline);

    bytes32 r;
    bytes32 s;
    uint8 v;

    assembly {
        r := mload(add(signature, 32))
        s := mload(add(signature, 64))
        v := byte(0, mload(add(signature, 96)))
    }

    // Création de la variante malléable de la signature
    uint256 curveOrder =
        0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141;

    bytes32 highS = bytes32(curveOrder - uint256(s));
    uint8 newV = v == 27 ? 28 : 27;

    bytes memory malleableSignature =
        abi.encodePacked(r, highS, newV);

    vm.prank(user);
    vm.expectRevert("Signature malleable");

    target.withdrawWithSignature(
        amount,
        nonce,
        deadline,
        malleableSignature
    );
    
   }    

}

