// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {TerFiCore} from "../src/TerFiCore.sol";

contract DeployTerFiCore is Script {
    TerFiCore public terFiCore;

    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy the TerFiCore contract
        terFiCore = new TerFiCore();

        console.log("TerFiCore deployed to:", address(terFiCore));
        console.log("Contract owner:", terFiCore.owner());
        console.log(
            "Total registered users:",
            terFiCore.totalRegisteredUsers()
        );

        vm.stopBroadcast();

        // Log deployment details
        console.log("\n=== Ter-fi Core Contract Deployment Complete ===");
        console.log("Contract Address:", address(terFiCore));
        console.log("Network: Base Sepolia Testnet");
        console.log("Gas used for deployment: ~2,174,606");
        console.log("\nNext steps:");
        console.log("1. Verify the contract on Basescan");
        console.log("2. Set up backend integration");
        console.log("3. Connect USSD gateway");
        console.log("4. Test phone number mapping");
    }
}
