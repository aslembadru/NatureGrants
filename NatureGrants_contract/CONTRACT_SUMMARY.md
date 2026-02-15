# NatureGrants Smart Contract

## Overview
A decentralized ecological subsidy allocation protocol for nature-focused initiatives with multi-stage proposal review, impact measurement oracles, and transparent fund disbursement mechanics.

## Key Features

### 1. Multi-Stage Proposal Review
- **Stages**: Submitted → Under Review → Approved/Rejected → Active → Completed
- **Voting Threshold**: 60% approval required with minimum 3 reviewers
- **Time-bound Reviews**: Proposals have review deadlines for timely decision-making

### 2. Fund Management
- Public contribution mechanism to the grant pool
- Transparent tracking of total funds, disbursed amounts, and available funds
- Protection against over-allocation

### 3. Milestone-Based Disbursement
- Proposals can create multiple milestones for phased funding
- Each milestone requires oracle verification before disbursement
- Automatic fund transfer upon milestone completion

### 4. Impact Measurement Oracles
- Authorized oracles submit impact measurements (0-100 scale)
- Track ecological impact throughout project lifecycle
- Verifiable on-chain records of impact data

### 5. Role-Based Access Control
- **Contract Owner**: Manages reviewers and oracles
- **Reviewers**: Vote on proposals, build reputation scores
- **Oracles**: Verify milestones and submit impact measurements
- **Proposers**: Submit proposals and manage their projects
- **Contributors**: Fund the grant pool

## Public Functions

### Funding
- `contribute-funds(amount)` - Add STX to the grant pool

### Proposals
- `submit-proposal(title, description, requested-amount, category, review-period)` - Create new proposal
- `complete-proposal(proposal-id)` - Mark proposal as completed

### Reviewers
- `register-reviewer()` - Self-register as reviewer (owner only)
- `add-reviewer(reviewer)` - Add reviewer (owner only)
- `vote-on-proposal(proposal-id, vote-for)` - Cast vote on proposal
- `finalize-proposal(proposal-id)` - Finalize review after deadline

### Milestones
- `create-milestone(proposal-id, description, amount)` - Create milestone for approved proposal
- `verify-milestone(milestone-id)` - Oracle verifies milestone completion
- `disburse-milestone-funds(milestone-id)` - Transfer funds for completed milestone

### Oracles
- `register-oracle(oracle)` - Register impact measurement oracle (owner only)
- `submit-impact-measurement(proposal-id, measurement-score, measurement-data)` - Submit impact data

## Read-Only Functions

- `get-proposal(proposal-id)` - Retrieve proposal details
- `get-reviewer(reviewer)` - Get reviewer information
- `get-vote(proposal-id, voter)` - Get voting record
- `get-oracle(oracle)` - Get oracle information
- `get-milestone(milestone-id)` - Get milestone details
- `get-impact-measurement(proposal-id, oracle)` - Get impact measurement
- `get-contribution(contributor)` - Get contribution amount
- `get-total-funds()` - Get total pool funds
- `get-total-disbursed()` - Get total disbursed amount
- `get-available-funds()` - Get available funds
- `get-proposal-count()` - Get total proposals submitted
- `get-milestone-count()` - Get total milestones created
- `get-approval-rate(proposal-id)` - Calculate proposal approval percentage
- `is-authorized-reviewer(reviewer)` - Check reviewer authorization
- `is-authorized-oracle(oracle)` - Check oracle authorization

## Workflow Example

1. **Setup**: Contract owner registers reviewers and oracles
2. **Funding**: Community contributes STX to the grant pool
3. **Proposal**: Project submits nature conservation proposal
4. **Review**: Authorized reviewers vote during review period
5. **Finalization**: After deadline, proposal is approved/rejected based on votes
6. **Milestones**: Approved project creates implementation milestones
7. **Verification**: Oracles verify milestone completion
8. **Disbursement**: Funds automatically transferred for verified milestones
9. **Impact**: Oracles measure and record ecological impact
10. **Completion**: Project marks as completed with full impact record

## Error Codes

- `u100` - ERR-NOT-AUTHORIZED
- `u101` - ERR-PROPOSAL-NOT-FOUND
- `u102` - ERR-INVALID-STAGE
- `u103` - ERR-INSUFFICIENT-FUNDS
- `u104` - ERR-ALREADY-VOTED
- `u105` - ERR-VOTING-CLOSED
- `u106` - ERR-INVALID-AMOUNT
- `u107` - ERR-NOT-ORACLE
- `u108` - ERR-DISBURSEMENT-FAILED
- `u109` - ERR-MILESTONE-NOT-FOUND
- `u110` - ERR-INVALID-IMPACT-SCORE

## Security Features

- Owner-controlled reviewer and oracle registration
- One vote per reviewer per proposal
- Time-locked voting periods
- Stage-based workflow enforcement
- Sufficient fund checks before disbursement
- Oracle verification required for fund release
