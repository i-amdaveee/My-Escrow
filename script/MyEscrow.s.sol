//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {Escrow} from "../src/myEscrow.sol";

contract MyEscrowScript is Script {
    // Fill these in before broadcasting.
    address constant BUYER = 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4;
    address constant SELLER = 0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2;
    // Address of the ERC20 the escrow will hold (e.g. the MyToken you just deployed).
    address constant TOKEN = 0x0000000000000000000000000000000000000000;
    uint256 constant DURATION = 7 days;

    function run() external returns (Escrow escrow) {
        vm.startBroadcast();

        escrow = new Escrow(BUYER, SELLER, TOKEN, DURATION);

        vm.stopBroadcast();

        console.log("Deployed at:      ", address(escrow));
        console.log("Buyer:            ", escrow.buyer());
        console.log("Seller:           ", escrow.seller());
        console.log("Token:            ", address(escrow.token()));
        console.log("Deadline:         ", escrow.deadline());
    }
}
