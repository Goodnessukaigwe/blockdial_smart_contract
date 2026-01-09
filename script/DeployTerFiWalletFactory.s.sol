// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {TerFiCore} from "../src/TerFiCore.sol";
import {TerFiWalletFactory} from "../src/TerFiWalletFactory.sol";
import {TerFiWallet} from "../src/TerFiWallet.sol";

contract DeployTerFiWalletFactory is Script {
    TerFiCore public terFiCore;
    TerFiWalletFactory public walletFactory;

    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // First, check if TerFiCore is already deployed
        // You can set TERFI_CORE_ADDRESS in your .env file if it's already deployed
        address existingCoreAddress = vm.envOr(
            "TERFI_CORE_ADDRESS",
            address(0)
        );

        if (existingCoreAddress != address(0)) {
            console.log("Using existing TerFiCore at:", existingCoreAddress);
            terFiCore = TerFiCore(existingCoreAddress);
        } else {
            console.log("Deploying new TerFiCore...");
            terFiCore = new TerFiCore();
            console.log("TerFiCore deployed to:", address(terFiCore));
        }

        // Deploy the TerFiWalletFactory contract
        console.log("Deploying TerFiWalletFactory...");
        walletFactory = new TerFiWalletFactory(address(terFiCore));

        console.log("TerFiWalletFactory deployed to:", address(walletFactory));
        console.log(
            "Wallet implementation deployed to:",
            walletFactory.getWalletImplementation()
        );
        console.log("Factory owner:", walletFactory.owner());
        console.log(
            "Total wallets created:",
            walletFactory.totalWalletsCreated()
        );

        vm.stopBroadcast();

        // Log deployment details
        console.log("\n=== Ter-fi Wallet Factory Deployment Complete ===");
        console.log("TerFiCore Address:", address(terFiCore));
        console.log("TerFiWalletFactory Address:", address(walletFactory));
        console.log(
            "TerFiWallet Implementation:",
            walletFactory.getWalletImplementation()
        );
        console.log("Network: Base Sepolia Testnet");
        console.log("\nNext steps:");
        console.log("1. Verify contracts on Basescan");
        console.log("2. Test wallet creation via factory");
        console.log("3. Set up backend integration");
        console.log("4. Connect to USSD gateway");

        // Example usage commands
        console.log("\n=== Example Usage ===");
        console.log("Create wallet for phone +2348123456789:");
        console.log('walletFactory.createWalletForPhone("+2348123456789")');
        console.log("\nPredict wallet address:");
        console.log('walletFactory.predictWalletAddress("+2348123456789")');
        console.log("\nBatch create wallets:");
        console.log(
            "walletFactory.batchCreateWallets([phone1, phone2, phone3])"
        );
    }

    /**
     * @dev Helper function to create a demo wallet (for testing)
     */
    function createDemoWallet() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Get factory address from environment or use deployed one
        address factoryAddress = vm.envOr(
            "WALLET_FACTORY_ADDRESS",
            address(walletFactory)
        );
        TerFiWalletFactory factory = TerFiWalletFactory(factoryAddress);

        // Create a demo wallet
        string memory demoPhone = "+2348123456789";
        console.log("Creating demo wallet for phone:", demoPhone);

        address walletAddress = factory.createWalletForPhone(demoPhone);

        console.log("Demo wallet created at:", walletAddress);
        console.log(
            "Wallet owner:",
            TerFiWallet(payable(walletAddress)).owner()
        );
        console.log(
            "Wallet phone number:",
            TerFiWallet(payable(walletAddress)).phoneNumber()
        );

        vm.stopBroadcast();
    }

    /**
     * @dev Helper function to demonstrate batch wallet creation
     */
    function createBatchDemoWallets() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        address factoryAddress = vm.envOr(
            "WALLET_FACTORY_ADDRESS",
            address(walletFactory)
        );
        TerFiWalletFactory factory = TerFiWalletFactory(factoryAddress);

        // Create batch demo wallets
        string[] memory demoPhones = new string[](3);
        demoPhones[0] = "+2348111111111";
        demoPhones[1] = "+2347222222222";
        demoPhones[2] = "+2349333333333";

        console.log("Creating batch demo wallets...");
        address[] memory walletAddresses = factory.batchCreateWallets(
            demoPhones
        );

        console.log("Batch wallets created:");
        for (uint256 i = 0; i < walletAddresses.length; i++) {
            console.log(
                "Phone:",
                demoPhones[i],
                "-> Wallet:",
                walletAddresses[i]
            );
        }

        vm.stopBroadcast();
    }

    /**
     * @dev Helper function to test wallet functionality
     */
    function testWalletFunctionality() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Get a wallet address (you can set this in .env)
        address walletAddress = vm.envAddress("TEST_WALLET_ADDRESS");
        TerFiWallet wallet = TerFiWallet(payable(walletAddress));

        console.log("Testing wallet functionality for:", walletAddress);
        console.log("Current ETH balance:", wallet.getEthBalance());

        // Test setting limits
        wallet.setLimits(2 ether, 1 ether);
        console.log(
            "Updated limits - Daily:",
            wallet.dailyLimit(),
            "Single:",
            wallet.singleTransactionLimit()
        );

        // Test adding supported token (you can set token address in .env)
        address tokenAddress = vm.envOr("TEST_TOKEN_ADDRESS", address(0));
        if (tokenAddress != address(0)) {
            wallet.addSupportedToken(tokenAddress);
            console.log("Added supported token:", tokenAddress);
        }

        vm.stopBroadcast();
    }
}
