🥔 Hot Potato Token Contract

Overview

The Hot Potato Token is a gamified smart contract built on the Stacks blockchain that rewards players for fast transfers and penalizes those who hold the token too long.
The idea is simple — don’t be caught holding the potato when the game ends!

Players take turns transferring the “hot potato” token, while the contract automatically calculates penalties and rewards based on how long each player holds it.

🎮 Game Logic

Penalty Rule:
Every block a player holds the token adds a 1 STX penalty.
(Defined by penalty-per-block = u1000000, i.e. 1 STX in micro-STX)

Reward Rule:
If a player transfers the potato within 10 blocks, they earn a 5 STX reward (u5000000 micro-STX).

Game Control:

Only the contract owner can start or end the game.

The game starts with the owner as the initial holder.

When the game ends, the final holder incurs a final penalty.

⚙️ Key Features
Function	Description
start-game	Starts the game. Only the contract owner can call this.
transfer-potato	Transfers the potato to another player, applying penalties and possible rewards to the sender.
end-game	Ends the game and applies the last penalty to the current holder. Owner only.
get-current-holder	Returns the current holder of the potato.
get-current-penalty	Calculates the penalty based on how long the current holder has held it.
get-player-stats	Returns cumulative penalties, rewards, and transfer counts for any player.
is-game-active	Returns whether the game is currently active.
get-blocks-held-by-current-holder	Returns how many blocks the current holder has held the potato.
📊 Data Structures
Variable / Map	Type	Purpose
current-holder	(optional principal)	Tracks the current potato holder.
hold-start-block	uint	The block number when the current holder received the potato.
game-active	bool	Indicates whether the game is active.
total-penalties	(map principal uint)	Records total penalties per player.
total-rewards	(map principal uint)	Records total rewards per player.
transfer-count	(map principal uint)	Tracks the number of times each player has transferred the potato.
🚨 Error Codes
Code	Meaning
err u100	Only the contract owner can perform this action.
err u101	Sender is not the current holder.
err u102	Cannot transfer to self.
err u103	Game not started.
err u104	Game already started.
🧮 Example Flow

Owner starts the game
start-game → potato assigned to owner.

Player A receives the potato
transfer-potato playerA
→ applies penalties/rewards to the sender.

Player A quickly passes it to Player B within 10 blocks
→ earns 5 STX reward.

Game ends
end-game → last holder receives final penalty.

🧠 Design Motivation

The Hot Potato Token demonstrates how time-based token mechanics and behavioral incentives can be implemented directly in a Clarity smart contract.
It can be extended into NFT games, DeFi risk protocols, or social dApps rewarding quick actions.

🧩 Future Enhancements

Add STX transfer integration for real penalty/reward payouts.

Introduce NFTs representing the “potato.”

Enable multiplayer dashboards to visualize live stats.

🧾 License

MIT License — free to use and modify for educational or entertainment purposes.