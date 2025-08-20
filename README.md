# Voting DAO Smart Contract Project
This project implements a DAO (Decentralized Autonomous Organization) governance system using OpenZeppelin contracts, including:
- ERC20Votes token for voting power.
- Governor contract for proposal lifecycle.
- Timelock controller for executing proposals with a delay.


## Contracts


### VotingToken.sol
An ERC20 token with voting capabilities (ERC20Votes).
- **Constructor**: Mints initial tokens to a specified recipient.
- **Mint Function**: Allows the owner to mint more tokens.
- **_update Override**: Ensures vote tracking during transfers.
- **Nonces Function**: Supports ERC20Permit for signed approvals.


### MyGovernor.sol
- Manages proposals: propose, vote, queue, execute, cancel.
- Integrates with TimelockController.
- Tracks proposal states and ensures correct permissions.


### Box.sol
- Example contract used in proposals.
- Stores a number, which can be changed via proposals.


## Tests


- **VotingToken Tests**
- `testVotesUpdateOnTransfer`: Ensures votes update when tokens are transferred.
- `testNonces`: Checks that nonces are tracked correctly.
- **Governor Tests**
- `testCancelerCanCancelExecutionIfFindAnyVulnerability`: Tests cancellation of queued proposals.


## Running Tests


1. Install dependencies:
```bash
forge install
```
2. Run tests:
```bash
forge test
```


## Coverage
Run coverage to ensure sufficient test coverage:
```bash
forge coverage
```


Coverage report example:
```
| File | % Lines | % Statements | % Branches | % Funcs |
|---------------------|---------|--------------|------------|---------|
| src/Box.sol | 100% | 100% | 100% | 100% |
| src/MyGovernor.sol | 100% | 100% | 100% | 100% |
| src/VotingToken.sol | 50% | 40% | 100% | 50% |
```


## Usage


1. Deploy `VotingToken` and mint initial tokens.
2. Deploy `MyGovernor` with `VotingToken` and `TimelockController` addresses.
3. Users can delegate votes, propose actions, vote, and execute proposals after the timelock delay.


## Notes
- Permit functionality allows off-chain approval using signatures.
- Timelock ensures delayed execution of proposals for security.
- The project uses Foundry for testing and coverage.