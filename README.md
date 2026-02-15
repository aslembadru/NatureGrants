# NatureGrants

A decentralized ecological subsidy allocation protocol for nature-focused initiative financing with multi-stage proposal review, impact measurement oracles, and transparent fund disbursement mechanics.

## Overview

NatureGrants is a Clarity smart contract deployed on the Stacks blockchain that enables transparent and accountable funding for nature conservation projects. The protocol implements a comprehensive governance system with role-based access control, milestone-based fund disbursement, and verifiable impact measurement through authorized oracles.

## Features

### Multi-Stage Proposal Review System
- Six-stage proposal lifecycle: Submitted, Under Review, Approved, Rejected, Active, and Completed
- Democratic voting mechanism with configurable thresholds (default: 60% approval required)
- Minimum reviewer quorum (3 reviewers) ensures thorough evaluation
- Time-bound review periods with automatic deadline enforcement
- Reputation tracking for reviewers based on participation

### Decentralized Fund Management
- Open contribution mechanism allowing anyone to fund the grant pool
- Real-time tracking of total funds, disbursed amounts, and available balance
- Protection against over-allocation and insufficient fund scenarios
- Transparent on-chain record of all contributions and disbursements
- Automatic STX transfer handling through the contract

### Milestone-Based Disbursement
- Phased funding model for risk mitigation and accountability
- Proposers create multiple milestones for approved proposals
- Oracle verification required before any fund release
- Automatic fund transfer upon successful milestone completion
- Granular tracking of disbursed amounts per proposal

### Impact Measurement Oracles
- Authorized oracle network for independent impact verification
- Standardized impact scoring system (0-100 scale)
- On-chain storage of impact measurements with supporting data
- Oracle reputation tracking based on measurement submissions
- Verifiable audit trail for all impact assessments

### Role-Based Access Control
- **Contract Owner**: Registers and manages reviewers and oracles
- **Reviewers**: Vote on proposals, build reputation through participation
- **Oracles**: Verify milestone completion and submit impact measurements
- **Proposers**: Submit grant proposals and manage project milestones
- **Contributors**: Fund the grant pool to support conservation initiatives

### Comprehensive Data Tracking
- Detailed proposal metadata including category classification
- Vote records with timestamp tracking
- Milestone descriptions and completion status
- Impact measurement data with oracle attribution
- Contribution history for all participants

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest

### Contract Architecture
- **Contract Name**: NatureGrants
- **Version**: 1.0.0
- **File**: `contracts/NatureGrants.clar`

### Key Constants
- **Approval Threshold**: 60% of votes required for proposal approval
- **Minimum Reviewers**: 3 reviewers required to finalize a proposal
- **Impact Score Range**: 0-100 scale for standardized measurements

### Data Structures

#### Proposals
```clarity
{
  proposer: principal,
  title: string-ascii (100 chars),
  description: string-utf8 (500 chars),
  requested-amount: uint,
  disbursed-amount: uint,
  stage: uint,
  votes-for: uint,
  votes-against: uint,
  created-at: uint,
  review-deadline: uint,
  category: string-ascii (50 chars),
  impact-score: uint
}
```

#### Milestones
```clarity
{
  proposal-id: uint,
  description: string-utf8 (300 chars),
  amount: uint,
  is-completed: bool,
  completed-at: uint,
  verified-by: optional principal
}
```

#### Reviewers
```clarity
{
  is-active: bool,
  reviews-completed: uint,
  reputation-score: uint
}
```

#### Oracles
```clarity
{
  is-active: bool,
  measurements-submitted: uint,
  accuracy-score: uint
}
```

## Installation

### Prerequisites
- Node.js (v14 or higher)
- Clarinet CLI tool
- Stacks wallet for deployment

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd NatureGrants
```

2. Navigate to the contract directory:
```bash
cd NatureGrants_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

6. Run tests with coverage:
```bash
npm run test:report
```

7. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Contributing Funds to the Grant Pool

```clarity
(contract-call? .NatureGrants contribute-funds u1000000)
```

### Submitting a Grant Proposal

```clarity
(contract-call? .NatureGrants submit-proposal
  "Reforestation Project in Amazon"
  "Restore 100 hectares of degraded rainforest with native species"
  u5000000
  "Reforestation"
  u144  ;; review period in blocks (~1 day)
)
```

### Voting on a Proposal (Reviewer)

```clarity
(contract-call? .NatureGrants vote-on-proposal u1 true)
```

### Finalizing a Proposal After Review Period

```clarity
(contract-call? .NatureGrants finalize-proposal u1)
```

### Creating a Milestone for Approved Proposal

```clarity
(contract-call? .NatureGrants create-milestone
  u1
  "Plant 10,000 native tree seedlings in designated area"
  u1000000
)
```

### Verifying Milestone Completion (Oracle)

```clarity
(contract-call? .NatureGrants verify-milestone u1)
```

### Disbursing Funds for Completed Milestone

```clarity
(contract-call? .NatureGrants disburse-milestone-funds u1)
```

### Submitting Impact Measurement (Oracle)

```clarity
(contract-call? .NatureGrants submit-impact-measurement
  u1
  u85  ;; impact score 0-100
  "Carbon sequestration: 250 tons CO2/year. Biodiversity index increased by 40%"
)
```

### Querying Proposal Information

```clarity
(contract-call? .NatureGrants get-proposal u1)
```

### Checking Available Funds

```clarity
(contract-call? .NatureGrants get-available-funds)
```

### Calculating Approval Rate

```clarity
(contract-call? .NatureGrants get-approval-rate u1)
```

## Contract Functions Documentation

### Public Functions

#### Fund Management

**`contribute-funds`**
- **Parameters**: `amount: uint`
- **Returns**: `(response uint uint)`
- **Description**: Contributes STX to the grant pool
- **Access**: Public
- **Validations**: Amount must be greater than zero

**`disburse-milestone-funds`**
- **Parameters**: `milestone-id: uint`
- **Returns**: `(response uint uint)`
- **Description**: Transfers funds for a completed and verified milestone
- **Access**: Public
- **Validations**: Milestone must be completed, sufficient funds must be available

#### Proposal Management

**`submit-proposal`**
- **Parameters**:
  - `title: string-ascii (100)`
  - `description: string-utf8 (500)`
  - `requested-amount: uint`
  - `category: string-ascii (50)`
  - `review-period: uint`
- **Returns**: `(response uint uint)`
- **Description**: Submits a new grant proposal for review
- **Access**: Public
- **Validations**: Amount must be positive and not exceed available funds

**`complete-proposal`**
- **Parameters**: `proposal-id: uint`
- **Returns**: `(response bool uint)`
- **Description**: Marks a proposal as completed
- **Access**: Proposer only
- **Validations**: Proposal must be in ACTIVE stage

#### Reviewer Functions

**`register-reviewer`**
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Description**: Self-registration as a reviewer
- **Access**: Contract owner only
- **Note**: Initializes with reputation score of 100

**`add-reviewer`**
- **Parameters**: `reviewer: principal`
- **Returns**: `(response bool uint)`
- **Description**: Adds a new reviewer to the system
- **Access**: Contract owner only

**`vote-on-proposal`**
- **Parameters**:
  - `proposal-id: uint`
  - `vote-for: bool`
- **Returns**: `(response bool uint)`
- **Description**: Casts a vote on a proposal during review period
- **Access**: Active reviewers only
- **Validations**: No duplicate voting, within deadline, proposal in SUBMITTED stage

**`finalize-proposal`**
- **Parameters**: `proposal-id: uint`
- **Returns**: `(response bool uint)`
- **Description**: Finalizes proposal review and determines approval/rejection
- **Access**: Public (after deadline)
- **Validations**: Review deadline passed, minimum reviewers met, proposal in UNDER_REVIEW stage

#### Milestone Functions

**`create-milestone`**
- **Parameters**:
  - `proposal-id: uint`
  - `description: string-utf8 (300)`
  - `amount: uint`
- **Returns**: `(response uint uint)`
- **Description**: Creates a new milestone for an approved proposal
- **Access**: Proposer only
- **Validations**: Proposal must be APPROVED, amount must be positive

**`verify-milestone`**
- **Parameters**: `milestone-id: uint`
- **Returns**: `(response bool uint)`
- **Description**: Verifies completion of a milestone
- **Access**: Active oracles only
- **Validations**: Milestone must not already be completed

#### Oracle Functions

**`register-oracle`**
- **Parameters**: `oracle: principal`
- **Returns**: `(response bool uint)`
- **Description**: Registers a new impact measurement oracle
- **Access**: Contract owner only
- **Note**: Initializes with accuracy score of 100

**`submit-impact-measurement`**
- **Parameters**:
  - `proposal-id: uint`
  - `measurement-score: uint`
  - `measurement-data: string-utf8 (500)`
- **Returns**: `(response bool uint)`
- **Description**: Submits impact measurement data for a proposal
- **Access**: Active oracles only
- **Validations**: Score must be 0-100, proposal must be ACTIVE or COMPLETED

### Read-Only Functions

**`get-proposal`**
- **Parameters**: `proposal-id: uint`
- **Returns**: Proposal data or none
- **Description**: Retrieves complete proposal information

**`get-reviewer`**
- **Parameters**: `reviewer: principal`
- **Returns**: Reviewer data or none
- **Description**: Retrieves reviewer information and statistics

**`get-vote`**
- **Parameters**: `proposal-id: uint`, `voter: principal`
- **Returns**: Vote record or none
- **Description**: Retrieves voting record for specific proposal and voter

**`get-oracle`**
- **Parameters**: `oracle: principal`
- **Returns**: Oracle data or none
- **Description**: Retrieves oracle information and statistics

**`get-milestone`**
- **Parameters**: `milestone-id: uint`
- **Returns**: Milestone data or none
- **Description**: Retrieves milestone details and completion status

**`get-impact-measurement`**
- **Parameters**: `proposal-id: uint`, `oracle: principal`
- **Returns**: Impact measurement data or none
- **Description**: Retrieves impact measurement submitted by specific oracle

**`get-contribution`**
- **Parameters**: `contributor: principal`
- **Returns**: Contribution data or none
- **Description**: Retrieves total contribution amount for a contributor

**`get-total-funds`**
- **Returns**: `(response uint uint)`
- **Description**: Returns total funds in the grant pool

**`get-total-disbursed`**
- **Returns**: `(response uint uint)`
- **Description**: Returns total amount disbursed to projects

**`get-available-funds`**
- **Returns**: `(response uint uint)`
- **Description**: Returns available funds (total minus disbursed)

**`get-proposal-count`**
- **Returns**: `(response uint uint)`
- **Description**: Returns total number of proposals submitted

**`get-milestone-count`**
- **Returns**: `(response uint uint)`
- **Description**: Returns total number of milestones created

**`get-approval-rate`**
- **Parameters**: `proposal-id: uint`
- **Returns**: `(response uint uint)`
- **Description**: Calculates approval percentage for a proposal

**`is-authorized-reviewer`**
- **Parameters**: `reviewer: principal`
- **Returns**: `(response bool uint)`
- **Description**: Checks if principal is an active reviewer

**`is-authorized-oracle`**
- **Parameters**: `oracle: principal`
- **Returns**: `(response bool uint)`
- **Description**: Checks if principal is an active oracle

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract
```

3. Initialize reviewers and oracles:
```clarity
(contract-call? .NatureGrants add-reviewer 'ST1REVIEWER1...)
(contract-call? .NatureGrants register-oracle 'ST1ORACLE1...)
```

### Testnet Deployment

1. Configure your testnet deployment settings in `Clarinet.toml`:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Audit the contract thoroughly before mainnet deployment
2. Configure mainnet settings in deployment plan
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract on Stacks Explorer
5. Initialize critical roles (reviewers and oracles)

### Post-Deployment Setup

1. **Register Initial Reviewers**: Add trusted reviewers to bootstrap the system
2. **Register Oracles**: Add verified impact measurement oracles
3. **Initial Funding**: Seed the grant pool with initial funds
4. **Test Workflow**: Submit a test proposal through complete lifecycle
5. **Documentation**: Publish contract address and interface documentation

## Workflow Example

### Complete Grant Lifecycle

1. **System Initialization**
   - Contract owner deploys NatureGrants contract
   - Owner registers 5 trusted reviewers
   - Owner registers 3 impact measurement oracles

2. **Pool Funding**
   - Community members contribute 10,000,000 microSTX to grant pool
   - Conservation organizations contribute additional 5,000,000 microSTX

3. **Proposal Submission**
   - Environmental NGO submits reforestation proposal
   - Requests 3,000,000 microSTX for 50-hectare project
   - Sets 144-block review period (approximately 1 day)

4. **Review Process**
   - Five reviewers evaluate proposal independently
   - Four vote in favor, one votes against
   - Approval rate: 80% (exceeds 60% threshold)

5. **Proposal Finalization**
   - After review deadline, anyone can finalize the proposal
   - System calculates 80% approval rate
   - Proposal automatically moves to APPROVED stage

6. **Milestone Creation**
   - Proposer creates three milestones:
     - Milestone 1: Site preparation (1,000,000 microSTX)
     - Milestone 2: Planting phase (1,500,000 microSTX)
     - Milestone 3: Monitoring setup (500,000 microSTX)

7. **Milestone Execution**
   - Project completes site preparation
   - Oracle verifies completion through field visit
   - Oracle calls verify-milestone function
   - Funds automatically disbursed to proposer

8. **Impact Measurement**
   - After 6 months, oracle measures initial impact
   - Submits impact score of 75/100
   - Includes data: "Tree survival rate: 85%, Carbon sequestration: 50 tons/year"

9. **Project Completion**
   - All three milestones completed and verified
   - Full 3,000,000 microSTX disbursed
   - Proposer marks proposal as COMPLETED
   - Final impact assessment recorded on-chain

10. **Ongoing Monitoring**
    - Oracles continue submitting annual impact measurements
    - Community can verify project success through on-chain data
    - Reputation scores updated for reviewers and oracles

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions for operation |
| u101 | ERR-PROPOSAL-NOT-FOUND | Specified proposal ID does not exist |
| u102 | ERR-INVALID-STAGE | Operation not valid for current proposal stage |
| u103 | ERR-INSUFFICIENT-FUNDS | Grant pool lacks sufficient funds for operation |
| u104 | ERR-ALREADY-VOTED | Reviewer has already voted on this proposal |
| u105 | ERR-VOTING-CLOSED | Review deadline has passed or not yet reached |
| u106 | ERR-INVALID-AMOUNT | Amount must be greater than zero |
| u107 | ERR-NOT-ORACLE | Caller is not a registered active oracle |
| u108 | ERR-DISBURSEMENT-FAILED | Fund transfer operation failed |
| u109 | ERR-MILESTONE-NOT-FOUND | Specified milestone ID does not exist |
| u110 | ERR-INVALID-IMPACT-SCORE | Impact score must be between 0 and 100 |

## Security Considerations

### Access Control
- **Owner Privileges**: Only contract owner can register reviewers and oracles. This centralization point requires a trusted deployment entity. Consider implementing multi-sig ownership for production.
- **Reviewer Authorization**: All votes require active reviewer status, preventing unauthorized voting manipulation.
- **Oracle Verification**: Milestone completion requires oracle verification, ensuring independent validation before fund release.

### Financial Security
- **Sufficient Funds Check**: Contract validates available funds before allowing proposal submission and disbursement.
- **One-Time Voting**: Prevents vote manipulation through duplicate voting protection.
- **Phased Disbursement**: Milestone-based funding reduces risk of fund misuse.
- **Contract Custody**: Funds held by contract (as-contract) until properly disbursed, preventing unauthorized access.

### Workflow Integrity
- **Stage Enforcement**: Strict stage progression prevents out-of-order operations.
- **Time-Lock Voting**: Proposals cannot be finalized before review deadline.
- **Minimum Quorum**: Requires minimum 3 reviewer votes for proposal finalization.
- **Immutable Records**: All votes, measurements, and contributions permanently recorded on-chain.

### Known Limitations
- **Oracle Centralization**: Oracles are centrally registered by owner. Malicious oracles could approve invalid milestones.
- **No Fund Recovery**: Once contributed, funds cannot be withdrawn from the grant pool.
- **Fixed Thresholds**: Approval threshold (60%) and minimum reviewers (3) are hardcoded constants.
- **No Proposal Updates**: Proposals cannot be modified after submission.
- **Single Oracle Verification**: Only one oracle verification required per milestone; consider implementing multi-oracle consensus for high-value projects.

### Best Practices
- **Reviewer Selection**: Carefully vet all reviewers for expertise and integrity.
- **Oracle Diversity**: Register multiple independent oracles to prevent single points of failure.
- **Proposal Guidelines**: Establish off-chain guidelines for proposal quality and formatting.
- **Regular Audits**: Periodically review oracle and reviewer performance.
- **Reputation Monitoring**: Track reputation scores to identify and remove underperforming participants.
- **Transparent Communication**: Maintain off-chain documentation of review criteria and impact measurement methodologies.

## Development

### Project Structure
```
NatureGrants/
├── NatureGrants_contract/
│   ├── contracts/
│   │   └── NatureGrants.clar    # Main contract
│   ├── tests/                    # Test files
│   ├── settings/                 # Clarinet settings
│   ├── .vscode/                  # VS Code configuration
│   ├── Clarinet.toml             # Clarinet configuration
│   ├── package.json              # Node dependencies
│   ├── tsconfig.json             # TypeScript configuration
│   └── vitest.config.js          # Test configuration
└── README.md                     # This file
```

### Testing
The project uses Vitest with clarinet-sdk for comprehensive testing:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for continuous testing
npm run test:watch
```

### Code Quality
- Clarity version 3 for latest language features
- Comprehensive error handling with descriptive error codes
- Detailed inline documentation
- Type-safe data structures
- Read-only functions for safe data access

## Contributing

Contributions to improve NatureGrants are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

ISC

## Support

For questions, issues, or contributions, please open an issue on the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to support transparent and accountable funding for nature conservation initiatives worldwide.
