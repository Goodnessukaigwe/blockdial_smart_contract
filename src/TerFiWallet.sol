// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title TerFiWallet
 * @dev Account Abstraction wallet for Ter-fi users
 * @notice This is a smart contract wallet that can be controlled via phone number
 */
contract TerFiWallet is Ownable, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;

    // ============ State Variables ============

    string public phoneNumber;
    bool public initialized;

    // Supported tokens
    mapping(address => bool) public supportedTokens;
    address[] public supportedTokenList;

    // Transaction limits (in wei for ETH, in token units for ERC20)
    uint256 public dailyLimit = 10 ether; // 10 ETH default daily limit
    uint256 public singleTransactionLimit = 5 ether; // 5 ETH single transaction limit

    // Daily spending tracking
    mapping(uint256 => uint256) public dailySpent; // day => amount spent in ETH equivalent

    // Authorized operators (can send transactions on behalf of user)
    mapping(address => bool) public authorizedOperators;

    // Factory address that created this wallet
    address public factory;

    // ============ Events ============

    event WalletInitialized(
        address indexed owner,
        string phoneNumber,
        uint256 timestamp
    );

    event TokenReceived(
        address indexed token,
        address indexed from,
        uint256 amount,
        uint256 timestamp
    );

    event TokenSent(
        address indexed token,
        address indexed to,
        uint256 amount,
        uint256 timestamp
    );

    event EtherReceived(
        address indexed from,
        uint256 amount,
        uint256 timestamp
    );

    event EtherSent(address indexed to, uint256 amount, uint256 timestamp);

    event OperatorAuthorized(
        address indexed operator,
        bool authorized,
        uint256 timestamp
    );

    event LimitsUpdated(
        uint256 dailyLimit,
        uint256 singleTransactionLimit,
        uint256 timestamp
    );

    event SupportedTokenAdded(address indexed token, uint256 timestamp);

    event SupportedTokenRemoved(address indexed token, uint256 timestamp);

    // ============ Errors ============

    error AlreadyInitialized();
    error NotInitialized();
    error InvalidToken();
    error InsufficientBalance();
    error DailyLimitExceeded();
    error SingleTransactionLimitExceeded();
    error UnauthorizedOperator();
    error InvalidAmount();
    error TransferFailed();

    // ============ Modifiers ============

    modifier onlyInitialized() {
        if (!initialized) revert NotInitialized();
        _;
    }

    modifier onlyOwnerOrOperator() {
        if (msg.sender != owner() && !authorizedOperators[msg.sender]) {
            revert UnauthorizedOperator();
        }
        _;
    }

    modifier onlyFactory() {
        require(msg.sender == factory, "Only factory can call");
        _;
    }

    // ============ Constructor ============

    constructor() Ownable(msg.sender) {
        // Implementation contract - will be overridden in initialize()
        factory = msg.sender;
    }

    // ============ Initialization ============

    /**
     * @dev Initialize the wallet (called by factory)
     * @param _owner Initial owner of the wallet
     * @param _phoneNumber Associated phone number
     */
    function initialize(address _owner, string calldata _phoneNumber) external {
        if (initialized) revert AlreadyInitialized();
        require(_owner != address(0), "Invalid owner");
        require(bytes(_phoneNumber).length > 0, "Invalid phone number");

        // Only allow initialization by factory or during deployment
        if (factory != address(0) && msg.sender != factory) {
            revert("Only factory can call");
        }

        _transferOwnership(_owner);
        phoneNumber = _phoneNumber;
        if (factory == address(0)) {
            factory = msg.sender; // Set the factory address on first initialization
        }
        initialized = true;

        emit WalletInitialized(_owner, _phoneNumber, block.timestamp);
    }

    // ============ Receive Functions ============

    /**
     * @dev Receive ETH
     */
    receive() external payable {
        emit EtherReceived(msg.sender, msg.value, block.timestamp);
    }

    /**
     * @dev Fallback function
     */
    fallback() external payable {
        emit EtherReceived(msg.sender, msg.value, block.timestamp);
    }

    // ============ Token Management ============

    /**
     * @dev Add supported token
     * @param token Token address to add
     */
    function addSupportedToken(
        address token
    ) external onlyOwner onlyInitialized {
        require(token != address(0), "Invalid token address");
        require(!supportedTokens[token], "Token already supported");

        supportedTokens[token] = true;
        supportedTokenList.push(token);

        emit SupportedTokenAdded(token, block.timestamp);
    }

    /**
     * @dev Remove supported token
     * @param token Token address to remove
     */
    function removeSupportedToken(
        address token
    ) external onlyOwner onlyInitialized {
        require(supportedTokens[token], "Token not supported");

        supportedTokens[token] = false;

        // Remove from array
        for (uint256 i = 0; i < supportedTokenList.length; i++) {
            if (supportedTokenList[i] == token) {
                supportedTokenList[i] = supportedTokenList[
                    supportedTokenList.length - 1
                ];
                supportedTokenList.pop();
                break;
            }
        }

        emit SupportedTokenRemoved(token, block.timestamp);
    }

    // ============ Transfer Functions ============

    /**
     * @dev Send ETH to an address
     * @param to Recipient address
     * @param amount Amount to send
     */
    function sendEther(
        address payable to,
        uint256 amount
    ) external onlyOwnerOrOperator onlyInitialized nonReentrant whenNotPaused {
        require(to != address(0), "Invalid recipient");
        if (amount == 0) revert InvalidAmount();
        if (address(this).balance < amount) revert InsufficientBalance();

        _checkLimits(amount);
        _updateDailySpent(amount);

        (bool success, ) = to.call{value: amount}("");
        if (!success) revert TransferFailed();

        emit EtherSent(to, amount, block.timestamp);
    }

    /**
     * @dev Send ERC20 token to an address
     * @param token Token contract address
     * @param to Recipient address
     * @param amount Amount to send
     */
    function sendToken(
        address token,
        address to,
        uint256 amount
    ) external onlyOwnerOrOperator onlyInitialized nonReentrant whenNotPaused {
        require(to != address(0), "Invalid recipient");
        if (amount == 0) revert InvalidAmount();
        if (!supportedTokens[token]) revert InvalidToken();

        IERC20 tokenContract = IERC20(token);
        if (tokenContract.balanceOf(address(this)) < amount)
            revert InsufficientBalance();

        // For simplicity, we check limits based on token amount (not USD equivalent)
        _checkLimits(amount);
        _updateDailySpent(amount);

        tokenContract.safeTransfer(to, amount);

        emit TokenSent(token, to, amount, block.timestamp);
    }

    // ============ Batch Operations ============

    /**
     * @dev Send ETH to multiple addresses
     * @param recipients Array of recipient addresses
     * @param amounts Array of amounts to send
     */
    function batchSendEther(
        address payable[] calldata recipients,
        uint256[] calldata amounts
    ) external onlyOwnerOrOperator onlyInitialized nonReentrant whenNotPaused {
        require(recipients.length == amounts.length, "Array length mismatch");
        require(recipients.length <= 10, "Too many recipients"); // Max 10 per batch

        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            totalAmount += amounts[i];
        }

        if (address(this).balance < totalAmount) revert InsufficientBalance();
        _checkLimits(totalAmount);
        _updateDailySpent(totalAmount);

        for (uint256 i = 0; i < recipients.length; i++) {
            require(recipients[i] != address(0), "Invalid recipient");
            if (amounts[i] > 0) {
                (bool success, ) = recipients[i].call{value: amounts[i]}("");
                if (!success) revert TransferFailed();
                emit EtherSent(recipients[i], amounts[i], block.timestamp);
            }
        }
    }

    // ============ View Functions ============

    /**
     * @dev Get ETH balance
     * @return balance ETH balance in wei
     */
    function getEthBalance() external view returns (uint256 balance) {
        return address(this).balance;
    }

    /**
     * @dev Get token balance
     * @param token Token contract address
     * @return balance Token balance
     */
    function getTokenBalance(
        address token
    ) external view returns (uint256 balance) {
        return IERC20(token).balanceOf(address(this));
    }

    /**
     * @dev Get all supported tokens
     * @return tokens Array of supported token addresses
     */
    function getSupportedTokens()
        external
        view
        returns (address[] memory tokens)
    {
        return supportedTokenList;
    }

    /**
     * @dev Get today's spent amount
     * @return spent Amount spent today
     */
    function getTodaySpent() external view returns (uint256 spent) {
        return dailySpent[_getCurrentDay()];
    }

    /**
     * @dev Get remaining daily limit
     * @return remaining Remaining amount for today
     */
    function getRemainingDailyLimit()
        external
        view
        returns (uint256 remaining)
    {
        uint256 spent = dailySpent[_getCurrentDay()];
        return spent >= dailyLimit ? 0 : dailyLimit - spent;
    }

    // ============ Admin Functions ============

    /**
     * @dev Set transaction limits
     * @param _dailyLimit New daily limit
     * @param _singleTransactionLimit New single transaction limit
     */
    function setLimits(
        uint256 _dailyLimit,
        uint256 _singleTransactionLimit
    ) external onlyOwner onlyInitialized {
        require(
            _singleTransactionLimit <= _dailyLimit,
            "Single limit cannot exceed daily limit"
        );

        dailyLimit = _dailyLimit;
        singleTransactionLimit = _singleTransactionLimit;

        emit LimitsUpdated(
            _dailyLimit,
            _singleTransactionLimit,
            block.timestamp
        );
    }

    /**
     * @dev Authorize/deauthorize an operator
     * @param operator Operator address
     * @param authorized Whether to authorize or deauthorize
     */
    function setOperatorAuthorization(
        address operator,
        bool authorized
    ) external onlyOwner onlyInitialized {
        require(operator != address(0), "Invalid operator");
        require(operator != owner(), "Owner cannot be operator");

        authorizedOperators[operator] = authorized;

        emit OperatorAuthorized(operator, authorized, block.timestamp);
    }

    /**
     * @dev Pause the wallet
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @dev Unpause the wallet
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    // ============ Internal Functions ============

    /**
     * @dev Check transaction limits
     * @param amount Amount to check
     */
    function _checkLimits(uint256 amount) internal view {
        if (amount > singleTransactionLimit)
            revert SingleTransactionLimitExceeded();

        uint256 todaySpent = dailySpent[_getCurrentDay()];
        if (todaySpent + amount > dailyLimit) revert DailyLimitExceeded();
    }

    /**
     * @dev Update daily spent amount
     * @param amount Amount to add to daily spent
     */
    function _updateDailySpent(uint256 amount) internal {
        dailySpent[_getCurrentDay()] += amount;
    }

    /**
     * @dev Get current day number
     * @return day Current day (timestamp / 86400)
     */
    function _getCurrentDay() internal view returns (uint256 day) {
        return block.timestamp / 86400;
    }
}
