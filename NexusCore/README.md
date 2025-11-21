# NexusCore

A Bitcoin-native engagement and loyalty platform built on Stacks blockchain.

## Overview

NexusCore is a decentralized engagement system for managing member profiles, tracking activity participation, and distributing reward points on-chain. The platform enables transparent community engagement and immutable loyalty program records backed by Bitcoin's security.

## Features

- **Member Registration**: Onboard new participants with initial influence scores
- **Activity Management**: Network coordinators can launch activities with reward points and engagement levels
- **Participation Tracking**: Members can join and complete activities with verified records on-chain
- **Reward Distribution**: Automatic allocation of reward points upon activity completion
- **Influence System**: Dynamic scoring based on accumulated engagement points
- **Transparent Analytics**: Read-only functions for querying member profiles, activity details, and platform statistics

## Contract Functions

### Public Functions

#### `register-member`
Initializes a new member profile with default values.

**Returns:** `(ok true)` or error code

#### `launch-activity (name, reward-points, engagement-level)`
Creates a new activity (network coordinator only).

**Parameters:**
- `name`: Activity name (max 50 characters)
- `reward-points`: Reward value for completion
- `engagement-level`: Participation difficulty metric

**Returns:** New activity ID or error code

#### `join-activity (activity-id)`
Starts participation tracking for a specific activity.

**Parameters:**
- `activity-id`: ID of the activity to join

**Returns:** `(ok true)` or error code

#### `complete-activity (activity-id, contribution-level)`
Completes an activity and distributes reward points.

**Parameters:**
- `activity-id`: ID of the completed activity
- `contribution-level`: Participation metric

**Returns:** `{ points, new-influence }` or error code

#### `redeem-rewards`
Claims all accumulated reward points from completed activities.

**Returns:** `{ redeemed-amount, remaining-rewards }` or error code

### Read-Only Functions

#### `get-member-profile (member)`
Retrieves complete profile data for a member.

#### `get-activity-details (activity-id)`
Returns details about a specific activity.

#### `get-member-activity-history (member, activity-id)`
Fetches participation and reward status for a member's activity.

#### `get-total-rewards-distributed`
Returns total reward points distributed across the platform.

## Data Structures

### Member Profile
```clarity
{
  influence-score: uint,
  engagement-points: uint,
  rewards-accumulated: uint,
  activities-completed: uint,
  last-participation: uint
}
```

### Activity
```clarity
{
  name: (string-ascii 50),
  reward-points: uint,
  engagement-level: uint,
  is-enabled: bool
}
```

### Activity History
```clarity
{
  participation-rate: uint,
  reward-distributed: bool,
  block-verified: uint
}
```

## Error Codes

- `u401` - Permission denied (not network coordinator)
- `u402` - Insufficient engagement
- `u403` - Invalid activity ID
- `u404` - Reward already claimed
- `u405` - Activity inactive/disabled
- `u406` - Member already registered
- `u407` - Member not registered
- `u408` - Activity not joined

## Use Cases

- **Community Platforms**: Reward active community members with on-chain points
- **Loyalty Programs**: Create transparent, blockchain-based customer rewards
- **DAO Participation**: Track and incentivize governance engagement
- **Social Networks**: Gamify user interactions with verifiable rewards
- **Brand Communities**: Build engaged audiences with provable loyalty metrics

## Benefits

- **Immutable Records**: All participation and rewards secured by Bitcoin
- **Transparent Tracking**: Complete audit trail of member engagement
- **Fraud Prevention**: On-chain verification prevents double-claiming
- **Portable Rewards**: Members own their reward points and influence scores
- **Decentralized Control**: No central authority manipulating loyalty programs

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.