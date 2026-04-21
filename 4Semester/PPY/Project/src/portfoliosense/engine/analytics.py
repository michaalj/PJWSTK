"""Ancillary analytics: correlation, rolling volatility, summary stats."""

from __future__ import annotations

import numpy as np
import pandas as pd

from portfoliosense.config.settings import settings

TRADING_DAYS = settings.trading_days_per_year


class AnalyticsService:
    """Secondary analytics that do not belong in the core RiskEngine.

    These are convenience methods for HTML reports, notebooks, and ad-hoc
    exploration. All methods are pure functions of the price DataFrame.
    """

    def __init__(self, prices: pd.DataFrame) -> None:
        self._prices = prices
        self._returns = prices.pct_change().dropna()

    def correlation_matrix(self) -> pd.DataFrame:
        """Pearson correlation matrix of daily returns."""
        return self._returns.corr()

    def rolling_volatility(self, window: int = 30) -> pd.DataFrame:
        """Annualised rolling volatility per asset."""
        return self._returns.rolling(window=window).std() * np.sqrt(TRADING_DAYS)

    def summary_statistics(self) -> pd.DataFrame:
        """Per-asset summary: annualised mean, vol, min and max daily return."""
        summary = pd.DataFrame(
            {
                "annualised_return": (1 + self._returns.mean()) ** TRADING_DAYS - 1,
                "annualised_volatility": self._returns.std() * np.sqrt(TRADING_DAYS),
                "min_daily_return": self._returns.min(),
                "max_daily_return": self._returns.max(),
            }
        )
        return summary
