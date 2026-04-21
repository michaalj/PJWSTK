"""Unit tests for the reporting layer."""

from __future__ import annotations

from pathlib import Path

import pandas as pd

from portfoliosense.engine.risk import RiskEngine
from portfoliosense.models.portfolio import Portfolio
from portfoliosense.reporting.csv_export import export_report_csv
from portfoliosense.reporting.html_report import HTMLReportGenerator


class TestReporting:
    def test_csv_export_creates_file(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
        tmp_path: Path,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        csv_path = export_report_csv(report, tmp_path / "report.csv")
        assert csv_path.exists()
        loaded = pd.read_csv(csv_path)
        assert "sharpe_ratio" in loaded.columns

    def test_html_report_is_generated(
        self,
        equal_weight_portfolio: Portfolio,
        sample_prices: pd.DataFrame,
        tmp_path: Path,
    ) -> None:
        engine = RiskEngine(equal_weight_portfolio, sample_prices)
        report = engine.compute()
        generator = HTMLReportGenerator()
        html_path = generator.render(
            report,
            tmp_path / "report.html",
            portfolio=equal_weight_portfolio,
        )
        assert html_path.exists()
        content = html_path.read_text(encoding="utf-8")
        assert "<html" in content.lower()
        assert "Sharpe" in content
        assert equal_weight_portfolio.name in content
