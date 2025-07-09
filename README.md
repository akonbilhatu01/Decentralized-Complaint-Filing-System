# 🏛️ Decentralized Complaint Filing System

A blockchain-based anonymous complaint filing system that empowers citizens to report issues with public services while maintaining privacy and enabling community-driven escalation through DAO governance.

## 🎯 Features

- **🔒 Anonymous Complaints**: File complaints without revealing your identity
- **📊 Service Categories**: Organized complaint tracking across multiple public services
- **🗳️ Community Voting**: Democratic escalation through community support
- **⚖️ DAO Governance**: Decentralized autonomous organization for complaint resolution
- **📈 Transparency**: Public tracking of complaint status and resolution
- **🔐 Blockchain Security**: Immutable complaint records on Stacks blockchain

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/akonbilhatu01/Decentralized-Complaint-Filing-System.git
cd Decentralized-Complaint-Filing-System
```

2. Initialize service categories:
```bash
clarinet console
```

```clarity
(contract-call? .Decentralized-Complaint-Filing-System initialize-categories)
```

## 📋 Usage Guide

### 🔥 Filing a Complaint

Citizens can file anonymous complaints against public services:

```clarity
(contract-call? .Decentralized-Complaint-Filing-System file-complaint
  "healthcare"                    ;; service-type
  "Long waiting times at clinic"  ;; description
  "Downtown Health Center"        ;; location
  u3                             ;; severity (1-5)
  0x1234567890abcdef...          ;; anonymous-seed
)
```

**Available Service Categories:**
- 🏥 `healthcare`
- 🎓 `education`
- 🚌 `transportation`
- ⚡ `utilities`
- 🧹 `sanitation`
- 👮 `law-enforcement`

### 🗳️ Voting for Escalation

Community members can vote to escalate complaints to DAO review:

```clarity
(contract-call? .Decentralized-Complaint-Filing-System vote-for-escalation u1)
```

### 🤝 Joining the DAO

Become a DAO member to participate in complaint resolution:

```clarity
(contract-call? .Decentralized-Complaint-Filing-System join-dao)
```

### ✅ Resolving Complaints

DAO members can mark complaints as resolved:

```clarity
(contract-call? .Decentralized-Complaint-Filing-System resolve-complaint u1)
```

## 🔍 Query Functions

### Get Complaint Details
```clarity
(contract-call? .Decentralized-Complaint-Filing-System get-complaint u1)
```

### Check Total Complaints
```clarity
(contract-call? .Decentralized-Complaint-Filing-System get-complaint-count)
```

### View Category Statistics
```clarity
(contract-call? .Decentralized-Complaint-Filing-System get-category-stats "healthcare")
```

### Check DAO Membership
```clarity
(contract-call? .Decentralized-Complaint-Filing-System is-dao-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🏗️ Contract Architecture

### 📊 Data Structures

- **Complaints Map**: Stores complaint details with anonymous IDs
- **Voting Map**: Tracks community votes for escalation
- **DAO Members Map**: Manages governance participants
- **Service Categories Map**: Maintains complaint statistics by service type

### 🔄 Complaint Lifecycle

1. **Filed** 📝 → Initial complaint submission
2. **Under Review** 🔍 → Community voting phase
3. **Escalated** ⬆️ → DAO review required
4. **Resolved** ✅ → Issue addressed

## ⚙️ Configuration

### DAO Threshold
Minimum votes required for escalation (default: 5)

```clarity
(contract-call? .Decentralized-Complaint-Filing-System update-dao-threshold u10)
```

### Escalation Period
Block height period for escalation (default: 1008 blocks)

```clarity
(contract-call? .Decentralized-Complaint-Filing-System update-escalation-period u2016)
```

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

## 🔒 Security Features

- **Anonymous Identity**: Hash-based anonymous IDs protect user privacy
- **Immutable Records**: Blockchain ensures complaint history cannot be altered
- **Decentralized Governance**: No single point of failure in resolution process
- **Transparent Voting**: All escalation votes are publicly auditable

## 📈 Monitoring & Analytics

Track system health and complaint trends:

- Total complaints filed
- Category-wise complaint distribution
- DAO participation metrics
- Resolution success rates

## 🛠️ Development

### Smart Contract Structure
- **Public Functions**: User-facing operations
- **Private Functions**: Internal contract logic
- **Read-Only Functions**: Data queries without state changes
- **Constants**: Error codes and configuration

### Error Codes
- `u100`: Owner-only operation
- `u101`: Complaint not found
- `u102`: Already voted
- `u103`: Invalid status
- `u104`: Unauthorized access
- `u105`: Escalation failed

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌟 Acknowledgments

Built with ❤️ for transparent governance and citizen empowerment using the Stacks blockchain ecosystem.

---

*Empowering citizens through decentralized complaint management* 🚀
