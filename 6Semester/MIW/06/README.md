# Assignment 6 — Time Series Forecasting (AR vs LSTM)

## Topic
Comparison of a linear autoregressive (AR) model and an LSTM recurrent neural network for stock price prediction.

## Dataset
Alior Bank stock prices (`alior_cleaned.txt`) — place in `references/` before running.
- Column 0: target (closing price)
- Columns 1+: lagged features (previous trading days)
- Train/test split: 80% / 20%

## Models
### Autoregressive (AR)
- Parameters estimated via Ordinary Least Squares (pseudo-inverse)
- No hyperparameter tuning required

### LSTM
- 100 LSTM units
- Dropout(0.2) for regularization
- 100 training epochs
- Inputs standardized with StandardScaler

## Results
| Model | RMSE |
|-------|------|
| **AR** | **0.5237** |
| LSTM | 1.1163 |

## Files
```
06/
├── assignment.txt
├── solution/
│   └── solution.ipynb      # AR and LSTM comparison notebook
└── references/
    ├── danet.txt            # Sample reference time series data
    ├── timelstm.py          # Reference LSTM implementation
    └── alior_cleaned.txt    # Alior Bank cleaned stock price data
```

## How to Run
1. Open `solution/solution.ipynb` and run all cells

## Key Finding
The AR model outperforms LSTM on this dataset. Stock prices exhibit strong linear autocorrelation, which the AR model captures effectively. LSTM performance could improve with more training epochs, additional features (trading volume, WIG index), or a bidirectional architecture.
