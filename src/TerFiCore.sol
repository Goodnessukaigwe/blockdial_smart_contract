// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title TerFiCore
 * @dev Core contract for mapping Nigerian phone numbers (+234) to wallet addresses
 * @author Ter-fi Team
 */
contract TerFiCore is Ownable, ReentrancyGuard, Pausable {
    // ============ State Variables ============

    /// @notice Mapping from phone number to wallet address
    mapping(string => address) public phoneToWallet;

    /// @notice Mapping from wallet address to phone number
    mapping(address => string) public walletToPhone;

    /// @notice Tracks if a phone number is registered
    mapping(string => bool) public isPhoneRegistered;

    /// @notice Tracks if a wallet address is registered
    mapping(address => bool) public isWalletRegistered;

    /// @notice Counter for total registered users
    uint256 public totalRegisteredUsers;

    // ============ Events ============

    /// @notice Emitted when a new phone number is mapped to a wallet
    event PhoneNumberMapped(
        string indexed phoneNumber,
        address indexed walletAddress,
        uint256 timestamp
    );

    /// @notice Emitted when a phone number mapping is updated
    event PhoneNumberUpdated(
        string indexed oldPhoneNumber,
        string indexed newPhoneNumber,
        address indexed walletAddress,
        uint256 timestamp
    );

    /// @notice Emitted when a wallet mapping is updated
    event WalletUpdated(
        string indexed phoneNumber,
        address indexed oldWallet,
        address indexed newWallet,
        uint256 timestamp
    );

    // ============ Errors ============

    error InvalidPhoneNumber();
    error PhoneNumberAlreadyRegistered();
    error WalletAlreadyRegistered();
    error PhoneNumberNotRegistered();
    error WalletNotRegistered();
    error InvalidWalletAddress();
    error UnauthorizedAccess();

    // ============ Modifiers ============

    /// @notice Validates Nigerian phone number format (+234xxxxxxxxxx)
    modifier validNigerianPhone(string memory phoneNumber) {
        if (!isValidNigerianPhoneNumber(phoneNumber)) {
            revert InvalidPhoneNumber();
        }
        _;
    }

    /// @notice Ensures phone number is not already registered
    modifier phoneNotRegistered(string memory phoneNumber) {
        if (isPhoneRegistered[phoneNumber]) {
            revert PhoneNumberAlreadyRegistered();
        }
        _;
    }

    /// @notice Ensures wallet is not already registered
    modifier walletNotRegistered(address wallet) {
        if (isWalletRegistered[wallet]) {
            revert WalletAlreadyRegistered();
        }
        _;
    }

    /// @notice Ensures phone number is registered
    modifier phoneExists(string memory phoneNumber) {
        if (!isPhoneRegistered[phoneNumber]) {
            revert PhoneNumberNotRegistered();
        }
        _;
    }

    // ============ Constructor ============

    constructor() Ownable(msg.sender) {}

    // ============ Core Functions ============

    /**
     * @notice Maps a Nigerian phone number to a wallet address
     * @param phoneNumber The phone number in format +234xxxxxxxxxx
     * @param walletAddress The wallet address to map to
     */
    function mapPhoneToWallet(
        string memory phoneNumber,
        address walletAddress
    )
        external
        whenNotPaused
        validNigerianPhone(phoneNumber)
        phoneNotRegistered(phoneNumber)
        walletNotRegistered(walletAddress)
    {
        if (walletAddress == address(0)) {
            revert InvalidWalletAddress();
        }

        // Create the mapping
        phoneToWallet[phoneNumber] = walletAddress;
        walletToPhone[walletAddress] = phoneNumber;

        // Update registration status
        isPhoneRegistered[phoneNumber] = true;
        isWalletRegistered[walletAddress] = true;

        // Increment counter
        totalRegisteredUsers++;

        emit PhoneNumberMapped(phoneNumber, walletAddress, block.timestamp);
    }

    /**
     * @notice Updates the wallet address for an existing phone number
     * @param phoneNumber The registered phone number
     * @param newWalletAddress The new wallet address
     */
    function updateWalletForPhone(
        string memory phoneNumber,
        address newWalletAddress
    )
        external
        whenNotPaused
        phoneExists(phoneNumber)
        walletNotRegistered(newWalletAddress)
    {
        if (newWalletAddress == address(0)) {
            revert InvalidWalletAddress();
        }

        // Only owner or current wallet owner can update
        address currentWallet = phoneToWallet[phoneNumber];
        if (msg.sender != owner() && msg.sender != currentWallet) {
            revert UnauthorizedAccess();
        }

        // Update mappings
        address oldWallet = phoneToWallet[phoneNumber];
        phoneToWallet[phoneNumber] = newWalletAddress;
        walletToPhone[newWalletAddress] = phoneNumber;

        // Update registration status
        isWalletRegistered[oldWallet] = false;
        isWalletRegistered[newWalletAddress] = true;
        delete walletToPhone[oldWallet];

        emit WalletUpdated(
            phoneNumber,
            oldWallet,
            newWalletAddress,
            block.timestamp
        );
    }

    /**
     * @notice Updates the phone number for an existing wallet
     * @param oldPhoneNumber The current phone number
     * @param newPhoneNumber The new phone number
     */
    function updatePhoneForWallet(
        string memory oldPhoneNumber,
        string memory newPhoneNumber
    )
        external
        whenNotPaused
        validNigerianPhone(newPhoneNumber)
        phoneExists(oldPhoneNumber)
        phoneNotRegistered(newPhoneNumber)
    {
        address walletAddress = phoneToWallet[oldPhoneNumber];

        // Only owner or wallet owner can update
        if (msg.sender != owner() && msg.sender != walletAddress) {
            revert UnauthorizedAccess();
        }

        // Update mappings
        phoneToWallet[newPhoneNumber] = walletAddress;
        walletToPhone[walletAddress] = newPhoneNumber;

        // Update registration status
        isPhoneRegistered[oldPhoneNumber] = false;
        isPhoneRegistered[newPhoneNumber] = true;
        delete phoneToWallet[oldPhoneNumber];

        emit PhoneNumberUpdated(
            oldPhoneNumber,
            newPhoneNumber,
            walletAddress,
            block.timestamp
        );
    }

    // ============ View Functions ============

    /**
     * @notice Gets the wallet address for a phone number
     * @param phoneNumber The phone number to look up
     * @return The associated wallet address
     */
    function getWalletForPhone(
        string memory phoneNumber
    ) external view returns (address) {
        return phoneToWallet[phoneNumber];
    }

    /**
     * @notice Gets the phone number for a wallet address
     * @param walletAddress The wallet address to look up
     * @return The associated phone number
     */
    function getPhoneForWallet(
        address walletAddress
    ) external view returns (string memory) {
        return walletToPhone[walletAddress];
    }

    /**
     * @notice Checks if a phone number is registered
     * @param phoneNumber The phone number to check
     * @return True if registered, false otherwise
     */
    function isPhoneNumberRegistered(
        string memory phoneNumber
    ) external view returns (bool) {
        return isPhoneRegistered[phoneNumber];
    }

    /**
     * @notice Checks if a wallet address is registered
     * @param walletAddress The wallet address to check
     * @return True if registered, false otherwise
     */
    function isWalletAddressRegistered(
        address walletAddress
    ) external view returns (bool) {
        return isWalletRegistered[walletAddress];
    }

    // ============ Utility Functions ============

    /**
     * @notice Validates Nigerian phone number format
     * @param phoneNumber The phone number to validate
     * @return True if valid, false otherwise
     */
    function isValidNigerianPhoneNumber(
        string memory phoneNumber
    ) public pure returns (bool) {
        bytes memory phoneBytes = bytes(phoneNumber);

        // Must be exactly 14 characters (+234xxxxxxxxxx)
        if (phoneBytes.length != 14) {
            return false;
        }

        // Must start with +234
        if (
            phoneBytes[0] != "+" ||
            phoneBytes[1] != "2" ||
            phoneBytes[2] != "3" ||
            phoneBytes[3] != "4"
        ) {
            return false;
        }

        // Remaining 10 characters must be digits
        for (uint i = 4; i < 14; i++) {
            if (phoneBytes[i] < "0" || phoneBytes[i] > "9") {
                return false;
            }
        }

        return true;
    }

    // ============ Admin Functions ============

    /**
     * @notice Emergency function to pause the contract
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Emergency function to unpause the contract
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @notice Admin function to force update a mapping (emergency use only)
     * @param phoneNumber The phone number
     * @param walletAddress The wallet address
     */
    function adminUpdateMapping(
        string memory phoneNumber,
        address walletAddress
    ) external onlyOwner validNigerianPhone(phoneNumber) {
        if (walletAddress == address(0)) {
            revert InvalidWalletAddress();
        }

        address oldWallet = phoneToWallet[phoneNumber];
        string memory oldPhone = walletToPhone[walletAddress];

        // Clean up old mappings if they exist
        if (oldWallet != address(0)) {
            isWalletRegistered[oldWallet] = false;
            delete walletToPhone[oldWallet];
        }

        if (bytes(oldPhone).length > 0) {
            isPhoneRegistered[oldPhone] = false;
            delete phoneToWallet[oldPhone];
        }

        // Create new mappings
        phoneToWallet[phoneNumber] = walletAddress;
        walletToPhone[walletAddress] = phoneNumber;
        isPhoneRegistered[phoneNumber] = true;
        isWalletRegistered[walletAddress] = true;

        emit PhoneNumberMapped(phoneNumber, walletAddress, block.timestamp);
    }
}
