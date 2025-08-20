# Governance DAO Project


## Overview
This project is a Solidity-based Governance DAO system, including a voting token, a Governor contract, and a Timelock contract to handle delayed executions of proposals.


### Contracts


1. **VotingToken.sol**
- ERC20 token with voting capabilities.
- Inherits `ERC20Votes` for delegation-based voting.
- Minting allowed by the owner.
- Tracks vote changes on transfers automatically.
- Supports permit functionality (EIP-2612).


2. **MyGovernor.sol**
- Custom Governor contract to manage proposals, voting, queuing, and cancellation.
- Integrates with `VotingToken` to handle voting power.
- Supports proposal cancellation and queuing.
- Interacts with the Timelock contract for delayed execution.


3. **TimeLock.sol**
- Implements a timelock mechanism for proposal execution.
- Ensures a minimum delay before executing any queued proposal.
- Tracks pending, executed, and canceled operations.
- Works with `MyGovernor` to enforce secure governance execution.


4. **Box.sol**
- Example contract to demonstrate governance actions.
- Stores a number as a test for executing proposals.


## Testing
- Written in Forge (Foundry) framework.
- Full coverage tests for all contracts.
- VotingToken tests include transfers, delegation, and vote tracking.
- Governor tests include propose, vote, queue, cancel, and execute flow.
- TimeLock tests cover minimum delay and operation states.


## Coverage
| Contract | Lines | Statements | Branches | Functions |
|------------------|-------|------------|----------|----------|
| Box.sol | 100% | 100% | 100% | 100% |
| MyGovernor.sol | 100% | 100% | 100% | 100% |
| VotingToken.sol | 100% | 100% | 100% | 100% |
| Total | 100% | 100% | 100% | 100% |


## Features
- Full governance cycle: propose, vote, queue, execute, cancel.
- TimeLock ensures proposals cannot be executed immediately.
- ERC20 token with voting delegation and permit support.
- Test coverage ensures contract reliability.


## Usage
1. Deploy `VotingToken` and mint tokens to users.
2. Deploy `TimeLock` with the desired min delay.
3. Deploy `MyGovernor` linked to `VotingToken` and `TimeLock`.
4. Users delegate votes, propose, vote, and execute proposals through `MyGovernor`.
5. `TimeLock` ensures security for delayed executions.