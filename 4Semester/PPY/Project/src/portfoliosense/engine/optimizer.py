"""Mean-variance efficient-frontier optimizer.

Uses :mod:`scipy.optimize` to solve two canonical problems:
  * **Maximum Sharpe** - the tangency portfolio.
  * **Minimum Volatility** - the left-most point of the efficient frontier.

All weights are constrained to be long-only (``0 <= w_i <= 1``) and sum
to 1. Short selling and leverage are intentionally excluded to keep the
toolkit accessible to retail investors.
"""

from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Literal

import numpy as np
import pandas as pd
from scipy.optimize import minimize

from portfoliosense.config.settings import settings
from portfoliosense.models.exceptions import OptimizationError

logger = logging.getLogger(__name__)

TRADING_DAYS = settings.trading_days_per_year


@dataclass(frozen=True)
class OptimizationResult:
    """Output of a single optimisation run."""

    tickers: list[str]
    weights: list[float]
    expected_return: float
    volatility: float
    sharpe_ratio: float
    objective: str


Objective = Literal["max-sharpe", "min-volatility"]


class EfficientFrontierOptimizer:
    """Mean-variance optimizer backed by scipy's SLSQP solver.

    Args:
        prices: DataFrame of adjusted-close prices (one column per
            ticker, :class:`DatetimeIndex` on rows).
    """

    def __init__(self, prices: pd.DataFrame) -> None:
        if prices.shape[1] < 2:
            raise OptimizationError("Need at least two assets to optimise a portfolio.")
        self._tickers = list(prices.columns)
        self._returns = prices.pct_change().dropna()
        self._mean_returns = self._returns.mean() * TRADING_DAYS
        self._cov_matrix = self._returns.cov() * TRADING_DAYS

    # Public API -------------------------------------------------------

    def optimize(self, objective: Objective = "max-sharpe") -> OptimizationResult:
        """Run the requested optimisation and return the best weights."""
        if objective == "max-sharpe":
            weights = self._solve_max_sharpe()
        elif objective == "min-volatility":
            weights = self._solve_min_volatility()
        else:  # pragma: no cover - guarded by Literal typing
            raise OptimizationError(f"Unknown objective: {objective}")

        exp_return, vol, sharpe = self._portfolio_performance(weights)
        return OptimizationResult(
            tickers=self._tickers,
            weights=[float(w) for w in weights],
            expected_return=float(exp_return),
            volatility=float(vol),
            sharpe_ratio=float(sharpe),
            objective=objective,
        )

    def efficient_frontier(self, n_points: int = 25) -> pd.DataFrame:
        """Compute ``n_points`` portfolios along the efficient frontier."""
        min_ret = float(self._mean_returns.min())
        max_ret = float(self._mean_returns.max())
        targets = np.linspace(min_ret, max_ret, n_points)
        rows: list[dict[str, float]] = []
        for target in targets:
            try:
                weights = self._solve_min_volatility_for_target(target)
                exp_return, vol, sharpe = self._portfolio_performance(weights)
                rows.append(
                    {
                        "target_return": float(target),
                        "expected_return": float(exp_return),
                        "volatility": float(vol),
                        "sharpe_ratio": float(sharpe),
                    }
                )
            except OptimizationError:
                logger.debug("Skipping infeasible target return %.4f", target)
        return pd.DataFrame(rows)

    # Internal solvers -------------------------------------------------

    def _portfolio_performance(
        self, weights: np.ndarray
    ) -> tuple[float, float, float]:
        exp_return = float(np.dot(weights, self._mean_returns))
        variance = float(weights.T @ self._cov_matrix.values @ weights)
        vol = float(np.sqrt(variance))
        sharpe = (exp_return - settings.risk_free_rate) / vol if vol > 0 else 0.0
        return exp_return, vol, sharpe

    def _solve_max_sharpe(self) -> np.ndarray:
        n = len(self._tickers)

        def neg_sharpe(weights: np.ndarray) -> float:
            _, _, sharpe = self._portfolio_performance(weights)
            return -sharpe

        result = minimize(
            neg_sharpe,
            x0=np.ones(n) / n,
            method="SLSQP",
            bounds=[(0.0, 1.0)] * n,
            constraints=[{"type": "eq", "fun": lambda w: np.sum(w) - 1.0}],
            options={"ftol": 1e-9, "maxiter": 200},
        )
        if not result.success:
            raise OptimizationError(f"Max-Sharpe optimisation failed: {result.message}")
        return np.asarray(result.x)

    def _solve_min_volatility(self) -> np.ndarray:
        n = len(self._tickers)

        def variance(weights: np.ndarray) -> float:
            return float(weights.T @ self._cov_matrix.values @ weights)

        result = minimize(
            variance,
            x0=np.ones(n) / n,
            method="SLSQP",
            bounds=[(0.0, 1.0)] * n,
            constraints=[{"type": "eq", "fun": lambda w: np.sum(w) - 1.0}],
            options={"ftol": 1e-9, "maxiter": 200},
        )
        if not result.success:
            raise OptimizationError(f"Min-volatility optimisation failed: {result.message}")
        return np.asarray(result.x)

    def _solve_min_volatility_for_target(self, target_return: float) -> np.ndarray:
        n = len(self._tickers)

        def variance(weights: np.ndarray) -> float:
            return float(weights.T @ self._cov_matrix.values @ weights)

        constraints = [
            {"type": "eq", "fun": lambda w: np.sum(w) - 1.0},
            {
                "type": "eq",
                "fun": lambda w, t=target_return: float(np.dot(w, self._mean_returns) - t),
            },
        ]
        result = minimize(
            variance,
            x0=np.ones(n) / n,
            method="SLSQP",
            bounds=[(0.0, 1.0)] * n,
            constraints=constraints,
            options={"ftol": 1e-9, "maxiter": 200},
        )
        if not result.success:
            raise OptimizationError(
                f"No feasible portfolio for target return {target_return:.4f}"
            )
        return np.asarray(result.x)
