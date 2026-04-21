# PortfolioSense

A Python toolkit for quantitative portfolio analysis, risk assessment, and
allocation optimisation - powered entirely by free market data.

> **Author:** Michał Jarek (s27765) - course project for **PPY (Programming in Python)**, 4th semester, PJWSTK.

---

## Overview

### Problem Statement

Individual investors and finance students lack access to affordable, transparent
portfolio risk tools. Commercial platforms such as Bloomberg Terminal or FactSet
cost thousands of dollars per year. PortfolioSense closes this gap by providing
institutional-quality risk metrics - Value-at-Risk (VaR), Conditional VaR
(CVaR), Sharpe Ratio, maximum drawdown, and efficient-frontier optimisation -
using only free, publicly available market data.

### What PortfolioSense Does

- Ingests historical price data via `yfinance` (no API key required).
- Validates all incoming data with dedicated validators, rejecting malformed
  records early.
- Computes a full suite of risk and performance metrics over any user-defined
  date range.
- Optimises portfolio weights along the mean-variance efficient frontier using
  `scipy`.
- Benchmarks portfolio performance against a chosen index (default: S&P 500).
- Generates an HTML report and exports results to CSV with a single CLI command.

---

## Features

| Feature       | Description                                                              |
| ------------- | ------------------------------------------------------------------------ |
| Risk metrics  | Historical VaR, CVaR, Sharpe, Sortino, Beta, Alpha, Max Drawdown         |
| Optimisation  | Mean-variance efficient frontier, minimum-volatility, maximum-Sharpe     |
| Benchmarking  | Beta and Alpha versus any index ticker                                   |
| Data caching  | Parquet-based disk cache with configurable TTL                           |
| CLI           | Intuitive `typer`-powered commands: `analyze`, `optimize`, `report`      |
| Type safety   | Full type annotations; checked with `mypy`                               |
| Tests         | `pytest` suite including fixtures and parametrised cases                 |

---

## Installation

### Prerequisites

- Python 3.10 or higher
- `pip` and `venv` (bundled with Python)
- Git

### Quick Start

```bash
# 1. Enter the project folder
cd PPY/Project

# 2. Create and activate a virtual environment
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate

# 3. Install dependencies and the package itself (editable mode)
pip install -r requirements.txt
pip install -e .

# 4. Copy the environment template
cp .env.example .env

# 5. Verify the installation
python -m portfoliosense --help
```

### Docker (optional)

```bash
docker build -t portfoliosense .
docker run --rm -v $(pwd)/output:/app/output portfoliosense \
    analyze --tickers AAPL --tickers MSFT --tickers GOOGL \
            --weights 0.4 --weights 0.3 --weights 0.3
```

---

## Usage

### CLI Commands

#### `analyze` - Compute Risk Metrics

```bash
python -m portfoliosense analyze \
    --tickers AAPL --tickers MSFT --tickers GOOGL --tickers AMZN \
    --weights 0.25 --weights 0.25 --weights 0.25 --weights 0.25 \
    --start 2020-01-01 \
    --end   2024-12-31
```

Sample output:

```
PortfolioSense - Risk Report: AAPL · MSFT · GOOGL · AMZN
Period: 2020-01-02 to 2024-12-30 (1258 trading days)
============================================================
Annualised Return    :   18.43 %
Annualised Volatility:   22.17 %
Cumulative Return    :  122.30 %
Sharpe Ratio         :    0.83
Sortino Ratio        :    1.21
Max Drawdown         :  -33.72 %
VaR  (95%, 1-day)    :   -1.84 %
CVaR (95%, 1-day)    :   -2.71 %
VaR  (99%, 1-day)    :   -3.55 %
Beta vs benchmark    :    1.14
Alpha (annualised)   :    2.10 %
```

#### `optimize` - Find the Optimal Portfolio

```bash
python -m portfoliosense optimize \
    --tickers AAPL --tickers MSFT --tickers GOOGL --tickers AMZN --tickers TSLA \
    --objective max-sharpe \
    --start 2021-01-01
```

#### `report` - Generate HTML + CSV Report

```bash
python -m portfoliosense report \
    --tickers AAPL --tickers MSFT --tickers GOOGL \
    --weights 0.4  --weights 0.3  --weights 0.3 \
    --output ./output/report.html
```

### Python API

```python
from portfoliosense.data.fetcher import MarketDataFetcher
from portfoliosense.engine.risk import RiskEngine
from portfoliosense.models.portfolio import Portfolio

fetcher = MarketDataFetcher()
prices = fetcher.get_prices(["AAPL", "MSFT", "GOOGL"], "2022-01-01", "2024-12-31")

portfolio = Portfolio.from_equal_weights(["AAPL", "MSFT", "GOOGL"])

engine = RiskEngine(portfolio=portfolio, prices=prices)
report = engine.compute()

print(f"Sharpe Ratio: {report.sharpe_ratio:.2f}")
print(f"95% VaR:      {report.var_95:.2%}")
```

---

## Architecture

```
Project/
├── src/
│   └── portfoliosense/
│       ├── __init__.py
│       ├── __main__.py          # Entry point: python -m portfoliosense
│       ├── cli/
│       │   └── commands.py      # Typer CLI definitions
│       ├── config/
│       │   └── settings.py      # Pydantic BaseSettings (.env loader)
│       ├── data/
│       │   ├── fetcher.py       # MarketDataFetcher (yfinance)
│       │   ├── cache.py         # ParquetCache with TTL
│       │   └── validators.py    # DataFrame validation rules
│       ├── models/
│       │   ├── portfolio.py     # Portfolio & Position dataclasses
│       │   ├── report.py        # RiskReport output model
│       │   └── exceptions.py    # Domain exception hierarchy
│       ├── engine/
│       │   ├── risk.py          # RiskEngine: VaR, CVaR, Sharpe, drawdown
│       │   ├── optimizer.py     # EfficientFrontierOptimizer (scipy)
│       │   └── analytics.py     # Secondary analytics
│       ├── reporting/
│       │   ├── html_report.py   # Jinja2 HTML report generator
│       │   └── csv_export.py    # CSV export
│       └── templates/
│           └── report.html.j2
├── tests/
│   ├── conftest.py              # Shared pytest fixtures
│   ├── unit/
│   │   ├── test_portfolio.py
│   │   ├── test_risk_engine.py
│   │   ├── test_optimizer.py
│   │   ├── test_validators.py
│   │   ├── test_cache.py
│   │   └── test_reporting.py
│   └── integration/
│       └── test_pipeline.py
├── data/
│   ├── cache/                   # Auto-populated Parquet cache (git-ignored)
│   └── samples/
├── docs/
│   └── metrics_glossary.md
├── output/                      # Generated reports land here (git-ignored)
├── .github/
│   └── workflows/
│       └── ci.yml
├── .env.example
├── .gitignore
├── Dockerfile
├── pyproject.toml
├── requirements.txt
├── LICENSE
└── README.md
```

### Design Principles

- **Single Responsibility** - each module owns exactly one concern (fetching,
  caching, risk computation, reporting).
- **Dependency Inversion** - the `RiskEngine` accepts a plain DataFrame of
  prices; it knows nothing about `yfinance`. Unit tests pass in crafted
  DataFrames instead.
- **Fail Fast** - all external data is validated at the boundary. Malformed
  inputs raise `DataValidationError` before any computation begins.
- **Immutability** - `Portfolio` and `RiskReport` are frozen dataclasses. No
  mutation after construction.

---

## Metrics Glossary

| Metric                | Formula                            | Meaning                                     |
| --------------------- | ---------------------------------- | ------------------------------------------- |
| Annualised Return     | `(1 + mean_daily) ^ 252 - 1`       | Geometric compounded return                 |
| Annualised Volatility | `std_daily * sqrt(252)`            | Daily std scaled to yearly                  |
| Sharpe Ratio          | `(R_p - R_f) / sigma_p`            | Return per unit of total risk               |
| Sortino Ratio         | `(R_p - R_f) / sigma_downside`     | Return per unit of downside risk            |
| Max Drawdown          | `min(P_t / max(P_0..t) - 1)`       | Worst peak-to-trough loss                   |
| VaR (95%)             | 5th percentile of daily returns    | Daily loss not exceeded 95% of the time     |
| CVaR (95%)            | Mean of returns below VaR          | Expected loss in the worst 5% of days       |
| Beta                  | `Cov(R_p, R_m) / Var(R_m)`         | Sensitivity to market moves                 |
| Alpha                 | `R_p - (R_f + beta*(R_m - R_f))`   | Excess return not explained by the market   |

---

## Development

### Running Tests

```bash
pytest tests/ -v --cov=portfoliosense --cov-report=term-missing
```

### Linting and Type Checking

```bash
ruff check src/ tests/
ruff format src/ tests/
mypy src/
```

### Adding a New Metric

1. Add the computation method to `src/portfoliosense/engine/risk.py`.
2. Add the field to `src/portfoliosense/models/report.py`.
3. Expose the field in `RiskReport.to_dict()` and `RiskReport.pretty_print()`.
4. Add a unit test in `tests/unit/test_risk_engine.py`.

---

## License

MIT License. See [LICENSE](LICENSE) for details.

---

## Acknowledgements

- [yfinance](https://github.com/ranaroussi/yfinance) - Yahoo Finance data wrapper.
- [Pandas](https://pandas.pydata.org/) / [NumPy](https://numpy.org/) / [SciPy](https://scipy.org/).
- [Typer](https://typer.tiangolo.com/) - CLI framework.
- [Pydantic](https://docs.pydantic.dev/) - data validation and settings.
