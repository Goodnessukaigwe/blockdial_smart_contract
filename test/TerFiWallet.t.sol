// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {TerFiWallet} from "../src/TerFiWallet.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// Mock ERC20 token for testing
contract MockERC20 {
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    uint256 private _totalSupply;
    string public name = "Mock Token";
    string public symbol = "MOCK";
    uint8 public decimals = 18;

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        address owner = msg.sender;
        _transfer(owner, to, amount);
        return true;
    }

    function allowance(
        address owner,
        address spender
    ) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        address owner = msg.sender;
        _approve(owner, spender, amount);
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 amount
    ) public returns (bool) {
        address spender = msg.sender;
        uint256 currentAllowance = allowance(from, spender);
        if (currentAllowance != type(uint256).max) {
            require(
                currentAllowance >= amount,
                "ERC20: insufficient allowance"
            );
            _approve(from, spender, currentAllowance - amount);
        }
        _transfer(from, to, amount);
        return true;
    }

    function mint(address to, uint256 amount) public {
        _totalSupply += amount;
        _balances[to] += amount;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");
        uint256 fromBalance = _balances[from];
        require(
            fromBalance >= amount,
            "ERC20: transfer amount exceeds balance"
        );
        _balances[from] = fromBalance - amount;
        _balances[to] += amount;
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");
        _allowances[owner][spender] = amount;
    }
}

contract TerFiWalletTest is Test {
    TerFiWallet public wallet;
    MockERC20 public mockToken;

    address public factory;
    address public owner;
    address public user1;
    address public user2;
    address public operator;

    string constant PHONE_NUMBER = "+2348123456789";

    function setUp() public {
        factory = address(this); // This contract acts as factory
        owner = makeAddr("owner");
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        operator = makeAddr("operator");

        // Deploy wallet (as factory would)
        wallet = new TerFiWallet();

        // Deploy mock token
        mockToken = new MockERC20();
        mockToken.mint(address(wallet), 1000e18);

        // Initialize wallet
        wallet.initialize(owner, PHONE_NUMBER);
    }

    // ============ Initialization Tests ============

    function test_WalletInitialization() public view {
        assertTrue(wallet.initialized());
        assertEq(wallet.owner(), owner);
        assertEq(wallet.phoneNumber(), PHONE_NUMBER);
        assertEq(wallet.factory(), address(this));
    }

    function test_CannotInitializeTwice() public {
        vm.expectRevert(TerFiWallet.AlreadyInitialized.selector);
        wallet.initialize(user1, "+2347087654321");
    }

    function test_OnlyFactoryCanInitialize() public {
        TerFiWallet newWallet = new TerFiWallet();

        vm.prank(user1);
        vm.expectRevert("Only factory can call");
        newWallet.initialize(owner, PHONE_NUMBER);
    }

    // ============ ETH Handling Tests ============

    function test_ReceiveEther() public {
        uint256 amount = 1 ether;

        // Send ETH to wallet
        vm.deal(address(this), amount);
        (bool success, ) = address(wallet).call{value: amount}("");
        assertTrue(success);

        // Check balance
        assertEq(wallet.getEthBalance(), amount);
        assertEq(address(wallet).balance, amount);
    }

    function test_SendEther_Success() public {
        // Give wallet some ETH
        vm.deal(address(wallet), 2 ether);

        // Send ETH as owner
        vm.prank(owner);
        wallet.sendEther(payable(user1), 1 ether);

        // Check balances
        assertEq(user1.balance, 1 ether);
        assertEq(wallet.getEthBalance(), 1 ether);
    }

    function test_SendEther_OnlyOwnerOrOperator() public {
        vm.deal(address(wallet), 1 ether);

        // Try to send from unauthorized user
        vm.prank(user1);
        vm.expectRevert(TerFiWallet.UnauthorizedOperator.selector);
        wallet.sendEther(payable(user2), 0.5 ether);
    }

    function test_SendEther_InsufficientBalance() public {
        vm.deal(address(wallet), 1 ether);

        // Try to send more than balance
        vm.prank(owner);
        vm.expectRevert(TerFiWallet.InsufficientBalance.selector);
        wallet.sendEther(payable(user1), 2 ether);
    }

    function test_SendEther_ZeroAmount() public {
        vm.deal(address(wallet), 1 ether);

        vm.prank(owner);
        vm.expectRevert(TerFiWallet.InvalidAmount.selector);
        wallet.sendEther(payable(user1), 0);
    }

    function test_SendEther_ZeroAddress() public {
        vm.deal(address(wallet), 1 ether);

        vm.prank(owner);
        vm.expectRevert("Invalid recipient");
        wallet.sendEther(payable(address(0)), 0.5 ether);
    }

    // ============ Token Management Tests ============

    function test_AddSupportedToken() public {
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        assertTrue(wallet.supportedTokens(address(mockToken)));

        address[] memory supportedTokens = wallet.getSupportedTokens();
        assertEq(supportedTokens.length, 1);
        assertEq(supportedTokens[0], address(mockToken));
    }

    function test_AddSupportedToken_OnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        wallet.addSupportedToken(address(mockToken));
    }

    function test_AddSupportedToken_ZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert("Invalid token address");
        wallet.addSupportedToken(address(0));
    }

    function test_AddSupportedToken_AlreadySupported() public {
        // Add token first time
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        // Try to add again
        vm.prank(owner);
        vm.expectRevert("Token already supported");
        wallet.addSupportedToken(address(mockToken));
    }

    function test_RemoveSupportedToken() public {
        // Add token first
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        // Remove token
        vm.prank(owner);
        wallet.removeSupportedToken(address(mockToken));

        assertFalse(wallet.supportedTokens(address(mockToken)));

        address[] memory supportedTokens = wallet.getSupportedTokens();
        assertEq(supportedTokens.length, 0);
    }

    function test_RemoveSupportedToken_NotSupported() public {
        vm.prank(owner);
        vm.expectRevert("Token not supported");
        wallet.removeSupportedToken(address(mockToken));
    }

    // ============ Token Transfer Tests ============

    function test_SendToken_Success() public {
        // Add token as supported
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        // Send tokens (4 tokens, which is < 5 ether limit)
        vm.prank(owner);
        wallet.sendToken(address(mockToken), user1, 4e18);

        // Check balances
        assertEq(mockToken.balanceOf(user1), 4e18);
        assertEq(wallet.getTokenBalance(address(mockToken)), 996e18);
    }

    function test_SendToken_UnsupportedToken() public {
        vm.prank(owner);
        vm.expectRevert(TerFiWallet.InvalidToken.selector);
        wallet.sendToken(address(mockToken), user1, 100e18);
    }

    function test_SendToken_InsufficientBalance() public {
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        vm.prank(owner);
        vm.expectRevert(TerFiWallet.InsufficientBalance.selector);
        wallet.sendToken(address(mockToken), user1, 2000e18); // More than 1000e18 balance
    }

    function test_SendToken_OnlyOwnerOrOperator() public {
        vm.prank(owner);
        wallet.addSupportedToken(address(mockToken));

        vm.prank(user1);
        vm.expectRevert(TerFiWallet.UnauthorizedOperator.selector);
        wallet.sendToken(address(mockToken), user2, 100e18);
    }

    // ============ Batch Operations Tests ============

    function test_BatchSendEther_Success() public {
        vm.deal(address(wallet), 3 ether);

        address payable[] memory recipients = new address payable[](3);
        recipients[0] = payable(user1);
        recipients[1] = payable(user2);
        recipients[2] = payable(operator);

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 1 ether;
        amounts[1] = 0.5 ether;
        amounts[2] = 0.3 ether;

        vm.prank(owner);
        wallet.batchSendEther(recipients, amounts);

        // Check balances
        assertEq(user1.balance, 1 ether);
        assertEq(user2.balance, 0.5 ether);
        assertEq(operator.balance, 0.3 ether);
        assertEq(wallet.getEthBalance(), 1.2 ether); // 3 - 1.8 = 1.2
    }

    function test_BatchSendEther_ArrayLengthMismatch() public {
        address payable[] memory recipients = new address payable[](2);
        uint256[] memory amounts = new uint256[](3);

        vm.prank(owner);
        vm.expectRevert("Array length mismatch");
        wallet.batchSendEther(recipients, amounts);
    }

    function test_BatchSendEther_TooManyRecipients() public {
        address payable[] memory recipients = new address payable[](11);
        uint256[] memory amounts = new uint256[](11);

        vm.prank(owner);
        vm.expectRevert("Too many recipients");
        wallet.batchSendEther(recipients, amounts);
    }

    function test_BatchSendEther_InsufficientBalance() public {
        vm.deal(address(wallet), 1 ether);

        address payable[] memory recipients = new address payable[](2);
        recipients[0] = payable(user1);
        recipients[1] = payable(user2);

        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 0.8 ether;
        amounts[1] = 0.5 ether; // Total 1.3 ether > 1 ether balance

        vm.prank(owner);
        vm.expectRevert(TerFiWallet.InsufficientBalance.selector);
        wallet.batchSendEther(recipients, amounts);
    }

    // ============ Operator Management Tests ============

    function test_SetOperatorAuthorization() public {
        // Authorize operator
        vm.prank(owner);
        wallet.setOperatorAuthorization(operator, true);

        assertTrue(wallet.authorizedOperators(operator));

        // Operator should be able to send transactions
        vm.deal(address(wallet), 1 ether);
        vm.prank(operator);
        wallet.sendEther(payable(user1), 0.5 ether);

        assertEq(user1.balance, 0.5 ether);
    }

    function test_SetOperatorAuthorization_Deauthorize() public {
        // Authorize then deauthorize
        vm.prank(owner);
        wallet.setOperatorAuthorization(operator, true);

        vm.prank(owner);
        wallet.setOperatorAuthorization(operator, false);

        assertFalse(wallet.authorizedOperators(operator));

        // Operator should not be able to send transactions
        vm.deal(address(wallet), 1 ether);
        vm.prank(operator);
        vm.expectRevert(TerFiWallet.UnauthorizedOperator.selector);
        wallet.sendEther(payable(user1), 0.5 ether);
    }

    function test_SetOperatorAuthorization_OnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        wallet.setOperatorAuthorization(operator, true);
    }

    function test_SetOperatorAuthorization_ZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert("Invalid operator");
        wallet.setOperatorAuthorization(address(0), true);
    }

    function test_SetOperatorAuthorization_OwnerCannotBeOperator() public {
        vm.prank(owner);
        vm.expectRevert("Owner cannot be operator");
        wallet.setOperatorAuthorization(owner, true);
    }

    // ============ Limits Tests ============

    function test_SetLimits() public {
        uint256 newDailyLimit = 2 ether;
        uint256 newSingleLimit = 1.5 ether;

        vm.prank(owner);
        wallet.setLimits(newDailyLimit, newSingleLimit);

        assertEq(wallet.dailyLimit(), newDailyLimit);
        assertEq(wallet.singleTransactionLimit(), newSingleLimit);
    }

    function test_SetLimits_SingleExceedsDaily() public {
        vm.prank(owner);
        vm.expectRevert("Single limit cannot exceed daily limit");
        wallet.setLimits(1 ether, 2 ether);
    }

    function test_SingleTransactionLimitExceeded() public {
        vm.deal(address(wallet), 10 ether);

        // Try to send more than single transaction limit (5 ether)
        vm.prank(owner);
        vm.expectRevert(TerFiWallet.SingleTransactionLimitExceeded.selector);
        wallet.sendEther(payable(user1), 6 ether);
    }

    function test_DailyLimitExceeded() public {
        vm.deal(address(wallet), 15 ether);

        // Send up to daily limit (10 ether)
        vm.prank(owner);
        wallet.sendEther(payable(user1), 5 ether);

        vm.prank(owner);
        wallet.sendEther(payable(user1), 5 ether);

        // Try to exceed daily limit
        vm.prank(owner);
        vm.expectRevert(TerFiWallet.DailyLimitExceeded.selector);
        wallet.sendEther(payable(user1), 0.1 ether);
    }

    function test_DailyLimitResetNextDay() public {
        vm.deal(address(wallet), 2 ether);

        // Send up to daily limit
        vm.prank(owner);
        wallet.sendEther(payable(user1), 1 ether);

        // Move to next day
        vm.warp(block.timestamp + 86400);

        // Should be able to send again
        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.5 ether);
    }

    // ============ View Functions Tests ============

    function test_GetTodaySpent() public {
        vm.deal(address(wallet), 2 ether);

        assertEq(wallet.getTodaySpent(), 0);

        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.3 ether);

        assertEq(wallet.getTodaySpent(), 0.3 ether);

        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.2 ether);

        assertEq(wallet.getTodaySpent(), 0.5 ether);
    }

    function test_GetRemainingDailyLimit() public {
        vm.deal(address(wallet), 2 ether);

        assertEq(wallet.getRemainingDailyLimit(), 10 ether); // Daily limit is 10 ether

        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.3 ether);

        assertEq(wallet.getRemainingDailyLimit(), 9.7 ether);

        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.7 ether);

        assertEq(wallet.getRemainingDailyLimit(), 9 ether);
    }

    // ============ Pause/Unpause Tests ============

    function test_Pause_Unpause() public {
        vm.deal(address(wallet), 1 ether);

        // Pause wallet
        vm.prank(owner);
        wallet.pause();

        // Try to send while paused
        vm.prank(owner);
        vm.expectRevert(); // Pausable: paused
        wallet.sendEther(payable(user1), 0.5 ether);

        // Unpause wallet
        vm.prank(owner);
        wallet.unpause();

        // Should work after unpause
        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.5 ether);

        assertEq(user1.balance, 0.5 ether);
    }

    function test_OnlyOwnerCanPause() public {
        vm.prank(user1);
        vm.expectRevert(); // Ownable: caller is not the owner
        wallet.pause();
    }

    // ============ Event Tests ============

    function test_WalletInitializedEvent() public {
        TerFiWallet newWallet = new TerFiWallet();

        vm.expectEmit(true, false, false, true);
        emit TerFiWallet.WalletInitialized(
            owner,
            PHONE_NUMBER,
            block.timestamp
        );

        newWallet.initialize(owner, PHONE_NUMBER);
    }

    function test_EtherReceivedEvent() public {
        vm.expectEmit(true, false, false, true);
        emit TerFiWallet.EtherReceived(address(this), 1 ether, block.timestamp);

        vm.deal(address(this), 1 ether);
        (bool success, ) = address(wallet).call{value: 1 ether}("");
        assertTrue(success);
    }

    function test_EtherSentEvent() public {
        vm.deal(address(wallet), 1 ether);

        vm.expectEmit(true, false, false, true);
        emit TerFiWallet.EtherSent(user1, 0.5 ether, block.timestamp);

        vm.prank(owner);
        wallet.sendEther(payable(user1), 0.5 ether);
    }
}
