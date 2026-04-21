import random
import numpy as np
import matplotlib.pyplot as plt

cash = 0
cash_history = [cash]

wins = 0
draws = 0
losses = 0

states = ["Paper", "Rock", "Scissors"]

# Transition matrix: rows = computer's previous move, cols = player's next move
learning_matrix = np.full((3, 3), 1/3)


def choose_player_move(computer_previous_move):
    """Select player's move based on learned transition probabilities."""
    computer_prev_index = states.index(computer_previous_move)
    probs = learning_matrix[computer_prev_index]
    return random.choices(states, weights=probs)[0]


def calculate_payoff(player_move, computer_move):
    if player_move == computer_move:
        return 0
    elif (player_move == "Paper" and computer_move == "Rock") or \
         (player_move == "Rock" and computer_move == "Scissors") or \
         (player_move == "Scissors" and computer_move == "Paper"):
        return 1
    else:
        return -1


def update_learning_matrix(computer_previous_move, player_move, payoff, learning_rate=0.2):
    """Update transition probabilities based on payoff outcome."""
    computer_prev_index = states.index(computer_previous_move)
    player_index = states.index(player_move)

    if payoff == 1:
        # Reinforce winning move
        learning_matrix[computer_prev_index, player_index] += \
            learning_rate * (1 - learning_matrix[computer_prev_index, player_index])
    elif payoff == -1:
        # Penalize losing move
        learning_matrix[computer_prev_index, player_index] -= \
            learning_rate * learning_matrix[computer_prev_index, player_index]

    # Normalize row to maintain valid probability distribution
    row_sum = sum(learning_matrix[computer_prev_index])
    learning_matrix[computer_prev_index] /= row_sum


# Computer opponent uses fixed strategy: 80% Rock, 10% Paper, 10% Scissors
COMPUTER_STRATEGY = np.array([0.1, 0.8, 0.1])  # [Paper, Rock, Scissors]

computer_previous_move = random.choice(states)

num_games = int(input("Enter number of games: "))

for game in range(num_games):
    computer_move = np.random.choice(states, p=COMPUTER_STRATEGY)
    player_move = choose_player_move(computer_previous_move)

    payoff = calculate_payoff(player_move, computer_move)

    print(f"Game {game + 1}: Player -> {player_move}, Computer -> {computer_move}, Payoff: {payoff}")

    cash += payoff
    cash_history.append(cash)

    if payoff == 1:
        wins += 1
    elif payoff == 0:
        draws += 1
    else:
        losses += 1

    update_learning_matrix(computer_previous_move, player_move, payoff)
    computer_previous_move = computer_move

plt.figure(figsize=(8, 6))
plt.plot(range(num_games + 1), cash_history)
plt.xlabel('Game Number')
plt.ylabel('Cash Balance')
plt.title('Cash Balance Over Time')
plt.tight_layout()
plt.show()

print("\nFinal player transition matrix:")
print(np.round(learning_matrix, 5))

print("\nGame summary:")
print(f"Wins: {wins}, Draws: {draws}, Losses: {losses}")

print("\nFinal cash balance:", cash_history[-1])
