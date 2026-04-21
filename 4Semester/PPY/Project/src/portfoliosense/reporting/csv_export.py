"""CSV export for the :class:`RiskReport` output model."""

from __future__ import annotations

import logging
from pathlib import Path

import pandas as pd

from portfoliosense.models.report import RiskReport

logger = logging.getLogger(__name__)


def export_report_csv(report: RiskReport, path: str | Path) -> Path:
    """Write a :class:`RiskReport` as a single-row CSV.

    Returns the absolute path to the file that was written.
    """
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    pd.DataFrame([report.to_dict()]).to_csv(path, index=False)
    logger.info("Wrote CSV report to %s", path)
    return path.resolve()
