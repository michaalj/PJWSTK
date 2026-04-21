"""RiskEngine - the computational heart of PortfolioSense.

Design notes:
  * Accepts a Portfolio and a :class:`pandas.DataFrame` of prices via the
    constructor.
  * Has NO knowledge of where the data came from (no yfinance import
    here). This enables trivial unit testing - just pass in a crafted
    DataFrame.
  * All helper methods return plain floats; final assembly is in
    :meth:`compute`.
"""

from __future__ import annotations

import logging

import numpy as np
import pandas as pd

from portfoliosense.config.settings import settings
from portfoliosense.models.portfolio import Portfolio
from portfoliosense.models.report import RiskReport

logger = logging.getLogger(__name__)

TRADING_DAYS = settings.trading_days_per_year
RISK_FREE_RATE_DAILY = settings.risk_free_rate / TRADING_DAYS


class RiskEngine:
    """Computes a full suite of risk and performance metrics for a portfolio.

    Args:
        portfolio: Validated :class:`Portfolio` domain object.
        prices: DataFrame of adjusted-close prices. Index: DatetimeIndex.
            Columns: ticker symbols.
        benchmark_prices: Optional single-column DataFrame for the
            benchmark (used for Beta and Alpha). Defaults to ``None``, in
            which case Beta and Alpha are left as zero sentinels.
    """

    def __init__(
        self,
        portfolio: Portfolio,
        prices: pd.DataFrame,
        benchmark_prices: pd.DataFrame | None = None,
    ) -> None:
        self._portfolio = portfolio
        self._prices = prices[portfolio.tickers]
        self._benchmark = benchmark_prices
        self._weights = np.array(portfolio.weights)
        self._returns: pd.Series = self._compute_portfolio_returns()

    # Public API -------------------------------------------------------

    def compute(self) -> RiskReport:
        """Run every metric and return a populated :class:`RiskReport`."""
        logger.info("Computing risk metrics for '%s'", self._portfolio.name)

        ann_return = self._annualised_return()
        ann_vol = self._annualised_volatility()
        beta, alpha = self._compute_beta_alpha()

        return RiskReport(
            portfolio_name=self._portfolio.name,
            start_date=self._prices.index[0].date(),
            end_date=self._prices.index[-1].date(),
            num_trading_days=len(self._returns),
            annualised_return=ann_return,
            annualised_volatility=ann_vol,
            cumulative_return=self._cumulative_return(),
            sharpe_ratio=self._sharpe_ratio(ann_return, ann_vol),
            sortino_ratio=self._sortino_ratio(ann_return),
            max_drawdown=self._max_drawdown(),
            var_95=self._historical_var(confidence=0.95),
            cvar_95=self._historical_cvar(confidence=0.95),
            var_99=self._historical_var(confidence=0.99),
            beta=beta,
            alpha=alpha,
        )

    @property
    def returns(self) -> pd.Series:
        """Daily portfolio returns (read-only accessor for callers/tests)."""
        return self._returns.copy()

    # Private helpers --------------------------------------------------

    def _compute_portfolio_returns(self) -> pd.Series:
        """Combine asset returns into a single weighted return series."""
        asset_returns = self._prices.pct_change().dropna()
        return asset_returns.dot(self._weights)

    def _annualised_return(self) -> float:
        mean_daily = self._returns.mean()
        return float((1 + mean_daily) ** TRADING_DAYS - 1)

    def _annualised_volatility(self) -> float:
        return float(self._returns.std() * np.sqrt(TRADING_DAYS))

    def _cumulative_return(self) -> float:
        return float((1 + self._returns).prod() - 1)

    def _sharpe_ratio(self, ann_return: float, ann_vol: float) -> float:
        """Classic Sharpe: (annualised return - risk-free) / annualised vol."""
        if ann_vol == 0:
            return 0.0
        return float((ann_return - settings.risk_free_rate) / ann_vol)

    def _sortino_ratio(self, ann_return: float) -> float:
        """Sortino ratio: penalises only downside deviation."""
        downside_returns = self._returns[self._returns < RISK_FREE_RATE_DAILY]
        if len(downside_returns) == 0:
            return float("inf")
        downside_std = float(downside_returns.std() * np.sqrt(TRADING_DAYS))
        if downside_std == 0:
            return float("inf")
        return float((ann_return - settings.risk_free_rate) / downside_std)

    def _max_drawdown(self) -> float:
        """Largest peak-to-trough percentage decline in cumulative wealth."""
        cumulative_wealth = (1 + self._returns).cumprod()
        rolling_peak = cumulative_wealth.cummax()
        drawdowns = cumulative_wealth / rolling_peak - 1
        return float(drawdowns.min())

    def _historical_var(self, confidence: float = 0.95) -> float:
        """Historical (non-parametric) Value-at-Risk.

        Returns a negative number representing the loss. For example,
        ``-0.0184`` means "on 95% of days we do not lose more than 1.84%".
        """
        return float(np.percentile(self._returns, (1 - confidence) * 100))

    def _historical_cvar(self, confidence: float = 0.95) -> float:
        """Conditional VaR (Expected Shortfall): mean of the tail."""
        var = self._historical_var(confidence)
        tail_returns = self._returns[self._returns <= var]
        return float(tail_returns.mean()) if len(tail_returns) > 0 else var

    def _compute_beta_alpha(self) -> tuple[float, float]:
        """Compute Beta and Alpha versus benchmark, if one was supplied."""
        if self._benchmark is None:
            return 0.0, 0.0

        bench_returns = self._benchmark.squeeze().pct_change().dropna()
        aligned_portfolio, aligned_bench = self._returns.align(bench_returns, join="inner")

        if len(aligned_portfolio) < 30:
            logger.warning(
                "Fewer than 30 overlapping days between portfolio and benchmark; "
                "Beta/Alpha may be unreliable."
            )
            return 0.0, 0.0

        cov_matrix = np.cov(aligned_portfolio, aligned_bench)
        bench_var = cov_matrix[1, 1]
        if bench_var == 0:
            return 0.0, 0.0
        beta = float(cov_matrix[0, 1] / bench_var)

        bench_ann_return = float((1 + aligned_bench.mean()) ** TRADING_DAYS - 1)
        port_ann_return = self._annualised_return()
        alpha = float(
            port_ann_return
            - (settings.risk_free_rate + beta * (bench_ann_return - settings.risk_free_rate))
        )
        return beta, alpha
