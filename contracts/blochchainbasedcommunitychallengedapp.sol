// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Crypto Based Community Challenge DApp
 * @dev A decentralized platform where users can create, join, and complete challenges with crypto rewards.
 */
contract Project {
    struct Challenge {
        uint256 id;
        address creator;
        string title;
        string description;
        uint256 reward; // in wei
        bool isActive;
        address winner;
    }

    uint256 public challengeCount;
    mapping(uint256 => Challenge) public challenges;

    // Events
    event ChallengeCreated(uint256 indexed id, address indexed creator, string title, uint256 reward);
    event ChallengeCompleted(uint256 indexed id, address indexed winner);
    event RewardClaimed(uint256 indexed id, address indexed winner, uint256 amount);

    // Create a new challenge
    function createChallenge(string calldata _title, string calldata _description) external payable {
        require(msg.value > 0, "Reward must be greater than zero");
        challengeCount++;

        challenges[challengeCount] = Challenge({
            id: challengeCount,
            creator: msg.sender,
            title: _title,
            description: _description,
            reward: msg.value,
            isActive: true,
            winner: address(0)
        });

        emit ChallengeCreated(challengeCount, msg.sender, _title, msg.value);
    }

    // Mark a challenge as completed and select a winner
    function completeChallenge(uint256 _id, address _winner) external {
        Challenge storage challenge = challenges[_id];
        require(challenge.isActive, "Challenge not active");
        require(msg.sender == challenge.creator, "Only creator can complete");
        require(_winner != address(0), "Invalid winner");

        challenge.isActive = false;
        challenge.winner = _winner;

        emit ChallengeCompleted(_id, _winner);
    }

    // Winner claims reward
    function claimReward(uint256 _id) external {
        Challenge storage challenge = challenges[_id];
        require(!challenge.isActive, "Challenge still active");
        require(msg.sender == challenge.winner, "Only winner can claim");
        require(challenge.reward > 0, "No reward available");

        uint256 rewardAmount = challenge.reward;
        challenge.reward = 0;

        payable(msg.sender).transfer(rewardAmount);

        emit RewardClaimed(_id, msg.sender, rewardAmount);
    }
}
