# Clarinet Repertoire Discovery Engine

## Overview

An intelligent recommendation system for clarinet music that suggests pieces based on skill level, musical preferences, and learning goals. This blockchain-based platform provides access to public domain scores, connects performers with contemporary works, and helps expand musical horizons beyond standard repertoire.

## Purpose

The Clarinet Repertoire Discovery Engine addresses several key challenges in the clarinet community:

- **Discovery Gap**: Clarinetists often rely on a narrow range of standard repertoire, missing out on thousands of quality works
- **Skill Matching**: Finding pieces that match specific technical abilities and learning goals can be time-consuming
- **Contemporary Support**: Connecting performers with living composers and new works
- **Efficient Programming**: Helping teachers assign appropriate pieces and performers build balanced recital programs

## Core Features

### Personalized Music Recommendations
- Analyzes playing history and preferences to recommend pieces matching taste and ability
- Categorizes repertoire by period, style, technical demands, and musical character
- Suggests progressions of pieces building specific technical skills systematically
- Highlights underperformed works by diverse and contemporary composers
- Creates themed recital programs with balanced programming and appropriate pacing

### Score Library and Licensing
- Provides access to 5,000+ public domain clarinet scores in high-quality editions
- Connects to publishers and composers for licensing contemporary works
- Offers rental scores for expensive orchestral parts and chamber music
- Facilitates commission connections between performers and composers
- Maintains database of premiere opportunities for new clarinet compositions

## Smart Contracts

### 1. personalized-music-recommendations.clar
Handles the recommendation engine logic, storing user preferences, tracking performance history, and generating intelligent suggestions based on multiple criteria including technical level, musical style, and learning objectives.

### 2. score-library-and-licensing.clar
Manages the score library, licensing information, publisher connections, and access control for both public domain and contemporary works. Tracks rental agreements and commission opportunities.

## Technical Architecture

This project is built using:
- **Clarity**: Smart contract language for Stacks blockchain
- **Clarinet**: Development environment and testing framework
- **Vitest**: Testing framework for contract validation

## Getting Started

### Prerequisites
- Clarinet installed ([installation guide](https://docs.hiro.so/clarinet/installation))
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd clarinet-repertoire-discovery-engine

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development Workflow

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check all contracts
clarinet check

# Run tests
clarinet test

# Start local development environment
clarinet integrate
```

## Project Structure

```
clarinet-repertoire-discovery-engine/
├── contracts/
│   ├── personalized-music-recommendations.clar
│   └── score-library-and-licensing.clar
├── tests/
│   ├── personalized-music-recommendations.test.ts
│   └── score-library-and-licensing.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Use Cases

### For Students
- Discover pieces at appropriate difficulty levels
- Build progressive learning pathways
- Find repertoire for competitions and auditions

### For Teachers
- Assign pieces matching student abilities
- Create balanced curriculum progressions
- Access diverse repertoire beyond standard methods

### For Professional Performers
- Build thematically cohesive recital programs
- Discover lesser-known quality works
- Connect with composers for commissions and premieres

### For Composers
- Reach performers seeking new repertoire
- List works available for licensing or rental
- Connect with performers for commission opportunities

## Data Privacy

User preferences and performance history are stored on-chain with appropriate privacy considerations. No personal identifying information is required beyond what users choose to share.

## Contributing

This project is part of the Stacks blockchain ecosystem. Contributions that improve recommendation algorithms, expand the repertoire database, or enhance user experience are welcome.

## License

Smart contracts are deployed on the Stacks blockchain. Individual musical scores have their own licensing terms as indicated in the database.

## Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks Blockchain](https://www.stacks.co/)

## Contact

For questions, suggestions, or collaboration opportunities, please open an issue in this repository.

---

*Expanding musical horizons, one recommendation at a time.*
