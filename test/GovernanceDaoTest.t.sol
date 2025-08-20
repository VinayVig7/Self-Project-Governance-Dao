// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {Box} from "src/Box.sol";
import {MyGovernor} from "src/MyGovernor.sol";
import {TimeLock} from "src/TimeLock.sol";
import {VotingToken} from "src/VotingToken.sol";

contract GovernanceDaoTest is Test {
    Box box;
    MyGovernor governor;
    TimeLock timeLock;
    VotingToken voteToken;

    uint256 minDelay = 1 hours;
    uint256 public constant VOTING_DELAY = 1; // how many blocks till a vote is active (we did this in wizard)
    uint256 public constant VOTING_PERIOD = 50400; // 1 week time frame
    address[] proposers;
    address[] executors;

    address USER = makeAddr("user");

    address[] targets;
    uint256[] values;
    bytes[] calldatas;

    function setUp() public {
        voteToken = new VotingToken(USER, USER);
        vm.prank(USER);
        voteToken.delegate(USER);
        vm.startPrank(USER);
        timeLock = new TimeLock(minDelay, proposers, executors);
        governor = new MyGovernor(voteToken, timeLock);

        bytes32 PROPOSER_ROLE = timeLock.PROPOSER_ROLE();
        bytes32 EXECUTOR_ROLE = timeLock.EXECUTOR_ROLE();
        bytes32 CANCELLER_ROLE = timeLock.CANCELLER_ROLE();

        timeLock.grantRole(PROPOSER_ROLE, address(governor));
        timeLock.grantRole(EXECUTOR_ROLE, address(0));
        timeLock.grantRole(CANCELLER_ROLE, USER);
        vm.stopPrank();

        box = new Box(USER);
        vm.prank(USER);
        box.transferOwnership(address(timeLock));
    }

    /**
        These are all enum states 

        0 = Pending

        1 = Active

        2 = Canceled

        3 = Defeated

        4 = Succeeded

        5 = Queued

        6 = Expired

        7 = Executed
     */

    function testBoxCanBeUpdatedOnlyByGovernor() public {
        // Arrange
        uint256 setNumber = 150;

        // Act, Assert
        vm.prank(USER);
        vm.expectRevert();
        box.store(setNumber);
    }

    function testGovernanceWorking() public {
        // Propose -> Vote -> Queue -> Execute

        // Arrange
        uint256 setNumber = 150;
        string memory description = "Storing 150 in Box";
        bytes memory callDataForPush = abi.encodeWithSignature(
            "store(uint256)",
            setNumber
        );

        values.push(0);
        targets.push(address(box));
        calldatas.push(callDataForPush);

        // 1. Propose
        uint256 proposeId = governor.propose(
            targets,
            values,
            calldatas,
            description
        );

        // console.log(
        //     "Proposal created, state:",
        //     uint256(governor.state(proposeId))
        // );
        // 0 = Pending

        // Move past votingDelay so proposal becomes Active
        vm.roll(block.number + governor.votingDelay() + 1);

        // console.log(
        //     "After votingDelay, state:",
        //     uint256(governor.state(proposeId))
        // );
        // 1 = Active

        // 2. Cast Vote
        string memory reason = "Voting for Test";
        uint8 voteWay = 1; // 1 = For
        vm.prank(USER);
        governor.castVoteWithReason(proposeId, voteWay, reason);

        // Move past votingPeriod so proposal is closed

        vm.roll(block.number + VOTING_PERIOD + 1);

        // console.log(
        //     "After votingPeriod, state:",
        //     uint256(governor.state(proposeId))
        // );
        // Should be 4 = Succeeded

        assertTrue(governor.proposalNeedsQueuing(proposeId)); // Check Point. If you want to understand in depth make sure to check both Governor.sol and GovernorTimeControl.sol and TimelockController.sol

        // 3. Queue
        bytes32 descriptionHash = keccak256(abi.encodePacked(description));
        governor.queue(targets, values, calldatas, descriptionHash);

        // console.log("After queue, state:", uint256(governor.state(proposeId)));
        // 5 = Queued

        // Move past timelock delay
        vm.warp(block.timestamp + minDelay + 1);
        vm.roll(block.number + 1);

        // 4. Execute
        governor.execute(targets, values, calldatas, descriptionHash);

        // console.log(
        //     "After execution, state:",
        //     uint256(governor.state(proposeId))
        // );
        // // 7 = Executed

        // Assert final state
        assertEq(box.getNumber(), setNumber);
        assertEq(uint256(governor.state(proposeId)), 7); // 7 for executed check enum is governor.sol
    }

    function testProposalThreshold() public view {
        // Arrange, Act
        uint256 threshold = governor.proposalThreshold();

        // Assert
        assertEq(threshold, 0); // In constructor we set it to 0
    }

    function testCancelerCanCancelExecutionIfFindAnyVulnerability() public {
        // Propose -> Vote -> Queue -> Cancel (before execution)

        // Arrange
        uint256 setNumber = 150;
        string memory description = "Storing 150 in Box";
        bytes memory callDataForPush = abi.encodeWithSignature(
            "store(uint256)",
            setNumber
        );

        values.push(0);
        targets.push(address(box));
        calldatas.push(callDataForPush);

        // 1. Propose
        vm.prank(USER);
        voteToken.delegate(USER);

        vm.roll(block.number + 1);

        vm.prank(USER);
        uint256 proposeId = governor.propose(
            targets,
            values,
            calldatas,
            description
        );

        // 2. Cancel via Governor
        bytes32 descriptionHash = keccak256(abi.encodePacked(description));
        vm.prank(USER);
        governor.cancel(targets, values, calldatas, descriptionHash);

        // Assert -> should be Canceled (2)
        assertEq(uint256(governor.state(proposeId)), 2);
    }

    function testVotesUpdateOnTransfer() public {
        uint256 amount = 100e18;
        address RECEIVER = makeAddr("receiver");
        address SENDER = makeAddr("sender");

        // Mint or give SENDER some tokens
        deal(address(voteToken), SENDER, amount);

        // Delegate votes to themselves
        vm.prank(SENDER);
        voteToken.delegate(SENDER);

        vm.prank(RECEIVER);
        voteToken.delegate(RECEIVER);

        // Record votes before transfer
        uint256 votesBefore = voteToken.getVotes(SENDER);

        // Transfer tokens
        vm.prank(SENDER);
        voteToken.transfer(RECEIVER, amount / 2);

        // Check vote balances
        uint256 votesAfterSender = voteToken.getVotes(SENDER);
        uint256 votesAfterReceiver = voteToken.getVotes(RECEIVER);

        assertEq(votesAfterSender, votesBefore - (amount / 2));
        assertEq(votesAfterReceiver, amount / 2);
    }

    function testNonces() public {
        address user = makeAddr("user");
        uint256 n = voteToken.nonces(user);
        assertEq(n, 0); // should be 0 initially
    }

    function testMint() public {
        // Arrange
        address mintTo = makeAddr("mintTo");
        uint256 amount = 10 ether;

        // Act
        vm.prank(USER);
        voteToken.mint(mintTo, amount);

        // Assert
        assertEq(voteToken.balanceOf(mintTo), amount);
    }
}
