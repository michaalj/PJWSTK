"""Unit tests for :class:`EfficientFrontierOptimizer`."""

from __future__ import annotations

import pandas as pd
import pytest

from portfoliosense.engine.optimizer import EfficientFrontierOptimizer
from portfoliosense.models.exceptions import OptimizationError


class TestEfficientFrontierOptimizer:
    def test_max_sharpe_weights_sum_to_one(self, sample_prices: pd.DataFrame) -> None:
        optimizer = EfficientFrontierOptimizer(sample_prices)
        result = optimizer.optimize("max-sharpe")
        assert abs(sum(result.weights) - 1.0) < 1e-4

    def test_min_volatility_weights_sum_to_one(self, sample_prices: pd.DataFrame) -> None:
        optimizer = EfficientFrontierOptimizer(sample_prices)
        result = optimizer.optimize("min-volatility")
        assert abs(sum(result.weights) - 1.0) < 1e-4

    def test_weights_are_non_negative(self, sample_prices: pd.DataFrame) -> None:
        optimizer = EfficientFrontierOptimizer(sample_prices)
        result = optimizer.optimize("max-sharpe")
        assert all(w >= -1e-6 for w in result.weights)

    def test_min_vol_has_lower_vol_than_max_sharpe(
        self, sample_prices: pd.DataFrame
    ) -> None:
        optimizer = EfficientFrontierOptimizer(sample_prices)
        mv = optimizer.optimize("min-volatility")
        ms = optimizer.optimize("max-sharpe")
        assert mv.volatility <= ms.volatility + 1e-6

    def test_single_asset_raises(self) -> None:
        df = pd.DataFrame(
            {"AAPL": [100.0] * 100},
            index=pd.bdate_range("2023-01-01", periods=100),
        )
        with pytest.raises(OptimizationError, match="at least two assets"):
            EfficientFrontierOptimizer(df)

    def test_efficient_frontier_returns_dataframe(
        self, sample_prices: pd.DataFrame
    ) -> None:
        optimizer = EfficientFrontierOptimizer(sample_prices)
        frontier = optimizer.efficient_frontier(n_points=10)
        assert isinstance(frontier, pd.DataFrame)
        assert "expected_return" in frontier.columns
        assert "volatility" in frontier.columns
