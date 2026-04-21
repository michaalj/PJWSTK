"""Domain-specific exception hierarchy.

Never raise generic ``Exception``. All errors thrown by PortfolioSense
inherit from :class:`PortfolioSenseError`, so callers can catch the whole
family with a single ``except`` clause.
"""

from __future__ import annotations


class PortfolioSenseError(Exception):
    """Base class for all PortfolioSense errors."""


class DataValidationError(PortfolioSenseError):
    """Raised when incoming market data fails schema validation."""


class PortfolioValidationError(PortfolioSenseError):
    """Raised when Portfolio construction constraints are violated."""


class OptimizationError(PortfolioSenseError):
    """Raised when the optimizer fails to find a feasible solution."""


class CacheError(PortfolioSenseError):
    """Raised on unexpected disk-cache read/write failures."""
