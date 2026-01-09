# TerFi Core - Deployment Documentation

## 🚀 Deployment Information

### Network: Base Sepolia Testnet

| Property                | Value                                                                |
| ----------------------- | -------------------------------------------------------------------- |
| **Contract Name**       | TerFiCore                                                            |
| **Contract Address**    | `0x6ccDf26970eD11585D089F9112318D9d13745722`                         |
| **Network**             | Base Sepolia Testnet                                                 |
| **Chain ID**            | 84532                                                                |
| **Transaction Hash**    | `0x123340187d7744e4e180e6f0b13b2dcc4ec8dc829d7df5a1a83989d322c8337f` |
| **Block Number**        | 32553585                                                             |
| **Deployer Address**    | `0x731367B21527a41750E39787899e76e444adFf3A`                         |
| **Deployment Date**     | October 19, 2025                                                     |
| **Gas Used**            | 2,174,606                                                            |
| **Deployment Cost**     | 0.000002174858254296 ETH                                             |
| **Compiler Version**    | 0.8.30                                                               |
| **Verification Status** | ✅ Verified                                                          |

### 🔗 Links

- **BaseScan**: https://sepolia.basescan.org/address/0x6ccdf26970ed11585d089f9112318d9d13745722
- **Source Code**: [View on BaseScan](https://sepolia.basescan.org/address/0x6ccdf26970ed11585d089f9112318d9d13745722#code)

---

## 📋 Contract Overview

**TerFiCore** is the main contract that handles the mapping between Nigerian phone numbers (+234) and Ethereum wallet addresses. This enables users to send and receive crypto payments using their phone numbers instead of complex wallet addresses.

### Key Features

- ✅ Map Nigerian phone numbers to wallet addresses
- ✅ Update phone number or wallet associations
- ✅ Validate Nigerian phone number format (+234xxxxxxxxxx)
- ✅ Owner-controlled emergency pause functionality
- ✅ ReentrancyGuard protection
- ✅ Admin override capabilities for emergency situations

---

## 🔧 Contract Functions

### Core Functions

#### `mapPhoneToWallet(string phoneNumber, address walletAddress)`

Maps a Nigerian phone number to a wallet address.

**Parameters:**

- `phoneNumber`: Phone number in format `+234xxxxxxxxxx` (14 characters)
- `walletAddress`: The Ethereum wallet address to map

**Requirements:**

- Phone number must be valid Nigerian format
- Phone number must not be already registered
- Wallet must not be already registered
- Wallet address cannot be zero address
- Contract must not be paused

**Events Emitted:**

- `PhoneNumberMapped(string phoneNumber, address walletAddress, uint256 timestamp)`

**Example:**

```solidity
mapPhoneToWallet("+2348012345678", "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb9");
```

---

#### `updateWalletForPhone(string phoneNumber, address newWalletAddress)`

Updates the wallet address associated with a phone number.

**Parameters:**

- `phoneNumber`: The registered phone number
- `newWalletAddress`: The new wallet address to associate

**Requirements:**

- Phone number must be registered
- New wallet must not be already registered
- Caller must be contract owner or current wallet owner
- Contract must not be paused

**Events Emitted:**

- `WalletUpdated(string phoneNumber, address oldWallet, address newWallet, uint256 timestamp)`

---

#### `updatePhoneForWallet(string oldPhoneNumber, string newPhoneNumber)`

Updates the phone number associated with a wallet.

**Parameters:**

- `oldPhoneNumber`: The current phone number
- `newPhoneNumber`: The new phone number in format `+234xxxxxxxxxx`

**Requirements:**

- Old phone number must be registered
- New phone number must be valid Nigerian format
- New phone number must not be already registered
- Caller must be contract owner or wallet owner
- Contract must not be paused

**Events Emitted:**

- `PhoneNumberUpdated(string oldPhoneNumber, string newPhoneNumber, address walletAddress, uint256 timestamp)`

---

### View Functions (Read-Only)

#### `getWalletForPhone(string phoneNumber) → address`

Returns the wallet address associated with a phone number.

**Returns:** The associated wallet address, or `0x0000000000000000000000000000000000000000` if not found.

---

#### `getPhoneForWallet(address walletAddress) → string`

Returns the phone number associated with a wallet address.

**Returns:** The associated phone number string, or empty string if not found.

---

#### `isPhoneNumberRegistered(string phoneNumber) → bool`

Checks if a phone number is registered.

**Returns:** `true` if registered, `false` otherwise.

---

#### `isWalletAddressRegistered(address walletAddress) → bool`

Checks if a wallet address is registered.

**Returns:** `true` if registered, `false` otherwise.

---

#### `isValidNigerianPhoneNumber(string phoneNumber) → bool`

Validates if a string is a valid Nigerian phone number format.

**Returns:** `true` if valid format `+234xxxxxxxxxx`, `false` otherwise.

**Validation Rules:**

- Must be exactly 14 characters long
- Must start with `+234`
- Must have 10 digits after `+234`

---

#### `totalRegisteredUsers() → uint256`

Returns the total number of registered users.

**Returns:** Total count of phone-to-wallet mappings.

---

#### `owner() → address`

Returns the contract owner address.

**Returns:** The owner's address (`0x731367B21527a41750E39787899e76e444adFf3A`).

---

#### `paused() → bool`

Returns whether the contract is paused.

**Returns:** `true` if paused, `false` otherwise.

---

### Admin Functions (Owner Only)

#### `pause()`

Pauses all non-view functions in the contract.

**Requirements:**

- Caller must be contract owner

---

#### `unpause()`

Unpauses the contract.

**Requirements:**

- Caller must be contract owner

---

#### `adminUpdateMapping(string phoneNumber, address walletAddress)`

Force updates a mapping (emergency use only).

**Parameters:**

- `phoneNumber`: The phone number
- `walletAddress`: The wallet address

**Requirements:**

- Caller must be contract owner
- Phone number must be valid Nigerian format

**Use Case:** Emergency situations where mappings need to be corrected or migrated.

---

## 📊 State Variables

| Variable               | Type                         | Access | Description                            |
| ---------------------- | ---------------------------- | ------ | -------------------------------------- |
| `phoneToWallet`        | `mapping(string => address)` | Public | Maps phone numbers to wallet addresses |
| `walletToPhone`        | `mapping(address => string)` | Public | Maps wallet addresses to phone numbers |
| `isPhoneRegistered`    | `mapping(string => bool)`    | Public | Tracks registered phone numbers        |
| `isWalletRegistered`   | `mapping(address => bool)`   | Public | Tracks registered wallet addresses     |
| `totalRegisteredUsers` | `uint256`                    | Public | Counter for total registered users     |

---

## 🔔 Events

### `PhoneNumberMapped`

```solidity
event PhoneNumberMapped(
    string indexed phoneNumber,
    address indexed walletAddress,
    uint256 timestamp
);
```

Emitted when a new phone number is mapped to a wallet.

---

### `PhoneNumberUpdated`

```solidity
event PhoneNumberUpdated(
    string indexed oldPhoneNumber,
    string indexed newPhoneNumber,
    address indexed walletAddress,
    uint256 timestamp
);
```

Emitted when a phone number mapping is updated.

---

### `WalletUpdated`

```solidity
event WalletUpdated(
    string indexed phoneNumber,
    address indexed oldWallet,
    address indexed newWallet,
    uint256 timestamp
);
```

Emitted when a wallet mapping is updated.

---

## ⚠️ Custom Errors

| Error                            | Description                                           |
| -------------------------------- | ----------------------------------------------------- |
| `InvalidPhoneNumber()`           | Phone number is not in valid Nigerian format          |
| `PhoneNumberAlreadyRegistered()` | Phone number is already registered to another wallet  |
| `WalletAlreadyRegistered()`      | Wallet address is already registered to another phone |
| `PhoneNumberNotRegistered()`     | Phone number is not found in the system               |
| `WalletNotRegistered()`          | Wallet address is not found in the system             |
| `InvalidWalletAddress()`         | Wallet address is zero address                        |
| `UnauthorizedAccess()`           | Caller is not authorized for this operation           |

---

## 🔐 Security Features

1. **Ownable**: Only the contract owner can perform administrative actions
2. **ReentrancyGuard**: Protection against reentrancy attacks
3. **Pausable**: Emergency pause functionality to stop operations if needed
4. **Input Validation**: Strict validation of phone number format
5. **Access Control**: Authorization checks for sensitive operations

---

## 🧪 Testing on Base Sepolia

### Using Cast (Foundry)

#### Read Operations

```bash
# Get wallet for a phone number
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 "getWalletForPhone(string)" "+2348012345678" --rpc-url https://sepolia.base.org

# Get phone for a wallet
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 "getPhoneForWallet(address)" "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb9" --rpc-url https://sepolia.base.org

# Check if phone is registered
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 "isPhoneNumberRegistered(string)" "+2348012345678" --rpc-url https://sepolia.base.org

# Get total registered users
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 "totalRegisteredUsers()(uint256)" --rpc-url https://sepolia.base.org

# Check if contract is paused
cast call 0x6ccDf26970eD11585D089F9112318D9d13745722 "paused()(bool)" --rpc-url https://sepolia.base.org
```

#### Write Operations

```bash
# Map a phone number to wallet (requires private key)
cast send 0x6ccDf26970eD11585D089F9112318D9d13745722 \
  "mapPhoneToWallet(string,address)" \
  "+2348012345678" \
  "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb9" \
  --rpc-url https://sepolia.base.org \
  --private-key $PRIVATE_KEY

# Update wallet for phone
cast send 0x6ccDf26970eD11585D089F9112318D9d13745722 \
  "updateWalletForPhone(string,address)" \
  "+2348012345678" \
  "0xNewWalletAddress" \
  --rpc-url https://sepolia.base.org \
  --private-key $PRIVATE_KEY
```

### Using Web3.js/Ethers.js

```javascript
const contractAddress = "0x6ccDf26970eD11585D089F9112318D9d13745722";
const rpcUrl = "https://sepolia.base.org";

// Read example
const wallet = await contract.getWalletForPhone("+2348012345678");
console.log("Wallet:", wallet);

// Write example (requires signer)
const tx = await contract.mapPhoneToWallet(
  "+2348012345678",
  "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb9"
);
await tx.wait();
console.log("Transaction:", tx.hash);
```

---

## 📱 Integration Guide

### Backend Integration

```javascript
// Example: Register user's phone number
async function registerUser(phoneNumber, walletAddress) {
  const contract = new ethers.Contract(
    "0x6ccDf26970eD11585D089F9112318D9d13745722",
    abi,
    signer
  );

  // Validate phone number format
  if (!phoneNumber.startsWith("+234") || phoneNumber.length !== 14) {
    throw new Error("Invalid Nigerian phone number format");
  }

  // Check if already registered
  const isRegistered = await contract.isPhoneNumberRegistered(phoneNumber);
  if (isRegistered) {
    throw new Error("Phone number already registered");
  }

  // Register
  const tx = await contract.mapPhoneToWallet(phoneNumber, walletAddress);
  await tx.wait();

  return tx.hash;
}
```

### USSD Integration

```javascript
// Example: Lookup wallet by phone number for USSD transaction
async function getWalletForUSSD(phoneNumber) {
  const contract = new ethers.Contract(
    "0x6ccDf26970eD11585D089F9112318D9d13745722",
    abi,
    provider
  );

  const wallet = await contract.getWalletForPhone(phoneNumber);

  if (wallet === "0x0000000000000000000000000000000000000000") {
    return null; // Not registered
  }

  return wallet;
}
```

---

## 🔄 Next Steps

1. ✅ **Contract Deployed & Verified**
2. 🔲 **Deploy TerFiWalletFactory** (for wallet creation)
3. 🔲 **Set up Backend API** for USSD integration
4. 🔲 **Connect USSD Gateway** for phone interactions
5. 🔲 **Test phone number mapping** with real users
6. 🔲 **Deploy to Base Mainnet** (production)

---

## 📞 Support & Contact

For issues or questions about this deployment:

- Check the [Main README](./README.md)
- Review the [Project Documentation](./KudiPay_Project_Documentation.md)
- View [Smart Contract README](./SMART_CONTRACT_README.md)

---

## 📄 License

MIT License - See LICENSE file for details

---

**⚠️ Important Security Note:**

This contract is deployed on a testnet. Before deploying to mainnet:

1. Complete a full security audit
2. Conduct thorough testing with real users
3. Implement additional safeguards as needed
4. Have emergency response procedures in place
5. Never expose private keys or sensitive credentials

---

_Last Updated: October 19, 2025_
