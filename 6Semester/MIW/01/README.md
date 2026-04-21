# Assignment 1 — Rock, Paper, Scissors (Markov Chain Learning)

## Topic
Implementation of a self-learning game agent for "Rock, Paper, Scissors" using a Markov chain with a 3×3 transition matrix.

## Task Summary
The agent learns the opponent's move pattern and adapts its strategy over time. The opponent plays a fixed probabilistic strategy (80% Rock, 10% Paper, 10% Scissors). The learning rule reinforces moves that led to a win and penalises losing moves.

## Algorithm
- **State space:** {Paper, Rock, Scissors}
- **Transition matrix:** rows = opponent's previous move, columns = agent's next move choice
- **Update rule:** multiplicative reward/penalty scaled by a learning rate (0.2)
- **Output:** cumulative cash balance plot over all games

## Files
```
01/
├── assignment.txt         # Task description
└── solution/
    └── solution.py        # Markov chain learning agent
```

## How to Run
```bash
python solution/solution.py
# Enter the number of games when prompted
```

## Results
The agent progressively learns to counter the fixed opponent strategy. The cash balance graph should show an upward trend as the agent improves.
