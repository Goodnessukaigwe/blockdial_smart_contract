// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/proxy/Clones.sol";
import "./TerFiCore.sol";
import "./TerFiWallet.sol";

/**
 * @title TerFiWalletFactory
 * @dev Factory contract to create Account Abstraction wallets for phone numbers
 * @notice This contract automatically creates AA wallets when users register phone numbers
 */
contract TerFiWalletFactory is Ownable, ReentrancyGuard, Pausable {
    using Clones for address;

    // ============ State Variables ============

    TerFiCore public immutable terFiCore;

    // Mapping to track created wallets
    mapping(address => bool) public isCreatedWallet;
    mapping(string => address) public phoneToCreatedWallet;

    // Counter for created wallets
    uint256 public totalWalletsCreated;

    // Wallet implementation for clones
    address public immutable walletImplementation;

    // ============ Events ============

    event WalletCreated(
        string indexed phoneNumber,
        address indexed walletAddress,
        address indexed owner,
        uint256 timestamp
    );

    event BatchWalletsCreated(
        string[] phoneNumbers,
        address[] walletAddresses,
        address indexed owner,
        uint256 timestamp
    );

    // ============ Errors ============

    error InvalidPhoneNumber();
    error WalletAlreadyExists();
    error WalletCreationFailed();
    error InvalidOwnerAddress();
    error InvalidBatchSize();
    error PhoneAlreadyRegistered();

    // ============ Constructor ============

    constructor(address _terFiCore) Ownable(msg.sender) {
        require(_terFiCore != address(0), "Invalid TerFiCore address");
        terFiCore = TerFiCore(_terFiCore);

        // Deploy wallet implementation
        walletImplementation = address(new TerFiWallet());
    }

    // ============ Main Functions ============

    /**
     * @dev Create a new AA wallet for a phone number and map it
     * @param phoneNumber Nigerian phone number (+234xxxxxxxxxx)
     * @return walletAddress The address of the created wallet
     */
    function createWalletForPhone(
        string calldata phoneNumber
    ) external whenNotPaused nonReentrant returns (address walletAddress) {
        return _createWalletForPhone(phoneNumber, msg.sender);
    }

    /**
     * @dev Create a new AA wallet for a phone number with specified owner
     * @param phoneNumber Nigerian phone number (+234xxxxxxxxxx)
     * @param owner Owner of the wallet
     * @return walletAddress The address of the created wallet
     */
    function createWalletForPhoneWithOwner(
        string calldata phoneNumber,
        address owner
    ) external whenNotPaused nonReentrant returns (address walletAddress) {
        if (owner == address(0)) revert InvalidOwnerAddress();
        return _createWalletForPhone(phoneNumber, owner);
    }

    /**
     * @dev Batch create wallets for multiple phone numbers
     * @param phoneNumbers Array of Nigerian phone numbers
     * @return walletAddresses Array of created wallet addresses
     */
    function batchCreateWallets(
        string[] calldata phoneNumbers
    )
        external
        whenNotPaused
        nonReentrant
        returns (address[] memory walletAddresses)
    {
        uint256 length = phoneNumbers.length;
        if (length == 0 || length > 10) revert InvalidBatchSize(); // Max 10 per batch

        walletAddresses = new address[](length);

        for (uint256 i = 0; i < length; i++) {
            walletAddresses[i] = _createWalletForPhone(
                phoneNumbers[i],
                msg.sender
            );
        }

        emit BatchWalletsCreated(
            phoneNumbers,
            walletAddresses,
            msg.sender,
            block.timestamp
        );

        return walletAddresses;
    }

    /**
     * @dev Batch create wallets for multiple phone numbers with specified owner
     * @param phoneNumbers Array of Nigerian phone numbers
     * @param owner Owner of all wallets
     * @return walletAddresses Array of created wallet addresses
     */
    function batchCreateWalletsWithOwner(
        string[] calldata phoneNumbers,
        address owner
    )
        external
        whenNotPaused
        nonReentrant
        returns (address[] memory walletAddresses)
    {
        if (owner == address(0)) revert InvalidOwnerAddress();
        uint256 length = phoneNumbers.length;
        if (length == 0 || length > 10) revert InvalidBatchSize();

        walletAddresses = new address[](length);

        for (uint256 i = 0; i < length; i++) {
            walletAddresses[i] = _createWalletForPhone(phoneNumbers[i], owner);
        }

        emit BatchWalletsCreated(
            phoneNumbers,
            walletAddresses,
            owner,
            block.timestamp
        );

        return walletAddresses;
    }

    // ============ Internal Functions ============

    /**
     * @dev Internal function to create wallet for phone number
     * @param phoneNumber Phone number to create wallet for
     * @param owner Owner of the wallet
     * @return walletAddress Address of created wallet
     */
    function _createWalletForPhone(
        string calldata phoneNumber,
        address owner
    ) internal returns (address walletAddress) {
        // Validate phone number
        if (!terFiCore.isValidNigerianPhoneNumber(phoneNumber)) {
            revert InvalidPhoneNumber();
        }

        // Check if wallet already exists for this phone
        if (phoneToCreatedWallet[phoneNumber] != address(0)) {
            revert WalletAlreadyExists();
        }

        // Check if phone is already registered in core
        if (terFiCore.isPhoneNumberRegistered(phoneNumber)) {
            revert PhoneAlreadyRegistered();
        }

        // Create new wallet using CREATE2 for deterministic addresses
        walletAddress = _createWallet(phoneNumber, owner);

        // Map the phone number to the created wallet in TerFiCore
        terFiCore.mapPhoneToWallet(phoneNumber, walletAddress);

        // Track the created wallet
        isCreatedWallet[walletAddress] = true;
        phoneToCreatedWallet[phoneNumber] = walletAddress;
        totalWalletsCreated++;

        emit WalletCreated(phoneNumber, walletAddress, owner, block.timestamp);

        return walletAddress;
    }

    /**
     * @dev Internal function to create wallet using CREATE2
     * @param phoneNumber Phone number for salt generation
     * @param owner Initial owner of the wallet
     * @return walletAddress Address of created wallet
     */
    function _createWallet(
        string memory phoneNumber,
        address owner
    ) internal returns (address walletAddress) {
        // Generate salt from phone number for deterministic address
        bytes32 salt = keccak256(abi.encodePacked(phoneNumber, block.chainid));

        // Create wallet using minimal proxy pattern (EIP-1167) via OpenZeppelin Clones
        walletAddress = walletImplementation.cloneDeterministic(salt);

        if (walletAddress == address(0)) {
            revert WalletCreationFailed();
        }

        // Initialize the wallet
        TerFiWallet(payable(walletAddress)).initialize(owner, phoneNumber);

        return walletAddress;
    }

    // ============ View Functions ============

    /**
     * @dev Get the deterministic address for a phone number without creating
     * @param phoneNumber Nigerian phone number
     * @return predictedAddress The predicted wallet address
     */
    function predictWalletAddress(
        string calldata phoneNumber
    ) external view returns (address predictedAddress) {
        bytes32 salt = keccak256(abi.encodePacked(phoneNumber, block.chainid));
        return
            walletImplementation.predictDeterministicAddress(
                salt,
                address(this)
            );
    }

    /**
     * @dev Check if a wallet was created by this factory
     * @param walletAddress Address to check
     * @return created True if wallet was created by this factory
     */
    function isWalletCreatedByFactory(
        address walletAddress
    ) external view returns (bool created) {
        return isCreatedWallet[walletAddress];
    }

    /**
     * @dev Get wallet address for a phone number
     * @param phoneNumber Phone number to check
     * @return walletAddress Address of wallet or zero address if not found
     */
    function getWalletForPhone(
        string calldata phoneNumber
    ) external view returns (address walletAddress) {
        return phoneToCreatedWallet[phoneNumber];
    }

    /**
     * @dev Check if phone number has a wallet created by this factory
     * @param phoneNumber Phone number to check
     * @return hasWallet True if phone has wallet created by this factory
     */
    function hasWalletForPhone(
        string calldata phoneNumber
    ) external view returns (bool hasWallet) {
        return phoneToCreatedWallet[phoneNumber] != address(0);
    }

    /**
     * @dev Get wallet implementation address
     * @return implementation Address of wallet implementation
     */
    function getWalletImplementation()
        external
        view
        returns (address implementation)
    {
        return walletImplementation;
    }

    // ============ Admin Functions ============

    /**
     * @dev Pause the contract (only owner)
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @dev Unpause the contract (only owner)
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @dev Emergency function to create wallet for user (admin only)
     * @param phoneNumber Phone number
     * @param owner Wallet owner
     * @return walletAddress Created wallet address
     */
    function adminCreateWallet(
        string calldata phoneNumber,
        address owner
    ) external onlyOwner whenNotPaused returns (address walletAddress) {
        if (owner == address(0)) revert InvalidOwnerAddress();

        if (phoneToCreatedWallet[phoneNumber] != address(0)) {
            revert WalletAlreadyExists();
        }

        walletAddress = _createWallet(phoneNumber, owner);

        // Map in core contract using regular function
        terFiCore.mapPhoneToWallet(phoneNumber, walletAddress);

        // Track the created wallet
        isCreatedWallet[walletAddress] = true;
        phoneToCreatedWallet[phoneNumber] = walletAddress;
        totalWalletsCreated++;

        emit WalletCreated(phoneNumber, walletAddress, owner, block.timestamp);

        return walletAddress;
    }
}
