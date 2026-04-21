"""Output model for the full risk report.

Using a frozen dataclass keeps results read-only and easily serialisable
to CSV / JSON / HTML.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date


@dataclass(frozen=True)
class RiskReport:
    """The complete output of :meth:`RiskEngine.compute`.

    All percentage figures are expressed as decimals
    (e.g. ``0.18`` means 18%).
    """

    portfolio_name: str
    start_date: date
    end_date: date
    num_trading_days: int

    # Return and volatility
    annualised_return: float
    annualised_volatility: float
    cumulative_return: float

    # Risk-adjusted metrics
    sharpe_ratio: float
    sortino_ratio: float
    max_drawdown: float

    # Tail-risk
    var_95: float  # 1-day VaR at 95% confidence
    cvar_95: float  # 1-day CVaR at 95% confidence
    var_99: float  # 1-day VaR at 99% confidence

    # Market sensitivity
    beta: float
    alpha: float

    def to_dict(self) -> dict[str, object]:
        """Serialise to a plain dictionary for CSV export."""
        return {
            "portfolio_name": self.portfolio_name,
            "start_date": str(self.start_date),
            "end_date": str(self.end_date),
            "trading_days": self.num_trading_days,
            "annualised_return_pct": round(self.annualised_return * 100, 4),
            "annualised_volatility_pct": round(self.annualised_volatility * 100, 4),
            "cumulative_return_pct": round(self.cumulative_return * 100, 4),
            "sharpe_ratio": round(self.sharpe_ratio, 4),
            "sortino_ratio": round(self.sortino_ratio, 4),
            "max_drawdown_pct": round(self.max_drawdown * 100, 4),
            "var_95_pct": round(self.var_95 * 100, 4),
            "cvar_95_pct": round(self.cvar_95 * 100, 4),
            "var_99_pct": round(self.var_99 * 100, 4),
            "beta": round(self.beta, 4),
            "alpha_pct": round(self.alpha * 100, 4),
        }

    def pretty_print(self) -> str:
        """Return a human-readable, plain-text summary."""
        lines = [
            f"PortfolioSense — Risk Report: {self.portfolio_name}",
            f"Period: {self.start_date} to {self.end_date} "
            f"({self.num_trading_days} trading days)",
            "=" * 60,
            f"Annualised Return    : {self.annualised_return * 100:>8.2f} %",
            f"Annualised Volatility: {self.annualised_volatility * 100:>8.2f} %",
            f"Cumulative Return    : {self.cumulative_return * 100:>8.2f} %",
            f"Sharpe Ratio         : {self.sharpe_ratio:>8.2f}",
            f"Sortino Ratio        : {self.sortino_ratio:>8.2f}",
            f"Max Drawdown         : {self.max_drawdown * 100:>8.2f} %",
            f"VaR  (95%, 1-day)    : {self.var_95 * 100:>8.2f} %",
            f"CVaR (95%, 1-day)    : {self.cvar_95 * 100:>8.2f} %",
            f"VaR  (99%, 1-day)    : {self.var_99 * 100:>8.2f} %",
            f"Beta vs benchmark    : {self.beta:>8.2f}",
            f"Alpha (annualised)   : {self.alpha * 100:>8.2f} %",
        ]
        return "\n".join(lines)
