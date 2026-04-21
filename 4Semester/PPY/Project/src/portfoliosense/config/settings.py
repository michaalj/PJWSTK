"""Centralised configuration via Pydantic BaseSettings.

Every value can be overridden by an environment variable or a ``.env``
entry. Import the module-level ``settings`` singleton everywhere instead
of re-instantiating ``Settings`` in multiple places.
"""

from __future__ import annotations

from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application-wide configuration loaded from the environment."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # API keys (optional; yfinance needs none)
    alpha_vantage_api_key: str = ""

    # Cache
    cache_dir: Path = Path("data/cache")
    cache_ttl_hours: int = 24

    # Risk defaults
    confidence_level: float = 0.95
    risk_free_rate: float = 0.04  # 4% annualised (U.S. T-bill proxy)
    trading_days_per_year: int = 252

    # Benchmark ticker used by the CLI and reports
    benchmark_ticker: str = "^GSPC"  # S&P 500

    # Reporting
    output_dir: Path = Path("output")
    report_template: str = "default"


# Module-level singleton. Import this rather than re-constructing Settings().
settings = Settings()
