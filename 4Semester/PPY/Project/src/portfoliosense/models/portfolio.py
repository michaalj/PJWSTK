"""Immutable domain models representing a portfolio of positions.

Using ``@dataclass(frozen=True)`` enforces immutability after construction:
once a Portfolio exists, nothing can silently change it from another module.
"""

from __future__ import annotations

from dataclasses import dataclass

from portfoliosense.models.exceptions import PortfolioValidationError


@dataclass(frozen=True)
class Position:
    """A single holding: one ticker and its portfolio weight.

    Attributes:
        ticker: Stock symbol, e.g. ``"AAPL"``. Stored uppercase.
        weight: Decimal fraction in (0, 1]. ``0.25`` means 25%.
    """

    ticker: str
    weight: float

    def __post_init__(self) -> None:
        if not (0.0 < self.weight <= 1.0):
            raise PortfolioValidationError(
                f"Weight for {self.ticker} must be in (0, 1], got {self.weight}"
            )
        if not self.ticker.strip():
            raise PortfolioValidationError("Ticker symbol cannot be empty.")


@dataclass(frozen=True)
class Portfolio:
    """An immutable collection of positions whose weights sum to 1.0.

    Construct via the factory class methods rather than the default
    constructor; they do all the validation for you::

        Portfolio.from_weights(["AAPL", "MSFT"], [0.6, 0.4])
        Portfolio.from_equal_weights(["AAPL", "MSFT", "GOOGL"])
    """

    positions: tuple[Position, ...]
    name: str = "Portfolio"

    def __post_init__(self) -> None:
        total = sum(p.weight for p in self.positions)
        if abs(total - 1.0) > 1e-6:
            raise PortfolioValidationError(
                f"Weights must sum to 1.0, got {total:.6f}. "
                "Check your inputs and try again."
            )

    @classmethod
    def from_weights(
        cls,
        tickers: list[str],
        weights: list[float],
        name: str | None = None,
    ) -> Portfolio:
        """Construct from parallel lists of tickers and decimal weights."""
        if len(tickers) != len(weights):
            raise PortfolioValidationError(
                f"Got {len(tickers)} tickers but {len(weights)} weights. "
                "Lists must be the same length."
            )
        positions = tuple(
            Position(ticker=t.upper(), weight=w) for t, w in zip(tickers, weights, strict=True)
        )
        resolved_name = name if name is not None else " · ".join(t.upper() for t in tickers)
        return cls(positions=positions, name=resolved_name)

    @classmethod
    def from_equal_weights(
        cls,
        tickers: list[str],
        name: str | None = None,
    ) -> Portfolio:
        """Convenience factory: split weight evenly across all tickers."""
        n = len(tickers)
        if n == 0:
            raise PortfolioValidationError("Cannot build a portfolio with zero tickers.")
        w = round(1.0 / n, 10)
        # The last weight absorbs any floating-point drift so the sum is exactly 1.
        weights = [w] * (n - 1) + [round(1.0 - w * (n - 1), 10)]
        resolved_name = name if name is not None else " · ".join(t.upper() for t in tickers) + " (EW)"
        return cls.from_weights(tickers, weights, name=resolved_name)

    @property
    def tickers(self) -> list[str]:
        """Return the list of tickers in insertion order."""
        return [p.ticker for p in self.positions]

    @property
    def weights(self) -> list[float]:
        """Return the list of weights in insertion order."""
        return [p.weight for p in self.positions]

    def __len__(self) -> int:
        return len(self.positions)
