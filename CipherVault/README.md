# Cipher Vault 
##  Overview

Cipher Vault is a blockchain-based cryptographic puzzle platform where codebreakers compete to decrypt complex ciphers and unlock STX bounties. Built on Stacks using Clarity smart contracts, this decentralized application combines cryptography, game theory, and cryptocurrency rewards.

##  Core Gameplay

### The Decryption Challenge

1. **Cipher Creation**: A puzzle creator encrypts a challenge with a secret passphrase
2. **Decryption Phase**: Codebreakers submit their decryption attempts
3. **Cipher Locking**: When the timelock expires, no more attempts are accepted
4. **Solution Verification**: Submitted solutions are verified against the master passphrase
5. **Bounty Distribution**: Successful codebreakers claim their earned STX bounties

##  Key Features

- **Decentralized Vault**: Fully on-chain cryptographic puzzle system
- **Codebreaker Profiles**: Track your solving history and achievements
- **Bounty Reserve**: Automated reward distribution for successful decryptions
- **Solve Sequences**: Build legendary streaks of consecutive solves
- **Emergency Controls**: Cryptarch oversight for exceptional situations

## 🏗️ Smart Contract Design

### State Variables
- `next-cipher-id`: Sequential cipher identifier
- `vault-stake`: Required STX to create or attempt ciphers (default: 1 STX)
- `vault-balance`: Total STX held in vault contract

### Data Maps
- **cipher-puzzles**: Complete cipher information and status
- **codebreaker-solutions**: Individual decryption attempts
- **cipher-winners**: Successful codebreakers per cipher
- **codebreaker-profiles**: Lifetime statistics per codebreaker

## 🔑 Primary Functions

### For Puzzle Creators
```clarity
(create-cipher 
  (encrypted-puzzle (string-ascii 200)) 
  (master-passphrase (string-ascii 100)) 
  (timelock-blocks uint))
```
Create a new cryptographic challenge with your encrypted puzzle and secret passphrase.

### For Codebreakers
```clarity
(attempt-decryption 
  (cipher-id uint) 
  (decryption-attempt (string-ascii 100)))
```
Submit your decryption solution to crack the cipher.

```clarity
(claim-bounty (cipher-id uint))
```
Collect your earned bounty after successfully breaking a cipher.

### Cipher Management
```clarity
(lock-cipher (cipher-id uint))
(archive-cipher (cipher-id uint))
(verify-solution (cipher-id uint) (codebreaker principal))
```

## 🛡️ Security Architecture

- Principal-based authentication for all operations
- Block height validated timelock mechanisms
- Duplicate attempt prevention
- Bounty claim verification
- Cryptarch-only emergency functions

## 💰 Economic Model

- **Vault Stake**: 1 STX (configurable by Cryptarch)
- **Bounty Distribution**: 50% of total reserve split among successful breakers
- **Vault Reserve**: Remaining funds for platform operations

## 🚀 Quick Start

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for vault stakes
- Clarity CLI for deployment (optional)

### Deployment
```bash
clarinet contract deploy cipher-vault
```

### Example Usage
```clarity
;; Create your first cipher
(contract-call? .cipher-vault create-cipher 
  "R3Zlcnlib2R5IGxvdmVzIGNyeXB0bw==" 
  "BLOCKCHAIN-2025" 
  u1800)

;; Attempt to break a cipher
(contract-call? .cipher-vault attempt-decryption 
  u1 
  "BLOCKCHAIN-2025")
```

## 📊 Codebreaker Statistics

Track your cryptographic journey:
- **Puzzles Attempted**: Total decryption attempts
- **Puzzles Solved**: Successfully broken ciphers
- **Total Bounties**: Lifetime STX earnings
- **Solve Sequence**: Current consecutive successes
- **Legendary Sequence**: Best historical streak

## 🔍 Query Functions

Access cipher data without transactions:
- `get-cipher-puzzle`: Full cipher details
- `get-cipher-metadata`: Public cipher information
- `get-codebreaker-solution`: Check your submission
- `get-codebreaker-profile`: View your statistics
- `is-cipher-unlocked`: Check if cipher accepts attempts
- `can-claim-bounty`: Verify bounty eligibility

## 🎯 Strategy Guide

1. **Analyze Carefully**: Study the encrypted puzzle for patterns
2. **Time Management**: Submit before the expiration block
3. **Build Sequences**: Consecutive solves increase your reputation
4. **Risk Assessment**: Consider difficulty vs bounty size

## ⚠️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Cryptarch-only function |
| u101 | Cipher not found in vault |
| u102 | Already attempted this cipher |
| u103 | Cipher is locked (expired) |
| u104 | Insufficient credits (STX) |
| u105 | Cipher not locked yet |
| u400-u407 | Validation and system errors |

## 🏆 Leaderboard System

Codebreakers ranked by:
- Total ciphers solved
- Current solve sequence
- Total bounties earned
- Solve success rate
- Legendary sequence achievement

## 🔐 Cipher Types

Popular encryption challenges:
- **Base64 Encoding**: Simple substitution ciphers
- **Caesar Shifts**: Classic rotation ciphers
- **XOR Patterns**: Binary operation puzzles
- **Hash Riddles**: Cryptographic hash challenges
- **Custom Algorithms**: Creator-designed puzzles

## 🛠️ Development Tools

### Testing
```bash
clarinet test
clarinet check
```

### Integration
```typescript
import { CipherVaultContract } from './contracts';

const cipher = await contract.createCipher({
  puzzle: encryptedData,
  passphrase: secretKey,
  timelock: 3000
});
```

## 📝 License

MIT License - Build your own cryptographic platforms!

## 🤝 Contributing

Contributions welcome from the crypto community:
1. Fork the repository
2. Create a feature branch
3. Test with Clarinet
4. Submit pull request

### Contribution Areas
- Additional cipher algorithms
- Enhanced security features
- UI/UX improvements
- Documentation updates

## 🆘 Support

- **GitHub Issues**: Report bugs or request features
- **Discord**: Join the codebreaker community
- **Documentation**: Complete technical reference

## 🗺️ Development Roadmap

### Phase 1 (Current)
- ✅ Core cipher creation and solving
- ✅ Bounty distribution system
- ✅ Codebreaker profile tracking

### Phase 2
- 🔲 Multi-cipher challenges
- 🔲 Team-based decryption
- 🔲 Rare cipher NFTs
- 🔲 Advanced difficulty tiers

### Phase 3
- 🔲 Cross-chain cipher bridges
- 🔲 Competitive ranking system
- 🔲 Cipher marketplace
- 🔲 AI-assisted puzzle generation

## 📚 Learning Resources

### Cryptography Basics
- Caesar ciphers
- Substitution methods
- Modern encryption
- Hash functions
- Digital signatures

### Recommended Reading
- "The Code Book" by Simon Singh
- "Applied Cryptography" by Bruce Schneier
- Clarity smart contract documentation
- Stacks blockchain fundamentals

## 🎨 Cipher Difficulty Levels

- **Novice**: Simple substitution (1-2 STX bounty)
- **Intermediate**: Multi-layer encoding (2-5 STX)
- **Advanced**: Complex algorithms (5-10 STX)
- **Expert**: Custom cryptographic systems (10+ STX)
- **Legendary**: Unsolved historical ciphers (50+ STX)

## 🌐 Community Links

- **Website**: [Coming Soon]
- **Twitter**: [@CipherVault]
- **Discord**: [Join Server]
- **Medium**: [Technical Blog]
- **GitHub**: [Source Code]

## 🔬 Future Integrations

- Zero-knowledge proof challenges
- Homomorphic encryption puzzles
- Quantum-resistant algorithms
- Multi-party computation games
- Blockchain-based escrow for high-value ciphers

---

