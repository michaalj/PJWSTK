"""Unit tests for the data validation layer."""

from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from portfoliosense.data.validators import validate_price_dataframe
from portfoliosense.models.exceptions import DataValidationError


def _make_df(n_rows: int = 60, tickers: list[str] | None = None) -> pd.DataFrame:
    if tickers is None:
        tickers = ["AAPL", "MSFT"]
    index = pd.bdate_range("2023-01-01", periods=n_rows)
    data = {t: np.random.default_rng(99).uniform(100, 200, n_rows) for t in tickers}
    return pd.DataFrame(data, index=index)


class TestValidatePriceDataframe:
    def test_valid_df_passes(self) -> None:
        df = _make_df()
        result = validate_price_dataframe(df, ["AAPL", "MSFT"])
        assert "AAPL" in result.columns

    def test_missing_ticker_raises(self) -> None:
        df = _make_df(tickers=["AAPL"])
        with pytest.raises(DataValidationError, match="missing for tickers"):
            validate_price_dataframe(df, ["AAPL", "MSFT"])

    def test_all_nan_column_raises(self) -> None:
        df = _make_df()
        df["AAPL"] = np.nan
        with pytest.raises(DataValidationError, match="All prices are NaN"):
            validate_price_dataframe(df, ["AAPL", "MSFT"])

    def test_too_few_rows_raises(self) -> None:
        df = _make_df(n_rows=10)
        with pytest.raises(DataValidationError, match="at least 30"):
            validate_price_dataframe(df, ["AAPL", "MSFT"])

    def test_non_datetime_index_raises(self) -> None:
        df = _make_df()
        df.index = pd.Index(range(len(df)))
        with pytest.raises(DataValidationError, match="DatetimeIndex"):
            validate_price_dataframe(df, ["AAPL", "MSFT"])

    def test_isolated_nan_is_filled(self) -> None:
        df = _make_df()
        df.iloc[5, 0] = np.nan
        result = validate_price_dataframe(df, ["AAPL", "MSFT"])
        assert not result.isna().any().any()
