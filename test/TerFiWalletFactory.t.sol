// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {TerFiCore} from "../src/TerFiCore.sol";
import {TerFiWalletFactory} from "../src/TerFiWalletFactory.sol";
import {TerFiWallet} from "../src/TerFiWallet.sol";

contract TerFiWalletFactoryTest is Test {
    TerFiCore public terFiCore;
    TerFiWalletFactory public walletFactory;

    address public owner;
    address public user1;
    address public user2;
    address public user3;

    // Test phone numbers
    string constant VALID_PHONE_1 = "+2348123456789";
    string constant VALID_PHONE_2 = "+2347087654321";
    string constant VALID_PHONE_3 = "+2349012345678";

    // Invalid phone numbers for testing
    string constant INVALID_PHONE_SHORT = "+234812345678"; // Too short
    string constant INVALID_PHONE_WRONG_PREFIX = "+2358123456789"; // Wrong country code

    function setUp() public {
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        user3 = makeAddr("user3");

        // Deploy TerFiCore first
        terFiCore = new TerFiCore();

        // Deploy TerFiWalletFactory
        walletFactory = new TerFiWalletFactory(address(terFiCore));
    }

    // ============ Deployment Tests ============

    function test_FactoryDeployment() public view {
        // Check factory is properly deployed
        assertEq(address(walletFactory.terFiCore()), address(terFiCore));
        assertTrue(walletFactory.getWalletImplementation() != address(0));
        assertEq(walletFactory.totalWalletsCreated(), 0);
        assertEq(walletFactory.owner(), owner);
    }

    function test_WalletImplementationDeployed() public view {
        address implementation = walletFactory.getWalletImplementation();
        assertTrue(implementation != address(0));

        // Check implementation is a TerFiWallet
        TerFiWallet wallet = TerFiWallet(payable(implementation));
        assertFalse(wallet.initialized()); // Implementation should not be initialized
    }

    // ============ Wallet Creation Tests ============

    function test_CreateWalletForPhone_Success() public {
        // Create wallet for phone number
        address walletAddress = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );

        // Verify wallet was created
        assertTrue(walletAddress != address(0));
        assertTrue(walletFactory.isWalletCreatedByFactory(walletAddress));
        assertEq(walletFactory.getWalletForPhone(VALID_PHONE_1), walletAddress);
        assertTrue(walletFactory.hasWalletForPhone(VALID_PHONE_1));
        assertEq(walletFactory.totalWalletsCreated(), 1);

        // Verify wallet is initialized
        TerFiWallet wallet = TerFiWallet(payable(walletAddress));
        assertTrue(wallet.initialized());
        assertEq(wallet.owner(), address(this));
        assertEq(wallet.phoneNumber(), VALID_PHONE_1);

        // Verify mapping in TerFiCore
        assertEq(terFiCore.getWalletForPhone(VALID_PHONE_1), walletAddress);
        assertEq(terFiCore.getPhoneForWallet(walletAddress), VALID_PHONE_1);
        assertTrue(terFiCore.isPhoneNumberRegistered(VALID_PHONE_1));
        assertTrue(terFiCore.isWalletAddressRegistered(walletAddress));
    }

    function test_CreateWalletForPhoneWithOwner_Success() public {
        // Create wallet with specific owner
        address walletAddress = walletFactory.createWalletForPhoneWithOwner(
            VALID_PHONE_1,
            user1
        );

        // Verify wallet ownership
        TerFiWallet wallet = TerFiWallet(payable(walletAddress));
        assertEq(wallet.owner(), user1);
        assertEq(wallet.phoneNumber(), VALID_PHONE_1);

        // Verify factory tracking
        assertTrue(walletFactory.isWalletCreatedByFactory(walletAddress));
        assertEq(walletFactory.totalWalletsCreated(), 1);
    }

    function test_CreateWalletForPhone_InvalidPhoneNumber() public {
        // Test with invalid phone number
        vm.expectRevert(TerFiWalletFactory.InvalidPhoneNumber.selector);
        walletFactory.createWalletForPhone(INVALID_PHONE_SHORT);
    }

    function test_CreateWalletForPhone_PhoneAlreadyRegistered() public {
        // First wallet creation
        walletFactory.createWalletForPhone(VALID_PHONE_1);

        // Try to create another wallet for same phone
        vm.expectRevert(TerFiWalletFactory.WalletAlreadyExists.selector);
        walletFactory.createWalletForPhone(VALID_PHONE_1);
    }

    function test_CreateWalletForPhone_PhoneRegisteredInCore() public {
        // Register phone directly in core
        terFiCore.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Try to create wallet for already registered phone
        vm.expectRevert(TerFiWalletFactory.PhoneAlreadyRegistered.selector);
        walletFactory.createWalletForPhone(VALID_PHONE_1);
    }

    function test_CreateWalletWithOwner_ZeroAddress() public {
        vm.expectRevert(TerFiWalletFactory.InvalidOwnerAddress.selector);
        walletFactory.createWalletForPhoneWithOwner(VALID_PHONE_1, address(0));
    }

    // ============ Batch Creation Tests ============

    function test_BatchCreateWallets_Success() public {
        string[] memory phoneNumbers = new string[](3);
        phoneNumbers[0] = VALID_PHONE_1;
        phoneNumbers[1] = VALID_PHONE_2;
        phoneNumbers[2] = VALID_PHONE_3;

        // Create batch wallets
        address[] memory walletAddresses = walletFactory.batchCreateWallets(
            phoneNumbers
        );

        // Verify all wallets were created
        assertEq(walletAddresses.length, 3);
        assertEq(walletFactory.totalWalletsCreated(), 3);

        for (uint256 i = 0; i < phoneNumbers.length; i++) {
            assertTrue(walletAddresses[i] != address(0));
            assertTrue(
                walletFactory.isWalletCreatedByFactory(walletAddresses[i])
            );
            assertEq(
                walletFactory.getWalletForPhone(phoneNumbers[i]),
                walletAddresses[i]
            );

            // Verify wallet initialization
            TerFiWallet wallet = TerFiWallet(payable(walletAddresses[i]));
            assertTrue(wallet.initialized());
            assertEq(wallet.owner(), address(this));
            assertEq(wallet.phoneNumber(), phoneNumbers[i]);
        }
    }

    function test_BatchCreateWalletsWithOwner_Success() public {
        string[] memory phoneNumbers = new string[](2);
        phoneNumbers[0] = VALID_PHONE_1;
        phoneNumbers[1] = VALID_PHONE_2;

        // Create batch wallets with specific owner
        address[] memory walletAddresses = walletFactory
            .batchCreateWalletsWithOwner(phoneNumbers, user1);

        // Verify all wallets have correct owner
        for (uint256 i = 0; i < phoneNumbers.length; i++) {
            TerFiWallet wallet = TerFiWallet(payable(walletAddresses[i]));
            assertEq(wallet.owner(), user1);
        }
    }

    function test_BatchCreateWallets_InvalidBatchSize() public {
        // Empty array
        string[] memory emptyArray = new string[](0);
        vm.expectRevert(TerFiWalletFactory.InvalidBatchSize.selector);
        walletFactory.batchCreateWallets(emptyArray);

        // Too large array
        string[] memory largeArray = new string[](11);
        for (uint256 i = 0; i < 11; i++) {
            largeArray[i] = string(
                abi.encodePacked("+234812345678", vm.toString(i))
            );
        }
        vm.expectRevert(TerFiWalletFactory.InvalidBatchSize.selector);
        walletFactory.batchCreateWallets(largeArray);
    }

    function test_BatchCreateWalletsWithOwner_ZeroAddress() public {
        string[] memory phoneNumbers = new string[](1);
        phoneNumbers[0] = VALID_PHONE_1;

        vm.expectRevert(TerFiWalletFactory.InvalidOwnerAddress.selector);
        walletFactory.batchCreateWalletsWithOwner(phoneNumbers, address(0));
    }

    // ============ Deterministic Address Tests ============

    function test_PredictWalletAddress() public view {
        // Predict address before creation
        address predictedAddress = walletFactory.predictWalletAddress(
            VALID_PHONE_1
        );
        assertTrue(predictedAddress != address(0));
    }

    function test_WalletAddressDeterministic() public {
        // Predict address
        address predictedAddress = walletFactory.predictWalletAddress(
            VALID_PHONE_1
        );

        // Create wallet
        address actualAddress = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );

        // Addresses should match
        assertEq(predictedAddress, actualAddress);
    }

    function test_WalletAddressDeterministicAcrossChains() public {
        // Same phone number should generate different addresses on different chains
        // due to chainid being part of salt
        address predictedAddress = walletFactory.predictWalletAddress(
            VALID_PHONE_1
        );

        // Change chain ID
        vm.chainId(999);
        address predictedAddressDifferentChain = walletFactory
            .predictWalletAddress(VALID_PHONE_1);

        // Addresses should be different
        assertTrue(predictedAddress != predictedAddressDifferentChain);
    }

    // ============ View Functions Tests ============

    function test_ViewFunctions_NoWallets() public view {
        // Test view functions with no wallets created
        assertFalse(walletFactory.hasWalletForPhone(VALID_PHONE_1));
        assertEq(walletFactory.getWalletForPhone(VALID_PHONE_1), address(0));
        assertFalse(walletFactory.isWalletCreatedByFactory(user1));
        assertEq(walletFactory.totalWalletsCreated(), 0);
    }

    function test_ViewFunctions_WithWallets() public {
        // Create wallet
        address walletAddress = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );

        // Test view functions
        assertTrue(walletFactory.hasWalletForPhone(VALID_PHONE_1));
        assertEq(walletFactory.getWalletForPhone(VALID_PHONE_1), walletAddress);
        assertTrue(walletFactory.isWalletCreatedByFactory(walletAddress));
        assertEq(walletFactory.totalWalletsCreated(), 1);

        // Test with non-existent phone
        assertFalse(walletFactory.hasWalletForPhone(VALID_PHONE_2));
        assertEq(walletFactory.getWalletForPhone(VALID_PHONE_2), address(0));
    }

    // ============ Admin Functions Tests ============

    function test_AdminCreateWallet_Success() public {
        // Admin creates wallet
        address walletAddress = walletFactory.adminCreateWallet(
            VALID_PHONE_1,
            user1
        );

        // Verify wallet creation
        assertTrue(walletAddress != address(0));
        assertTrue(walletFactory.isWalletCreatedByFactory(walletAddress));
        assertEq(walletFactory.totalWalletsCreated(), 1);

        // Verify wallet initialization
        TerFiWallet wallet = TerFiWallet(payable(walletAddress));
        assertEq(wallet.owner(), user1);
        assertEq(wallet.phoneNumber(), VALID_PHONE_1);
    }

    function test_AdminCreateWallet_OnlyOwner() public {
        // Try admin create from non-owner
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        walletFactory.adminCreateWallet(VALID_PHONE_1, user2);
    }

    function test_AdminCreateWallet_InvalidOwner() public {
        vm.expectRevert(TerFiWalletFactory.InvalidOwnerAddress.selector);
        walletFactory.adminCreateWallet(VALID_PHONE_1, address(0));
    }

    function test_Pause_Unpause() public {
        // Pause factory
        walletFactory.pause();

        // Try to create wallet while paused
        vm.expectRevert(); // Pausable: paused
        walletFactory.createWalletForPhone(VALID_PHONE_1);

        // Unpause factory
        walletFactory.unpause();

        // Should work after unpause
        address walletAddress = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );
        assertTrue(walletAddress != address(0));
    }

    function test_OnlyOwnerCanPause() public {
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        walletFactory.pause();
    }

    // ============ Event Tests ============

    function test_WalletCreatedEvent() public {
        // Predict the wallet address
        address predictedWallet = walletFactory.predictWalletAddress(
            VALID_PHONE_1
        );

        vm.expectEmit(true, true, true, true);
        emit TerFiWalletFactory.WalletCreated(
            VALID_PHONE_1,
            predictedWallet,
            address(this),
            block.timestamp
        );

        address actualWallet = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );
        assertEq(actualWallet, predictedWallet);
    }

    function test_BatchWalletsCreatedEvent() public {
        string[] memory phoneNumbers = new string[](2);
        phoneNumbers[0] = VALID_PHONE_1;
        phoneNumbers[1] = VALID_PHONE_2;

        // Predict wallet addresses
        address[] memory predictedWallets = new address[](2);
        predictedWallets[0] = walletFactory.predictWalletAddress(VALID_PHONE_1);
        predictedWallets[1] = walletFactory.predictWalletAddress(VALID_PHONE_2);

        vm.expectEmit(false, false, true, true);
        emit TerFiWalletFactory.BatchWalletsCreated(
            phoneNumbers,
            predictedWallets,
            address(this),
            block.timestamp
        );

        address[] memory actualWallets = walletFactory.batchCreateWallets(
            phoneNumbers
        );
        assertEq(actualWallets[0], predictedWallets[0]);
        assertEq(actualWallets[1], predictedWallets[1]);
    }

    // ============ Integration Tests ============

    function test_WalletFunctionality_AfterCreation() public {
        // Create wallet
        address walletAddress = walletFactory.createWalletForPhone(
            VALID_PHONE_1
        );
        TerFiWallet wallet = TerFiWallet(payable(walletAddress));

        // Test wallet can receive ETH
        vm.deal(address(this), 1 ether);
        (bool success, ) = walletAddress.call{value: 1 ether}("");
        assertTrue(success);
        assertEq(wallet.getEthBalance(), 1 ether);

        // Test wallet owner can set limits
        wallet.setLimits(2 ether, 1 ether);

        // Test wallet can send ETH
        wallet.sendEther(payable(user1), 0.5 ether);
        assertEq(user1.balance, 0.5 ether);
        assertEq(wallet.getEthBalance(), 0.5 ether);
    }

    // ============ Fuzz Testing ============

    function testFuzz_CreateWalletForValidPhone(uint256 seed) public {
        // Generate a valid Nigerian phone number
        uint256 phoneNumber = 8000000000 + (seed % 2000000000); // 8xxxxxxxxx to 9xxxxxxxxx
        string memory validPhone = string(
            abi.encodePacked("+234", vm.toString(phoneNumber))
        );

        // Should be able to create wallet if phone is valid
        if (bytes(validPhone).length == 14) {
            address walletAddress = walletFactory.createWalletForPhone(
                validPhone
            );
            assertTrue(walletAddress != address(0));
            assertTrue(walletFactory.isWalletCreatedByFactory(walletAddress));
        }
    }

    function testFuzz_PredictedAddressMatchesActual(uint256 seed) public {
        // Generate a valid Nigerian phone number
        uint256 phoneNumber = 8000000000 + (seed % 2000000000);
        string memory validPhone = string(
            abi.encodePacked("+234", vm.toString(phoneNumber))
        );

        if (
            bytes(validPhone).length == 14 &&
            terFiCore.isValidNigerianPhoneNumber(validPhone)
        ) {
            // Predict address
            address predictedAddress = walletFactory.predictWalletAddress(
                validPhone
            );

            // Create wallet
            address actualAddress = walletFactory.createWalletForPhone(
                validPhone
            );

            // Should match
            assertEq(predictedAddress, actualAddress);
        }
    }
}
