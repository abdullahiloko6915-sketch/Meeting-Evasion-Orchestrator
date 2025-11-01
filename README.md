# Meeting Evasion Orchestrator

A decentralized smart contract system built on the Stacks blockchain using Clarity that helps users gracefully manage calendar conflicts and generate professional meeting declines.

## Overview

The Meeting Evasion Orchestrator is a blockchain-based solution that automates the creation of believable calendar conflicts and generates polite, professional decline messages. This system ensures transparency and immutability in meeting management while maintaining professional etiquette.

## Features

### Calendar Clash Synthesizer
- Generates realistic overlapping calendar events
- Creates believable event titles with customizable categories
- Tracks event conflicts on-chain for transparency
- Supports multiple conflict types (client meetings, team standups, doctor appointments, etc.)

### Polite Regret Compiler
- Assembles kind and professional decline messages
- Adjustable sincerity levels (1-10 scale)
- Multiple tone templates (formal, casual, apologetic, brief)
- Maintains a history of decline reasons for consistency

## Smart Contracts

### 1. calendar-clash-synthesizer.clar
Handles the generation and management of calendar conflicts with the following capabilities:
- Create new calendar events with timestamps and descriptions
- Validate event overlaps and conflicts
- Store event metadata on-chain
- Query events by time range or user

### 2. polite-regret-compiler.clar
Manages the generation of professional decline messages:
- Template-based message generation
- Sincerity level adjustments
- Decline reason categorization
- Message history tracking

## Architecture

The system uses two independent smart contracts that work together to provide a complete meeting evasion solution:

```
Meeting-Evasion-Orchestrator
├── calendar-clash-synthesizer → Generates conflicts
└── polite-regret-compiler → Generates declines
```

## Technical Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js (v14 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Meeting-Evasion-Orchestrator
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### Creating a Calendar Conflict

```clarity
(contract-call? .calendar-clash-synthesizer create-event
  u1234567890  ;; event timestamp
  "Client Strategy Session"
  u3600  ;; duration in seconds
)
```

### Generating a Decline Message

```clarity
(contract-call? .polite-regret-compiler generate-decline
  "meeting-conflict"
  u8  ;; sincerity level (1-10)
  "formal"
)
```

## Contract Functions

### calendar-clash-synthesizer
- `create-event`: Add a new calendar event
- `check-conflict`: Verify if time slot has conflicts
- `get-event`: Retrieve event details
- `get-events-in-range`: Query events within a time range

### polite-regret-compiler
- `generate-decline`: Create a decline message
- `set-sincerity-level`: Adjust message tone
- `get-decline-history`: View past decline messages
- `get-template`: Retrieve decline message template

## Development

### Project Structure
```
Meeting-Evasion-Orchestrator/
├── contracts/
│   ├── calendar-clash-synthesizer.clar
│   └── polite-regret-compiler.clar
├── tests/
│   ├── calendar-clash-synthesizer_test.ts
│   └── polite-regret-compiler_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --testnet
```

## Security Considerations

- All event data is stored on-chain and publicly visible
- Contract calls require proper authentication
- No cross-contract dependencies to minimize attack surface
- Input validation on all public functions

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License - feel free to use this project for any purpose.

## Disclaimer

This project is for educational and entertainment purposes. Always be honest and professional in your actual meeting management and communication.

## Contact

For questions or support, please open an issue on GitHub.

---

Built with ❤️ using Clarity and Stacks blockchain
