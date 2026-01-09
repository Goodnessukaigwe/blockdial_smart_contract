# Ter-fi Project Documentation

## PROJECT VISION

### Mission

Our mission is to make international money transfers seamless and affordable for everyone in Africa, regardless of whether they own a smartphone or a bank account. By using blockchain technology, we want to break the barriers that stop millions from receiving money quickly and safely.

### Problem

Today, millions of Africans with only basic phones are excluded from the benefits of crypto and digital finance. Traditional remittance services charge very high fees (8–15%), take days to deliver funds, and often require bank accounts or smartphones that many people do not have. This makes it difficult for families to receive timely support from loved ones abroad.

### Solution

Ter-fi solves this by creating a hybrid USSD–blockchain system on the Base network. Every phone number is mapped to a blockchain wallet using account abstraction, meaning anyone can receive money directly just by having a phone number. A user abroad can send funds from their crypto wallet or app to a phone number in Africa, and the recipient will instantly receive the local currency equivalent through USSD. This system combines the power of blockchain with the simplicity of USSD, allowing even non-smartphone users such as market traders or farmers to access fast, affordable, and reliable remittances.

## TARGET MARKET

### Primary Users

#### Recipients (Africa)

Users who need to receive money from abroad:

- Market traders, small business owners, rural families
- Currently underserved by existing crypto solutions
- Rely on expensive Western Union, MoneyGram services

#### Senders (Global)

African diaspora and international crypto users:

- Africans living abroad sending to their family members at home
- Crypto-native users seeking cheaper, faster transfer methods
- Businesses making international payments to Africa

### Geographic Focus (Phase 1)

- Nigeria
- Kenya
- Ghana

## HOW IT WORKS

### For Recipients (Feature Phone or non-smartphone users)

1. Dial *123*1# to register phone number
2. System creates Account Abstraction wallet on Base blockchain
3. Phone number permanently mapped to wallet address
4. Receive SMS when money arrives
5. Dial \*123# to check balance (shown in local currency)
6. Withdraw to bank account or mobile money instantly

### For Senders (Smartphone/Web Users)

1. Download mobile app or use web platform
2. Enter recipient's phone number (no wallet addresses needed)
3. Send crypto (USDT, ETH, etc.) or buy with fiat
4. System routes funds to mapped wallet automatically
5. Recipient gets converted local currency immediately

### Behind the Scenes

1. Phone number → Account Abstraction wallet mapping (immutable)
2. Smart contracts handle custody and transfers on Base
3. FX engine converts crypto to local currency at competitive rates
4. Payout rails deliver funds via banks/mobile money
5. Gas fees abstracted away for seamless UX

## KEY INNOVATIONS

### 1. Account Abstraction Integration

- First-of-its-kind: Using Base's Account Abstraction for feature phone users
- Gas-free experience: Recipients never pay or understand blockchain fees
- Phone-as-identity: Each number becomes a permanent blockchain address
- Programmable wallets: Built-in spending limits, recovery, and security features

### 2. Dual-Interface System

- USSD Gateway: Works on any phone, no internet required
- Mobile/Web App: Full crypto wallet functionality for tech-savvy users
- Seamless bridging: Both interfaces access the same underlying wallet system

### 3. Automatic Fiat Conversion

- Real-time FX: Competitive crypto-to-local currency rates
- Multiple payout options: Banks, mobile money, cash agents
- Revenue model: Sustainable through FX spread and service fees

## COMPETITIVE ADVANTAGE

### vs. Traditional Remittances (Western Union, MoneyGram)

- Lower fees: 2-3% vs 8-15%
- Faster: Instant vs 3-7 days
- 24/7 availability: No business hour restrictions
- Better FX rates: Real-time crypto market rates

### vs. Existing Crypto Solutions (Machankura, Dial Crypto)

- Account Abstraction: Gas-free, user-friendly experience
- Fiat integration: Automatic conversion and payout
- Phone mapping: Permanent, immutable address system
- Base ecosystem: Lower fees, better infrastructure

### vs. Mobile Money (M-Pesa, MTN Money)

- International reach: Global senders can participate
- Crypto rails: Access to global liquidity
- No intermediaries: Direct peer-to-peer transfers
- Cross-border: Works across countries and currencies

## BUSINESS MODEL

### Revenue Streams

1. FX Conversion Spread: 2-5% margin on crypto-to-fiat conversion
2. Transaction Fees: 0.5-1% per transfer
3. Withdrawal Fees: $0.50-2.00 per payout
4. Enterprise API: $50-500/month for business integrations
5. White Label Solutions: Custom pricing for partners

## TECHNOLOGY FOUNDATION

### Blockchain Infrastructure

- Base Network: Low-cost, fast, EVM-compatible L2
- Account Abstraction: Gas-free, programmable wallets
- Smart Contracts: Phone mapping, custody, transfer logic
- Multi-sig security: Protected fund management

### Development Stack

- Mobile: React Native (iOS/Android)
- Web: Next.js + React
- Backend: Node.js + PostgreSQL + Redis
- USSD: Africa's Talking, Twilio integration
- Payments: Flutterwave, Paystack, mobile money APIs

### Security & Compliance

- Multi-layer security: Smart contract audits, PIN protection, 2FA
- Regulatory compliance: KYC/AML for large transactions
- Data protection: GDPR and local privacy law compliance
- Fund protection: Insurance and emergency mechanisms

## MVP DEVELOPMENT FLOWCHART

```
Start
  |
  v
Requirement Gathering
  - Define MVP scope: USSD send/receive, Wallet linking, Currency conversion
  |
  v
Architecture & Stack Decision
  - Smart contract (Base chain, Solidity)
  - Backend service (Node.js + PostgreSQL)
  - USSD integration (Africa's Talking or MTN APIs)
  - Mobile app (React Native for demo)
  |
  v
Smart Contract Development
  - Map phone number ↔ wallet address
  - Allow deposits & withdrawals
  - Basic event logging
  |
  v
Backend Development
  - API for USSD (send/receive requests)
  - API for app (smartphone users)
  - WalletService (convert phone ↔ wallet address)
  - Rate service (FX margin for Naira payouts)
  |
  v
Database Setup
  - Users table (phone, wallet, balance)
  - Transactions table (from, to, amount, status)
  |
  v
USSD Integration
  - Build USSD menu (send, withdraw, check balance)
  - Connect to backend APIs
  |
  v
Mobile App (Lite Wallet)
  - Send to wallet or phone number
  - Show transactions
  |
  v
Testing
  - End-to-end: USSD → backend → smart contract → wallet → payout
  - Simulate sending from abroad to Nigeria
  |
  v
Demo Ready
  - Deploy smart contract to Base testnet
  - Deploy backend (Render/Heroku)
  - USSD sandbox live
  - App test build (Expo)
  |
  v
End
```

## MVP CORE FEATURES

### What to Build (Core Features Only)

- Phone number registration → Account Abstraction wallet creation
- Basic USSD interface (\*123#)
- Simple React Native app for sending
- Smart contract for phone→wallet mapping
- Demo fiat conversion (mock/testnet only)

### What to Skip (Post-Hackathon)

- Real fiat payout integration
- KYC/AML compliance
- Multiple countries
- Advanced security features
- Production infrastructure

## COMPETITIVE LANDSCAPE

| Project          | What they do (similar parts)                                                                                                                                                                                                          | What they don't do (gaps vs Ter-fi vision)                                                                                                                                                                                                                                                          |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Machankura**   | Combines USSD technology + Bitcoin's Lightning Network; feature-phone users can send/receive Bitcoin via dialing a USSD shortcode. Also allows use of personalized Lightning addresses to simplify long addresses for feature phones. | Works mostly for Bitcoin/Lightning. Not sure about fiat payout conversion or mapping to phone number → wallet in a custody-model you entirely control. Also, "auto conversion to local currency / automatic payout to bank/mobile money" may be partial or missing.                                 |
| **Dial Crypto**  | Has a USSD-wallet + web app; you can send crypto (BTC, ETH) between phone numbers; look up balance via USSD; withdraw to external wallet addresses.                                                                                   | From what's published, probably still in alpha / test stage. Might not have full fiat conversion or fiat payout infrastructure. Possibly fewer countries.                                                                                                                                           |
| **BoundlessPay** | They allow people to accept payments in crypto via phone number or email address, so mapping of identity (phone/email) to wallet is part of their system.                                                                             | Not necessarily USSD based or focused on feature-phones; not clear if they automatically convert and pay out in local currencies via USSD.                                                                                                                                                          |
| **VugaPay**      | Works in USSD, app, web; allows transfers between mobile money, payment systems, Bitcoin; uses phone number / username to find recipients.                                                                                            | Does not seem to tie every phone number to a permanent blockchain wallet address (so that senders abroad can just use the phone number and you hold the wallet mapping). It seems more like cross-platform payment service rather than crypto remittances with crypto rails + automatic conversion. |
| **Mazzuma**      | Ghana-based; uses blockchain & AI to facilitate payments.                                                                                                                                                                             | May be more focused on local transactions, merchant payments, less on large remittances, USSD + non-internet users, etc. Might not have the exact flow (phone number mapping to wallet + auto conversion) you want.                                                                                 |
| **Stax**         | Uses USSD heavily, allows people to send/request money, do transactions via USSD even if offline; consolidates USSD workflows. They also plan to add or integrate crypto/USDC wallets.                                                | As of publicly known, it seems not yet fully doing international crypto remittance + fiat conversion + phone-wallet mapping for non-smartphone users. More bank/USSD/mobile money focused.                                                                                                          |
