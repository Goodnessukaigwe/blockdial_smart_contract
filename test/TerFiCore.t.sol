// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {TerFiCore} from "../src/TerFiCore.sol";

contract TerFiCoreTest is Test {
    TerFiCore public terFi;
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
    string constant INVALID_PHONE_LONG = "+23481234567890"; // Too long
    string constant INVALID_PHONE_WRONG_PREFIX = "+2358123456789"; // Wrong country code
    string constant INVALID_PHONE_NO_PLUS = "2348123456789"; // Missing +
    string constant INVALID_PHONE_LETTERS = "+234812345678a"; // Contains letters

    function setUp() public {
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        user3 = makeAddr("user3");

        terFi = new TerFiCore();
    }

    // ============ Phone Number Validation Tests ============

    function test_ValidNigerianPhoneNumbers() public view {
        assertTrue(terFi.isValidNigerianPhoneNumber(VALID_PHONE_1));
        assertTrue(terFi.isValidNigerianPhoneNumber(VALID_PHONE_2));
        assertTrue(terFi.isValidNigerianPhoneNumber(VALID_PHONE_3));
    }

    function test_InvalidNigerianPhoneNumbers() public view {
        assertFalse(terFi.isValidNigerianPhoneNumber(INVALID_PHONE_SHORT));
        assertFalse(terFi.isValidNigerianPhoneNumber(INVALID_PHONE_LONG));
        assertFalse(
            terFi.isValidNigerianPhoneNumber(INVALID_PHONE_WRONG_PREFIX)
        );
        assertFalse(terFi.isValidNigerianPhoneNumber(INVALID_PHONE_NO_PLUS));
        assertFalse(terFi.isValidNigerianPhoneNumber(INVALID_PHONE_LETTERS));
    }

    // ============ Phone to Wallet Mapping Tests ============

    function test_MapPhoneToWallet_Success() public {
        // Test successful mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Verify mappings
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user1);
        assertEq(terFi.getPhoneForWallet(user1), VALID_PHONE_1);
        assertTrue(terFi.isPhoneNumberRegistered(VALID_PHONE_1));
        assertTrue(terFi.isWalletAddressRegistered(user1));
        assertEq(terFi.totalRegisteredUsers(), 1);
    }

    function test_MapPhoneToWallet_InvalidPhoneNumber() public {
        // Test with invalid phone number
        vm.expectRevert(TerFiCore.InvalidPhoneNumber.selector);
        terFi.mapPhoneToWallet(INVALID_PHONE_SHORT, user1);
    }

    function test_MapPhoneToWallet_ZeroAddress() public {
        // Test with zero address
        vm.expectRevert(TerFiCore.InvalidWalletAddress.selector);
        terFi.mapPhoneToWallet(VALID_PHONE_1, address(0));
    }

    function test_MapPhoneToWallet_PhoneAlreadyRegistered() public {
        // First registration
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Try to register same phone number again
        vm.expectRevert(TerFiCore.PhoneNumberAlreadyRegistered.selector);
        terFi.mapPhoneToWallet(VALID_PHONE_1, user2);
    }

    function test_MapPhoneToWallet_WalletAlreadyRegistered() public {
        // First registration
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Try to register same wallet again
        vm.expectRevert(TerFiCore.WalletAlreadyRegistered.selector);
        terFi.mapPhoneToWallet(VALID_PHONE_2, user1);
    }

    function test_MapPhoneToWallet_MultipleUsers() public {
        // Register multiple users
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);
        terFi.mapPhoneToWallet(VALID_PHONE_2, user2);
        terFi.mapPhoneToWallet(VALID_PHONE_3, user3);

        // Verify all mappings
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user1);
        assertEq(terFi.getWalletForPhone(VALID_PHONE_2), user2);
        assertEq(terFi.getWalletForPhone(VALID_PHONE_3), user3);
        assertEq(terFi.totalRegisteredUsers(), 3);
    }

    // ============ Update Functions Tests ============

    function test_UpdateWalletForPhone_Success() public {
        // Initial mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Update from user1 (wallet owner)
        vm.prank(user1);
        terFi.updateWalletForPhone(VALID_PHONE_1, user2);

        // Verify update
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user2);
        assertEq(terFi.getPhoneForWallet(user2), VALID_PHONE_1);
        assertFalse(terFi.isWalletAddressRegistered(user1));
        assertTrue(terFi.isWalletAddressRegistered(user2));
        assertEq(terFi.getPhoneForWallet(user1), ""); // Old mapping removed
    }

    function test_UpdateWalletForPhone_OnlyOwnerOrWalletOwner() public {
        // Initial mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Try to update from unauthorized user
        vm.prank(user2);
        vm.expectRevert(TerFiCore.UnauthorizedAccess.selector);
        terFi.updateWalletForPhone(VALID_PHONE_1, user3);
    }

    function test_UpdatePhoneForWallet_Success() public {
        // Initial mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Update from user1 (wallet owner)
        vm.prank(user1);
        terFi.updatePhoneForWallet(VALID_PHONE_1, VALID_PHONE_2);

        // Verify update
        assertEq(terFi.getWalletForPhone(VALID_PHONE_2), user1);
        assertEq(terFi.getPhoneForWallet(user1), VALID_PHONE_2);
        assertFalse(terFi.isPhoneNumberRegistered(VALID_PHONE_1));
        assertTrue(terFi.isPhoneNumberRegistered(VALID_PHONE_2));
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), address(0)); // Old mapping removed
    }

    // ============ Admin Functions Tests ============

    function test_AdminUpdateMapping_Success() public {
        // Admin force update
        terFi.adminUpdateMapping(VALID_PHONE_1, user1);

        // Verify mapping
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user1);
        assertEq(terFi.getPhoneForWallet(user1), VALID_PHONE_1);
    }

    function test_AdminUpdateMapping_OnlyOwner() public {
        // Try admin update from non-owner
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        terFi.adminUpdateMapping(VALID_PHONE_1, user2);
    }

    function test_Pause_Unpause() public {
        // Pause contract
        terFi.pause();

        // Try to map while paused
        vm.expectRevert(); // Pausable: paused
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Unpause contract
        terFi.unpause();

        // Should work after unpause
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user1);
    }

    function test_OnlyOwnerCanPause() public {
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        terFi.pause();
    }

    // ============ Event Tests ============

    function test_PhoneNumberMappedEvent() public {
        vm.expectEmit(true, true, false, true);
        emit TerFiCore.PhoneNumberMapped(
            VALID_PHONE_1,
            user1,
            block.timestamp
        );

        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);
    }

    function test_WalletUpdatedEvent() public {
        // Initial mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Expect update event
        vm.expectEmit(true, true, true, true);
        emit TerFiCore.WalletUpdated(
            VALID_PHONE_1,
            user1,
            user2,
            block.timestamp
        );

        vm.prank(user1);
        terFi.updateWalletForPhone(VALID_PHONE_1, user2);
    }

    function test_PhoneNumberUpdatedEvent() public {
        // Initial mapping
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Expect update event
        vm.expectEmit(true, true, true, true);
        emit TerFiCore.PhoneNumberUpdated(
            VALID_PHONE_1,
            VALID_PHONE_2,
            user1,
            block.timestamp
        );

        vm.prank(user1);
        terFi.updatePhoneForWallet(VALID_PHONE_1, VALID_PHONE_2);
    }

    // ============ View Functions Tests ============

    function test_ViewFunctions_UnregisteredData() public view {
        // Test with unregistered data
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), address(0));
        assertEq(terFi.getPhoneForWallet(user1), "");
        assertFalse(terFi.isPhoneNumberRegistered(VALID_PHONE_1));
        assertFalse(terFi.isWalletAddressRegistered(user1));
        assertEq(terFi.totalRegisteredUsers(), 0);
    }

    function test_ViewFunctions_RegisteredData() public {
        // Register data
        terFi.mapPhoneToWallet(VALID_PHONE_1, user1);

        // Test with registered data
        assertEq(terFi.getWalletForPhone(VALID_PHONE_1), user1);
        assertEq(terFi.getPhoneForWallet(user1), VALID_PHONE_1);
        assertTrue(terFi.isPhoneNumberRegistered(VALID_PHONE_1));
        assertTrue(terFi.isWalletAddressRegistered(user1));
        assertEq(terFi.totalRegisteredUsers(), 1);
    }

    // ============ Fuzz Testing ============

    function testFuzz_ValidPhoneNumberGeneration(uint256 seed) public view {
        // Generate a valid Nigerian phone number
        uint256 phoneNumber = 8000000000 + (seed % 2000000000); // 8xxxxxxxxx to 9xxxxxxxxx
        string memory validPhone = string(
            abi.encodePacked("+234", vm.toString(phoneNumber))
        );

        // Should be valid if it's exactly 14 characters
        if (bytes(validPhone).length == 14) {
            assertTrue(terFi.isValidNigerianPhoneNumber(validPhone));
        }
    }

    function testFuzz_MapPhoneToWallet(
        address randomWallet,
        uint256 seed
    ) public {
        // Skip zero address and existing addresses
        vm.assume(randomWallet != address(0));
        vm.assume(
            randomWallet != user1 &&
                randomWallet != user2 &&
                randomWallet != user3
        );

        // Generate valid phone number
        uint256 phoneNumber = 8000000000 + (seed % 2000000000);
        string memory validPhone = string(
            abi.encodePacked("+234", vm.toString(phoneNumber))
        );

        // Map and verify
        terFi.mapPhoneToWallet(validPhone, randomWallet);
        assertEq(terFi.getWalletForPhone(validPhone), randomWallet);
        assertEq(terFi.getPhoneForWallet(randomWallet), validPhone);
    }
}
