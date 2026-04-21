"""Shared pytest fixtures - imported automatically by all test modules."""

from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from portfoliosense.models.portfolio import Portfolio


@pytest.fixture()
def sample_prices() -> pd.DataFrame:
    """A small, deterministic DataFrame of daily closing prices.

    Uses a seeded geometric random walk so results are reproducible and
    the test suite never needs a network connection.
    """
    rng = np.random.default_rng(seed=42)
    n_days = 252
    tickers = ["AAPL", "MSFT", "GOOGL"]

    price_data: dict[str, np.ndarray] = {}
    for ticker in tickers:
        daily_returns = rng.normal(loc=0.0005, scale=0.015, size=n_days)
        prices = 100 * np.cumprod(1 + daily_returns)
        price_data[ticker] = prices

    index = pd.bdate_range(start="2023-01-02", periods=n_days, freq="B")
    return pd.DataFrame(price_data, index=index)


@pytest.fixture()
def sample_benchmark_prices() -> pd.DataFrame:
    """Deterministic benchmark price series."""
    rng = np.random.default_rng(seed=7)
    n_days = 252
    daily_returns = rng.normal(loc=0.0004, scale=0.012, size=n_days)
    prices = 4000 * np.cumprod(1 + daily_returns)
    index = pd.bdate_range(start="2023-01-02", periods=n_days, freq="B")
    return pd.DataFrame({"^GSPC": prices}, index=index)


@pytest.fixture()
def equal_weight_portfolio() -> Portfolio:
    """Three-asset equal-weight portfolio."""
    return Portfolio.from_equal_weights(["AAPL", "MSFT", "GOOGL"])


@pytest.fixture()
def custom_weight_portfolio() -> Portfolio:
    """Portfolio with user-specified weights."""
    return Portfolio.from_weights(
        tickers=["AAPL", "MSFT", "GOOGL"],
        weights=[0.50, 0.30, 0.20],
        name="Custom Portfolio",
    )
