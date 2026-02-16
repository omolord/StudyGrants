# StudyGrants

A decentralized ecological research funding platform built on the Stacks blockchain. StudyGrants enables transparent proposal submission, community-driven voting, and milestone-based fund release with comprehensive impact tracking for environmental study initiatives.

## Overview

StudyGrants provides a transparent and accountable framework for funding ecological research projects. Researchers submit proposals that undergo community voting, and approved projects receive funding that is released incrementally as milestones are completed. The platform tracks impact metrics to ensure research outcomes are measurable and beneficial to the community.

## Features

- **Proposal Submission**: Researchers can submit detailed research proposals with funding requirements and milestone structures
- **Community Voting**: Democratic voting system with configurable approval thresholds (60% approval, minimum 10 votes)
- **Milestone-Based Funding**: Funds are released incrementally as researchers complete predefined milestones
- **Impact Tracking**: Comprehensive metrics tracking including impact scores, data collection, publications, and community benefits
- **Transparent Process**: All proposals, votes, and milestones are recorded on-chain for full transparency
- **Automated Status Management**: Proposal status automatically updates based on voting results and milestone completion

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v3
- **Contract Version**: 1.0.0

### Key Parameters
- **Minimum Votes Required**: 10 votes
- **Approval Threshold**: 60% (votes-for / total-votes)
- **Proposal Statuses**: voting, approved, rejected, funded, completed

### Data Structures

#### Proposals
- Researcher address
- Title (max 100 characters)
- Description (max 500 characters)
- Funding amount (in microSTX)
- Voting end block
- Vote counts (for/against)
- Status tracking
- Milestone tracking
- Funds released amount

#### Milestones
- Proposal association
- Description (max 300 characters)
- Funding percentage
- Completion status
- Completion date
- Impact report (max 500 characters)

#### Impact Metrics
- Total impact score
- Data collected count
- Publications count
- Community benefit score

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- Node.js v16 or higher (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd StudyGrants
```

2. Navigate to the contract directory:
```bash
cd StudyGrants_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Submitting a Research Proposal

```clarity
(contract-call? .StudyGrants submit-proposal
    "Coastal Ecosystem Study"
    "Analyzing impact of ocean acidification on local marine biodiversity"
    u10000000000  ;; 10,000 STX in microSTX
    u1440         ;; Voting duration in blocks (~10 days)
    u3            ;; Number of milestones
)
```

### Adding Milestones to a Proposal

```clarity
(contract-call? .StudyGrants add-milestone
    u1            ;; proposal-id
    u0            ;; milestone-index (0-based)
    "Complete initial site survey and water sampling"
    u30           ;; 30% of total funding
)
```

### Voting on a Proposal

```clarity
;; Vote in favor
(contract-call? .StudyGrants vote-on-proposal
    u1    ;; proposal-id
    true  ;; vote-for (true = yes, false = no)
)
```

### Finalizing Voting

```clarity
(contract-call? .StudyGrants finalize-voting u1)
```

### Funding an Approved Proposal

```clarity
(contract-call? .StudyGrants fund-proposal u1)
```

### Completing a Milestone

```clarity
(contract-call? .StudyGrants complete-milestone
    u1  ;; proposal-id
    u0  ;; milestone-index
    "Completed water sampling at 15 sites. pH levels documented. Preliminary analysis shows 0.2 pH decrease."
)
```

### Releasing Milestone Funds

```clarity
(contract-call? .StudyGrants release-milestone-funds
    u1  ;; proposal-id
    u0  ;; milestone-index
)
```

### Updating Impact Metrics

```clarity
(contract-call? .StudyGrants update-impact-metrics
    u1    ;; proposal-id
    u85   ;; impact-score
    u150  ;; data-collected
    u2    ;; publications
    u90   ;; community-benefit
)
```

## Contract Functions Documentation

### Read-Only Functions

#### get-proposal
```clarity
(get-proposal (proposal-id uint))
```
Returns detailed information about a specific proposal.

#### get-milestone
```clarity
(get-milestone (milestone-id uint))
```
Returns details of a specific milestone.

#### get-proposal-milestone
```clarity
(get-proposal-milestone (proposal-id uint) (milestone-index uint))
```
Returns milestone details for a specific proposal and milestone index.

#### has-voted
```clarity
(has-voted (proposal-id uint) (voter principal))
```
Checks if a user has already voted on a proposal.

#### get-vote
```clarity
(get-vote (proposal-id uint) (voter principal))
```
Returns the vote details for a specific voter on a proposal.

#### get-impact-metrics
```clarity
(get-impact-metrics (proposal-id uint))
```
Returns impact metrics for a proposal.

#### get-approval-percentage
```clarity
(get-approval-percentage (proposal-id uint))
```
Calculates and returns the approval percentage for a proposal.

#### is-proposal-approved
```clarity
(is-proposal-approved (proposal-id uint))
```
Checks if a proposal meets approval criteria (60% approval with minimum 10 votes).

#### get-total-votes
```clarity
(get-total-votes (proposal-id uint))
```
Returns the total number of votes cast on a proposal.

### Public Functions

#### submit-proposal
```clarity
(submit-proposal (title (string-ascii 100)) (description (string-ascii 500))
                (funding-amount uint) (voting-duration uint) (total-milestones uint))
```
Submits a new research proposal. Returns the proposal ID.

**Requirements**:
- Funding amount must be greater than 0
- Total milestones must be greater than 0

#### add-milestone
```clarity
(add-milestone (proposal-id uint) (milestone-index uint)
              (description (string-ascii 300)) (funding-percentage uint))
```
Adds a milestone to a proposal during the voting period.

**Requirements**:
- Caller must be the proposal researcher
- Proposal must still be in voting status
- Milestone index must be valid (less than total-milestones)

#### vote-on-proposal
```clarity
(vote-on-proposal (proposal-id uint) (vote-for bool))
```
Allows community members to vote on a proposal.

**Requirements**:
- Voting must still be active (before voting-end-block)
- Voter must not have already voted
- Proposal must be in voting status

#### finalize-voting
```clarity
(finalize-voting (proposal-id uint))
```
Finalizes the voting process and updates proposal status to approved or rejected.

**Requirements**:
- Current block must be at or after voting-end-block
- Proposal must be in voting status

#### fund-proposal
```clarity
(fund-proposal (proposal-id uint))
```
Transfers funding to the contract for an approved proposal.

**Requirements**:
- Proposal must be approved
- Caller must have sufficient STX to fund the proposal

#### complete-milestone
```clarity
(complete-milestone (proposal-id uint) (milestone-index uint)
                    (impact-report (string-ascii 500)))
```
Marks a milestone as completed with an impact report.

**Requirements**:
- Caller must be the proposal researcher
- Proposal must be funded
- Milestone must not already be completed

#### release-milestone-funds
```clarity
(release-milestone-funds (proposal-id uint) (milestone-index uint))
```
Releases funds for a completed milestone to the researcher.

**Requirements**:
- Milestone must be marked as completed

#### update-impact-metrics
```clarity
(update-impact-metrics (proposal-id uint) (impact-score uint)
                       (data-collected uint) (publications uint) (community-benefit uint))
```
Updates cumulative impact metrics for a research proposal.

**Requirements**:
- Caller must be the proposal researcher

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
::deploy_contracts
```

3. Test contract functions interactively in the console.

### Testnet Deployment

1. Configure your testnet settings in `StudyGrants_contract/settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p StudyGrants_contract/settings/Testnet.toml
```

3. Verify deployment on the [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Ensure thorough testing on testnet is complete

2. Configure mainnet settings in `StudyGrants_contract/settings/Mainnet.toml`

3. Review all contract parameters and ensure proper security measures

4. Deploy to mainnet:
```bash
clarinet deployments apply -p StudyGrants_contract/settings/Mainnet.toml
```

5. Verify deployment on the [Stacks Explorer](https://explorer.stacks.co/)

## Security Considerations

### Access Control
- **Researcher-Only Actions**: Only the proposal researcher can add milestones, complete milestones, and update impact metrics
- **Voting Restrictions**: Each address can only vote once per proposal
- **Timing Controls**: Voting periods are enforced through block height validation

### Fund Safety
- **Escrow Pattern**: Funds are held in the contract until milestone completion
- **Milestone-Based Release**: Funds are released incrementally, reducing risk
- **No Fund Withdrawal**: Once funded, the contract holds funds until legitimate milestone completion

### Validation
- **Input Validation**: All amounts and indices are validated before processing
- **Status Checks**: Proposal status is verified before state transitions
- **Duplicate Prevention**: Voting twice and double milestone completion are prevented

### Known Limitations
- No mechanism to cancel or modify proposals after submission
- No dispute resolution mechanism for milestone completion
- Voting power is not weighted (one address = one vote)
- No partial fund recovery if a project fails to complete

### Best Practices for Users

**For Researchers**:
- Clearly define milestones before submission
- Ensure funding percentages across milestones total 100%
- Provide detailed impact reports for transparency
- Update impact metrics regularly

**For Voters**:
- Review proposal details and milestone structure carefully
- Verify researcher credibility before voting
- Check that total milestone percentages are reasonable
- Vote before the voting-end-block deadline

**For Funders**:
- Only fund proposals after thorough due diligence
- Verify approval percentages meet threshold requirements
- Ensure sufficient STX balance for the funding amount

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Proposal, milestone, or vote not found |
| u102 | err-unauthorized | Caller not authorized for this action |
| u103 | err-already-voted | User has already voted on this proposal |
| u104 | err-voting-ended | Voting period has ended |
| u105 | err-voting-active | Voting is still active |
| u106 | err-insufficient-votes | Proposal does not meet minimum vote requirement |
| u107 | err-already-funded | Proposal has already been funded |
| u108 | err-not-approved | Proposal is not in approved status |
| u109 | err-invalid-milestone | Invalid milestone ID or index |
| u110 | err-milestone-not-completed | Milestone has not been completed |
| u111 | err-insufficient-funds | Insufficient funds for operation |
| u112 | err-invalid-amount | Invalid amount provided |
| u113 | err-proposal-not-active | Proposal is not in active/funded status |

## Project Structure

```
StudyGrants/
├── README.md
└── StudyGrants_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── tsconfig.json
    ├── contracts/
    │   └── StudyGrants.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── .vscode/
        ├── settings.json
        └── tasks.json
```

## Contributing

Contributions are welcome. When contributing to this project:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and research funding purposes.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language to enable transparent and accountable ecological research funding.
