"""End-to-end pipeline test using only synthetic fixtures (no network)."""

from __future__ import annotations

import pandas as pd

from portfoliosense.engine.optimizer import EfficientFrontierOptimizer
from portfoliosense.engine.risk import RiskEngine
from portfoliosense.models.portfolio import Portfolio


def test_full_pipeline_offline(
    sample_prices: pd.DataFrame,
    sample_benchmark_prices: pd.DataFrame,
) -> None:
    """Run the whole pipeline on synthetic data to verify integration.

    1. Build a portfolio.
    2. Compute risk metrics with a benchmark.
    3. Run max-Sharpe optimisation.
    4. Re-evaluate risk with the optimal weights.
    """
    portfolio = Portfolio.from_equal_weights(["AAPL", "MSFT", "GOOGL"])

    engine = RiskEngine(portfolio, sample_prices, benchmark_prices=sample_benchmark_prices)
    base_report = engine.compute()
    assert base_report.num_trading_days > 0

    optimizer = EfficientFrontierOptimizer(sample_prices)
    opt_result = optimizer.optimize("max-sharpe")

    optimised = Portfolio.from_weights(opt_result.tickers, opt_result.weights, name="Optimised")
    opt_engine = RiskEngine(
        optimised, sample_prices, benchmark_prices=sample_benchmark_prices
    )
    opt_report = opt_engine.compute()

    # The optimiser targets Sharpe; optimised Sharpe should not be worse than equal weight.
    assert opt_report.sharpe_ratio >= base_report.sharpe_ratio - 1e-6
