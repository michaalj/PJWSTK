"""Unit tests for the Portfolio and Position domain models."""

from __future__ import annotations

import pytest

from portfoliosense.models.exceptions import PortfolioValidationError
from portfoliosense.models.portfolio import Portfolio, Position


class TestPosition:
    def test_valid_position(self) -> None:
        pos = Position(ticker="AAPL", weight=0.5)
        assert pos.ticker == "AAPL"
        assert pos.weight == 0.5

    def test_weight_zero_raises(self) -> None:
        with pytest.raises(PortfolioValidationError, match="Weight for"):
            Position(ticker="AAPL", weight=0.0)

    def test_weight_above_one_raises(self) -> None:
        with pytest.raises(PortfolioValidationError):
            Position(ticker="AAPL", weight=1.5)

    def test_weight_negative_raises(self) -> None:
        with pytest.raises(PortfolioValidationError):
            Position(ticker="AAPL", weight=-0.1)

    def test_empty_ticker_raises(self) -> None:
        with pytest.raises(PortfolioValidationError, match="empty"):
            Position(ticker="", weight=0.5)

    def test_whitespace_ticker_raises(self) -> None:
        with pytest.raises(PortfolioValidationError, match="empty"):
            Position(ticker="   ", weight=0.5)


class TestPortfolio:
    def test_equal_weights_sum_to_one(self) -> None:
        p = Portfolio.from_equal_weights(["A", "B", "C", "D"])
        assert abs(sum(p.weights) - 1.0) < 1e-9

    def test_custom_weights_sum_to_one(self) -> None:
        p = Portfolio.from_weights(["A", "B"], [0.6, 0.4])
        assert abs(sum(p.weights) - 1.0) < 1e-9

    def test_tickers_are_uppercased(self) -> None:
        p = Portfolio.from_weights(["aapl", "msft"], [0.5, 0.5])
        assert p.tickers == ["AAPL", "MSFT"]

    def test_mismatched_lengths_raise(self) -> None:
        with pytest.raises(PortfolioValidationError, match="same length"):
            Portfolio.from_weights(["A", "B", "C"], [0.5, 0.5])

    def test_weights_not_summing_to_one_raise(self) -> None:
        with pytest.raises(PortfolioValidationError, match="sum to 1.0"):
            Portfolio.from_weights(["A", "B"], [0.3, 0.3])

    def test_empty_tickers_raise(self) -> None:
        with pytest.raises(PortfolioValidationError, match="zero tickers"):
            Portfolio.from_equal_weights([])

    def test_portfolio_is_immutable(self) -> None:
        p = Portfolio.from_equal_weights(["AAPL"])
        with pytest.raises(Exception):  # FrozenInstanceError
            p.name = "Changed"  # type: ignore[misc]

    def test_len(self) -> None:
        p = Portfolio.from_equal_weights(["A", "B", "C"])
        assert len(p) == 3

    @pytest.mark.parametrize("n", [1, 2, 5, 10, 20])
    def test_equal_weights_various_sizes(self, n: int) -> None:
        tickers = [f"T{i}" for i in range(n)]
        p = Portfolio.from_equal_weights(tickers)
        assert len(p.positions) == n
        assert abs(sum(p.weights) - 1.0) < 1e-9
