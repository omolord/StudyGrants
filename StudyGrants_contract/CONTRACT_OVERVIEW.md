# StudyGrants Smart Contract

## Overview
A comprehensive ecological research funding platform for the Stacks blockchain that enables proposal submission, community voting, milestone-based fund release, and impact tracking.

## Key Features

### 1. Proposal Submission
- Researchers can submit grant proposals with:
  - Title and description
  - Funding amount requested
  - Voting duration
  - Number of milestones
- Each proposal gets a unique ID
- Impact metrics are automatically initialized

### 2. Community Voting
- Token holders can vote on proposals (for/against)
- Each user can only vote once per proposal
- Voting is time-bounded (ends after specified block height)
- Requires minimum 10 votes and 60% approval threshold
- Vote tallies are transparent and verifiable

### 3. Milestone Management
- Researchers define milestones with:
  - Descriptions
  - Funding percentage allocation
  - Impact reports upon completion
- Milestones can only be added during voting period
- Sequential tracking of milestone completion

### 4. Fund Release Mechanism
- Funds are released milestone-by-milestone
- Only completed milestones trigger fund release
- Proportional distribution based on milestone funding percentage
- Automatic tracking of total funds released

### 5. Impact Tracking
- Track research outcomes:
  - Total impact score
  - Data collected
  - Publications produced
  - Community benefit score
- Only researchers can update their metrics
- Cumulative tracking throughout project lifecycle

## Contract Functions

### Public Functions
1. `submit-proposal` - Submit a new research proposal
2. `add-milestone` - Define milestones for a proposal
3. `vote-on-proposal` - Cast vote for or against a proposal
4. `finalize-voting` - Close voting and determine approval status
5. `fund-proposal` - Transfer funds to contract for approved proposal
6. `complete-milestone` - Mark milestone as completed with impact report
7. `release-milestone-funds` - Release funds for completed milestone
8. `update-impact-metrics` - Update research impact measurements

### Read-Only Functions
1. `get-proposal` - Retrieve proposal details
2. `get-milestone` - Retrieve milestone details
3. `get-proposal-milestone` - Get specific milestone for a proposal
4. `has-voted` - Check if user has voted
5. `get-vote` - Get user's vote details
6. `get-impact-metrics` - Retrieve impact measurements
7. `get-approval-percentage` - Calculate approval rate
8. `is-proposal-approved` - Check if proposal meets approval criteria
9. `get-total-votes` - Get total vote count

## Workflow

1. **Proposal Phase**
   - Researcher submits proposal
   - Researcher adds milestones (during voting period)

2. **Voting Phase**
   - Community members cast votes
   - Voting period expires
   - Proposal is finalized (approved/rejected)

3. **Funding Phase**
   - Funders transfer STX to contract for approved proposals
   - Proposal status changes to "funded"

4. **Execution Phase**
   - Researcher completes milestones
   - Submits impact reports
   - Funds are released incrementally
   - Impact metrics are updated

5. **Completion**
   - All milestones completed
   - All funds distributed
   - Final impact documented

## Security Features
- Role-based access control (only researchers can manage their proposals)
- Double-vote prevention
- Voting period enforcement
- Status-based state transitions
- Input validation on all public functions

## Constants
- Minimum votes required: 10
- Approval threshold: 60%
- Comprehensive error codes for all failure scenarios

## Compilation Status
✅ Successfully compiled with Clarinet
✅ Clarity version 3
✅ All syntax checks passed
