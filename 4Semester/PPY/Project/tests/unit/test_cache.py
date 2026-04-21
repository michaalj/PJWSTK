"""Unit tests for :class:`ParquetCache`."""

from __future__ import annotations

import time
from pathlib import Path

import pandas as pd

from portfoliosense.data.cache import ParquetCache


def _sample_df() -> pd.DataFrame:
    return pd.DataFrame(
        {"AAPL": [100.0, 101.0, 102.0]},
        index=pd.bdate_range("2023-01-01", periods=3),
    )


class TestParquetCache:
    def test_set_and_get_roundtrip(self, tmp_path: Path) -> None:
        cache = ParquetCache(cache_dir=tmp_path)
        df = _sample_df()
        cache.set("test-key", df)
        loaded = cache.get("test-key")
        assert loaded is not None
        pd.testing.assert_frame_equal(loaded, df, check_freq=False)

    def test_get_missing_key_returns_none(self, tmp_path: Path) -> None:
        cache = ParquetCache(cache_dir=tmp_path)
        assert cache.get("nonexistent") is None

    def test_stale_entries_return_none(self, tmp_path: Path) -> None:
        cache = ParquetCache(ttl_hours=0, cache_dir=tmp_path)
        cache.set("stale-key", _sample_df())
        time.sleep(0.01)
        assert cache.get("stale-key") is None

    def test_invalidate_removes_entry(self, tmp_path: Path) -> None:
        cache = ParquetCache(cache_dir=tmp_path)
        cache.set("key", _sample_df())
        cache.invalidate("key")
        assert cache.get("key") is None

    def test_clear_removes_all_files(self, tmp_path: Path) -> None:
        cache = ParquetCache(cache_dir=tmp_path)
        cache.set("k1", _sample_df())
        cache.set("k2", _sample_df())
        count = cache.clear()
        assert count == 2
