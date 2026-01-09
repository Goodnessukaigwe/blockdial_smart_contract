# TerFi Smart Contracts - Complete Deployment Guide

## 🚀 Deployment Summary

All TerFi smart contracts have been successfully deployed to **Base Sepolia Testnet** and verified on BaseScan.

### Deployed Contracts Overview

| Contract                         | Address                                      | Status                 |
| -------------------------------- | -------------------------------------------- | ---------------------- |
| **TerFiCore**                    | `0x6ccDf26970eD11585D089F9112318D9d13745722` | ✅ Deployed & Verified |
| **TerFiWalletFactory**           | `'0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A'` | ✅ Deployed & Verified |
| **TerFiWallet (Implementation)** | `0xE8640514ecE6df0574a2f07E5205481D43458b97` | ✅ Deployed & Verified |

---

## 📋 Detailed Deployment Information

### 1. TerFiCore Contract

**Purpose**: Core contract for mapping Nigerian phone numbers to wallet addresses.

| Property             | Value                                                                |
| -------------------- | -------------------------------------------------------------------- |
| **Contract Address** | `0x6ccDf26970eD11585D089F9112318D9d13745722`                         |
| **Transaction Hash** | `0x123340187d7744e4e180e6f0b13b2dcc4ec8dc829d7df5a1a83989d322c8337f` |
| **Block Number**     | 32,553,585                                                           |
| **Deployment Date**  | October 19, 2025                                                     |
| **Gas Used**         | 2,174,606                                                            |
| **Deployment Cost**  | 0.000002174858254296 ETH                                             |
| **Owner**            | `0x731367B21527a41750E39787899e76e444adFf3A`                         |

**BaseScan Links:**

- Contract: https://sepolia.basescan.org/address/0x6ccdf26970ed11585d089f9112318d9d13745722
- Transaction: https://sepolia.basescan.org/tx/0x123340187d7744e4e180e6f0b13b2dcc4ec8dc829d7df5a1a83989d322c8337f

---

### 2. TerFiWalletFactory Contract

**Purpose**: Factory contract for creating and managing user wallets using the clone pattern.

| Property                  | Value                                                                |
| ------------------------- | -------------------------------------------------------------------- |
| **Contract Address**      | `0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A`                         |
| **Transaction Hash**      | `0xa3711356cd6aefb620f158dead87c65fc4a9ae2a9775f46448af13575c374c54` |
| **Block Number**          | 32,617,861                                                           |
| **Deployment Date**       | October 21, 2025                                                     |
| **Gas Used**              | 5,334,147                                                            |
| **Deployment Cost**       | 0.000005334552395172 ETH                                             |
| **Owner**                 | `0x731367B21527a41750E39787899e76e444adFf3A`                         |
| **TerFiCore Reference**   | `0x6ccDf26970eD11585D089F9112318D9d13745722`                         |
| **Wallet Implementation** | `0xE8640514ecE6df0574a2f07E5205481D43458b97`                         |

**BaseScan Links:**

- Contract: https://sepolia.basescan.org/address/0xa06c5bc27b16330da3e731d46b58e3f7fbd09d8a
- Transaction: https://sepolia.basescan.org/tx/0xa3711356cd6aefb620f158dead87c65fc4a9ae2a9775f46448af13575c374c54

---

### 3. TerFiWallet Implementation Contract

**Purpose**: Master implementation contract for user wallets (cloned by factory).

| Property             | Value                                                  |
| -------------------- | ------------------------------------------------------ |
| **Contract Address** | `0xE8640514ecE6df0574a2f07E5205481D43458b97`           |
| **Deployed By**      | TerFiWalletFactory during deployment                   |
| **Deployment Date**  | October 21, 2025                                       |
| **Owner**            | `0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A` (Factory) |

**BaseScan Links:**

- Contract: https://sepolia.basescan.org/address/0xe8640514ece6df0574a2f07e5205481d43458b97

---

## 🏗️ Contract Architecture

```
TerFiCore (0x6ccD...)
    ├─ Maps phone numbers to wallets
    └─ Validates Nigerian phone format

TerFiWalletFactory (0xA06c...)
    ├─ References TerFiCore for phone validation
    ├─ Creates wallet clones from implementation
    ├─ Tracks all created wallets
    └─ Manages wallet lifecycle

TerFiWallet Implementation (0xE864...)
    └─ Master contract cloned for each user wallet
```

---

## 📖 Quick Start Guide

### Creating a Wallet for a Phone Number

```bash
# Using Cast
cast send 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "createWalletForPhone(string)" \
  "+2348123456789" \
  --rpc-url https://sepolia.base.org \
  --private-key $PRIVATE_KEY
```

### Predicting Wallet Address

```bash
# Check what address will be created for a phone number
cast call 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "predictWalletAddress(string)" \
  "+2348123456789" \
  --rpc-url https://sepolia.base.org
```

### Getting Wallet for Phone Number

```bash
# Get existing wallet address
cast call 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "getWalletForPhone(string)" \
  "+2348123456789" \
  --rpc-url https://sepolia.base.org
```

---

## 🔧 TerFiCore Functions

### Core Functions

#### `mapPhoneToWallet(string phoneNumber, address walletAddress)`

Maps a Nigerian phone number to a wallet address.

#### `updateWalletForPhone(string phoneNumber, address newWalletAddress)`

Updates the wallet address for an existing phone number.

#### `updatePhoneForWallet(string oldPhoneNumber, string newPhoneNumber)`

Updates the phone number for an existing wallet.

### View Functions

#### `getWalletForPhone(string phoneNumber) → address`

Returns wallet address for a phone number.

#### `getPhoneForWallet(address walletAddress) → string`

Returns phone number for a wallet address.

#### `isPhoneNumberRegistered(string phoneNumber) → bool`

Checks if phone number is registered.

#### `totalRegisteredUsers() → uint256`

Returns total number of registered users.

---

## 🏭 TerFiWalletFactory Functions

### Core Functions

#### `createWalletForPhone(string phoneNumber) → address`

Creates a new wallet for a phone number. Automatically registers the mapping in TerFiCore.

**Requirements:**

- Phone number must be valid Nigerian format (+234xxxxxxxxxx)
- Phone number must not already have a wallet
- Contract must not be paused

**Returns:** Address of the newly created wallet

**Example:**

```solidity
address newWallet = factory.createWalletForPhone("+2348123456789");
```

---

#### `batchCreateWallets(string[] phoneNumbers) → address[]`

Creates multiple wallets in a single transaction.

**Parameters:**

- `phoneNumbers`: Array of phone numbers in format +234xxxxxxxxxx

**Returns:** Array of created wallet addresses

**Example:**

```solidity
string[] memory phones = ["+2348123456789", "+2348087654321"];
address[] memory wallets = factory.batchCreateWallets(phones);
```

---

### View Functions

#### `getWalletForPhone(string phoneNumber) → address`

Returns the wallet address for a phone number.

#### `predictWalletAddress(string phoneNumber) → address`

Predicts what address will be created for a phone number (before creation).

#### `isWalletCreated(string phoneNumber) → bool`

Checks if a wallet has been created for a phone number.

#### `getAllWallets() → address[]`

Returns array of all created wallet addresses.

#### `totalWalletsCreated() → uint256`

Returns the total count of created wallets.

#### `getWalletImplementation() → address`

Returns the address of the wallet implementation contract.

---

## 💼 TerFiWallet Functions

Each created wallet has these functions:

### Core Functions

#### `execute(address target, uint256 value, bytes calldata data) → bytes`

Executes a transaction from the wallet.

**Requirements:**

- Caller must be wallet owner
- Contract must not be paused

---

#### `withdraw(address token, uint256 amount)`

Withdraws tokens from the wallet.

**Parameters:**

- `token`: Token address (use address(0) for ETH)
- `amount`: Amount to withdraw

---

### View Functions

#### `getBalance() → uint256`

Returns the ETH balance of the wallet.

#### `getTokenBalance(address token) → uint256`

Returns the balance of a specific token.

---

## 🧪 Testing Commands

### Test TerFiCore

```bash
# Check if phone is registered
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 \
  "isPhoneNumberRegistered(string)" \
  "+2348123456789" \
  --rpc-url https://sepolia.base.org

# Get total users
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 \
  "totalRegisteredUsers()(uint256)" \
  --rpc-url https://sepolia.base.org
```

### Test TerFiWalletFactory

```bash
# Get total wallets created
cast call 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "totalWalletsCreated()(uint256)" \
  --rpc-url https://sepolia.base.org

# Check if wallet exists for phone
cast call 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "isWalletCreated(string)" \
  "+2348123456789" \
  --rpc-url https://sepolia.base.org

# Get wallet implementation address
cast call 0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A \
  "getWalletImplementation()(address)" \
  --rpc-url https://sepolia.base.org
```

---

## 🔐 Security Features

### TerFiCore

- ✅ Ownable - Owner-only admin functions
- ✅ ReentrancyGuard - Protection against reentrancy attacks
- ✅ Pausable - Emergency pause functionality
- ✅ Input validation - Strict phone number format validation

### TerFiWalletFactory

- ✅ Ownable - Owner controls factory operations
- ✅ Pausable - Emergency pause for wallet creation
- ✅ Clone pattern - Efficient wallet deployment
- ✅ Automated registration - Integrates with TerFiCore

### TerFiWallet

- ✅ Ownable - Each wallet has a single owner
- ✅ Pausable - Owner can pause wallet operations
- ✅ ReentrancyGuard - Protection against reentrancy
- ✅ Execute pattern - Flexible transaction execution

---

## 📊 Gas Costs

| Operation                | Estimated Gas | Estimated Cost (at 1 gwei) |
| ------------------------ | ------------- | -------------------------- |
| Create wallet            | ~150,000      | ~0.00015 ETH               |
| Map phone to wallet      | ~80,000       | ~0.00008 ETH               |
| Execute transaction      | ~50,000       | ~0.00005 ETH               |
| Batch create (3 wallets) | ~400,000      | ~0.0004 ETH                |

_Note: Actual costs may vary based on network congestion_

---

## 🔗 Integration Examples

### JavaScript/TypeScript (Ethers.js v6)

```typescript
import { ethers } from "ethers";

// Contract addresses
const CORE_ADDRESS = "0x6ccDf26970eD11585D089F9112318D9d13745722";
const FACTORY_ADDRESS = "0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A";

// Setup provider and signer
const provider = new ethers.JsonRpcProvider("https://sepolia.base.org");
const wallet = new ethers.Wallet(PRIVATE_KEY, provider);

// Create wallet for user
async function createUserWallet(phoneNumber: string) {
  const factory = new ethers.Contract(FACTORY_ADDRESS, factoryABI, wallet);

  // Create wallet
  const tx = await factory.createWalletForPhone(phoneNumber);
  const receipt = await tx.wait();

  // Get wallet address from event
  const event = receipt.logs.find(
    (log) => log.topics[0] === ethers.id("WalletCreated(string,address)")
  );

  return { tx: receipt.hash, wallet: event.args[1] };
}

// Check if user has wallet
async function getUserWallet(phoneNumber: string) {
  const factory = new ethers.Contract(FACTORY_ADDRESS, factoryABI, provider);

  const walletAddress = await factory.getWalletForPhone(phoneNumber);

  if (walletAddress === ethers.ZeroAddress) {
    return null;
  }

  return walletAddress;
}
```

### Python (web3.py)

```python
from web3 import Web3

# Setup
w3 = Web3(Web3.HTTPProvider('https://sepolia.base.org'))
FACTORY_ADDRESS = '0xA06c5Bc27b16330DA3e731D46B58e3f7fbd09d8A'

# Create wallet
def create_wallet(phone_number):
    factory = w3.eth.contract(address=FACTORY_ADDRESS, abi=factory_abi)

    tx = factory.functions.createWalletForPhone(phone_number).build_transaction({
        'from': account.address,
        'nonce': w3.eth.get_transaction_count(account.address),
    })

    signed = w3.eth.account.sign_transaction(tx, private_key)
    tx_hash = w3.eth.send_raw_transaction(signed.rawTransaction)
    receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

    return receipt

# Get wallet for phone
def get_wallet(phone_number):
    factory = w3.eth.contract(address=FACTORY_ADDRESS, abi=factory_abi)
    wallet_address = factory.functions.getWalletForPhone(phone_number).call()

    if wallet_address == '0x0000000000000000000000000000000000000000':
        return None

    return wallet_address
```

---

## 📱 USSD Integration Flow

```
User dials USSD code
    ↓
Backend receives USSD request
    ↓
Check if user has wallet (getWalletForPhone)
    ↓
If NO → Create wallet (createWalletForPhone)
    ↓
If YES → Process transaction
    ↓
Execute transaction from user's wallet
    ↓
Return confirmation to user via USSD
```

---

## ⚠️ Important Notes

1. **Testnet Only**: These contracts are deployed on Base Sepolia testnet for testing purposes
2. **Phone Format**: All phone numbers must be in format `+234xxxxxxxxxx` (14 characters)
3. **One-to-One Mapping**: Each phone number can only have one wallet, and each wallet can only have one phone number
4. **Owner Control**: Contract owner has administrative privileges including pause functionality
5. **Gas Costs**: Users will need Base Sepolia ETH to interact with these contracts

---

## 🚀 Next Steps

- [x] Deploy TerFiCore ✅
- [x] Deploy TerFiWalletFactory ✅
- [x] Verify all contracts ✅
- [ ] Test wallet creation with real phone numbers
- [ ] Integrate with backend API
- [ ] Connect USSD gateway
- [ ] Perform security audit
- [ ] Deploy to Base Mainnet (production)

---

## 📄 Additional Resources

- [Main Project README](./README.md)
- [Project Documentation](./KudiPay_Project_Documentation.md)
- [Smart Contract Technical README](./SMART_CONTRACT_README.md)
- [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet)
- [Base Documentation](https://docs.base.org)

---

## 📞 Support

For technical support or questions:

- Review the smart contract code in the `/src` directory
- Check test files in `/test` for usage examples
- Refer to deployment scripts in `/script` for integration patterns

---

**Deployment Completed**: October 21, 2025  
**Network**: Base Sepolia Testnet  
**Status**: ✅ All Contracts Deployed & Verified

---

_⚠️ Security Reminder: This is a testnet deployment. Before mainnet deployment, ensure comprehensive security audits, extensive testing, and proper key management practices are in place._
