"""Jinja2 HTML report generator."""

from __future__ import annotations

import logging
from datetime import datetime
from pathlib import Path

from jinja2 import Environment, FileSystemLoader, select_autoescape

from portfoliosense import __version__
from portfoliosense.models.portfolio import Portfolio
from portfoliosense.models.report import RiskReport

logger = logging.getLogger(__name__)

_TEMPLATE_DIR = Path(__file__).parent.parent / "templates"


class HTMLReportGenerator:
    """Render a :class:`RiskReport` to a standalone HTML file."""

    def __init__(self, template_dir: Path | None = None) -> None:
        self._env = Environment(
            loader=FileSystemLoader(str(template_dir or _TEMPLATE_DIR)),
            autoescape=select_autoescape(["html"]),
        )

    def render(
        self,
        report: RiskReport,
        output_path: str | Path,
        portfolio: Portfolio | None = None,
    ) -> Path:
        """Render the report and write it to ``output_path``."""
        template = self._env.get_template("report.html.j2")
        html = template.render(
            report=report,
            positions=portfolio.positions if portfolio else None,
            version=__version__,
            generated_at=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        )
        path = Path(output_path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(html, encoding="utf-8")
        logger.info("Wrote HTML report to %s", path)
        return path.resolve()
