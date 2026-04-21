"""Unit tests for :class:`RiskEngine`.

All tests use the ``sample_prices`` fixture - no network calls.
"""

from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from portfoliosense.engine.risk import RiskEngine
from portfoliosense.models.portfolio import Portfolio


class TestRiskEngine:
    def test_compute_returns_risk_report(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        assert report.portfolio_name == "AAPL · MSFT · GOOGL (EW)"
        assert report.num_trading_days > 0

    def test_var_is_negative(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        """VaR represents a loss - it must be a negative number."""
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        assert report.var_95 < 0, "VaR should be negative (it's a loss)"
        assert report.cvar_95 < 0, "CVaR should be negative"
        assert report.cvar_95 <= report.var_95, "CVaR must be <= VaR"

    def test_max_drawdown_is_non_positive(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        assert report.max_drawdown <= 0

    def test_annualised_volatility_is_positive(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        assert report.annualised_volatility > 0

    def test_sharpe_ratio_sign_matches_excess_return(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        excess = report.annualised_return - 0.04  # default risk_free_rate
        assert np.sign(report.sharpe_ratio) == np.sign(excess)

    @pytest.mark.parametrize("confidence", [0.95, 0.99])
    def test_higher_confidence_yields_lower_var(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
        confidence: float,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        var_high = engine._historical_var(confidence=confidence)
        var_low = engine._historical_var(confidence=confidence - 0.05)
        assert var_high <= var_low

    def test_to_dict_serialisation(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        d = report.to_dict()
        assert "sharpe_ratio" in d
        assert "var_95_pct" in d
        assert isinstance(d["trading_days"], int)

    def test_beta_alpha_with_benchmark(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
        sample_benchmark_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(
            equal_weight_portfolio,
            sample_prices,
            benchmark_prices=sample_benchmark_prices,
        )
        report = engine.compute()
        assert report.beta != 0.0

    def test_beta_alpha_zero_without_benchmark(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        assert report.beta == 0.0
        assert report.alpha == 0.0

    def test_pretty_print_contains_key_metrics(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        text = report.pretty_print()
        assert "Sharpe" in text
        assert "VaR" in text
        assert "Drawdown" in text
