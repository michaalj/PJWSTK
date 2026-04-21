"""Typer-powered command line interface.

Three top-level commands are exposed:
  * ``analyze``  - compute and print risk metrics for a given allocation.
  * ``optimize`` - find the efficient frontier (max-Sharpe or min-volatility).
  * ``report``   - generate an HTML report plus a CSV summary.
"""

from __future__ import annotations

import logging
from pathlib import Path

import typer
from rich.console import Console
from rich.table import Table

from portfoliosense.config.settings import settings
from portfoliosense.data.fetcher import MarketDataFetcher
from portfoliosense.engine.optimizer import EfficientFrontierOptimizer
from portfoliosense.engine.risk import RiskEngine
from portfoliosense.models.exceptions import PortfolioSenseError
from portfoliosense.models.portfolio import Portfolio
from portfoliosense.reporting.csv_export import export_report_csv
from portfoliosense.reporting.html_report import HTMLReportGenerator

app = typer.Typer(
    name="portfoliosense",
    help="PortfolioSense — quantitative risk analysis powered by free market data.",
    add_completion=False,
    no_args_is_help=True,
)
console = Console()

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)


def _build_portfolio(tickers: list[str], weights: list[float] | None) -> Portfolio:
    if weights:
        return Portfolio.from_weights(tickers, weights)
    return Portfolio.from_equal_weights(tickers)


@app.command()
def analyze(
    tickers: list[str] = typer.Option(..., "--tickers", "-t", help="Ticker symbols."),
    weights: list[float] | None = typer.Option(
        None, "--weights", "-w", help="Portfolio weights (must sum to 1). Omit for equal weights."
    ),
    start: str = typer.Option("2022-01-01", "--start", "-s", help="Start date YYYY-MM-DD."),
    end: str = typer.Option("2024-12-31", "--end", "-e", help="End date YYYY-MM-DD."),
    benchmark: str = typer.Option(
        settings.benchmark_ticker,
        "--benchmark",
        "-b",
        help="Benchmark ticker for beta/alpha (use empty string to skip).",
    ),
) -> None:
    """Compute and print risk metrics for a portfolio."""
    try:
        portfolio = _build_portfolio(tickers, weights)
        fetcher = MarketDataFetcher()
        prices = fetcher.get_prices(portfolio.tickers, start, end)

        benchmark_prices = None
        if benchmark:
            benchmark_prices = fetcher.get_benchmark(benchmark, start, end)

        engine = RiskEngine(portfolio, prices, benchmark_prices=benchmark_prices)
        report = engine.compute()

        console.print(report.pretty_print())
    except PortfolioSenseError as exc:
        console.print(f"[red]Error:[/red] {exc}")
        raise typer.Exit(code=1) from exc


@app.command()
def optimize(
    tickers: list[str] = typer.Option(..., "--tickers", "-t", help="Ticker symbols."),
    objective: str = typer.Option(
        "max-sharpe", "--objective", "-o", help="max-sharpe or min-volatility."
    ),
    start: str = typer.Option("2022-01-01", "--start", "-s"),
    end: str = typer.Option("2024-12-31", "--end", "-e"),
) -> None:
    """Find the efficient frontier and print the optimal allocation."""
    try:
        fetcher = MarketDataFetcher()
        prices = fetcher.get_prices(tickers, start, end)
        optimizer = EfficientFrontierOptimizer(prices)
        result = optimizer.optimize(objective=objective)  # type: ignore[arg-type]

        table = Table(title=f"Optimal Allocation — {result.objective}")
        table.add_column("Ticker", style="cyan")
        table.add_column("Weight", justify="right", style="magenta")
        for ticker, weight in zip(result.tickers, result.weights, strict=True):
            table.add_row(ticker, f"{weight * 100:.2f} %")
        console.print(table)

        console.print(f"Expected return : {result.expected_return * 100:6.2f} %")
        console.print(f"Volatility      : {result.volatility * 100:6.2f} %")
        console.print(f"Sharpe ratio    : {result.sharpe_ratio:6.2f}")
    except PortfolioSenseError as exc:
        console.print(f"[red]Error:[/red] {exc}")
        raise typer.Exit(code=1) from exc


@app.command()
def report(
    tickers: list[str] = typer.Option(..., "--tickers", "-t"),
    weights: list[float] | None = typer.Option(None, "--weights", "-w"),
    start: str = typer.Option("2022-01-01", "--start", "-s"),
    end: str = typer.Option("2024-12-31", "--end", "-e"),
    benchmark: str = typer.Option(settings.benchmark_ticker, "--benchmark", "-b"),
    output: Path = typer.Option(
        Path("output/report.html"), "--output", "-o", help="HTML report path."
    ),
) -> None:
    """Generate an HTML report plus a CSV summary."""
    try:
        portfolio = _build_portfolio(tickers, weights)
        fetcher = MarketDataFetcher()
        prices = fetcher.get_prices(portfolio.tickers, start, end)
        benchmark_prices = fetcher.get_benchmark(benchmark, start, end) if benchmark else None

        engine = RiskEngine(portfolio, prices, benchmark_prices=benchmark_prices)
        risk_report = engine.compute()

        html_path = HTMLReportGenerator().render(risk_report, output, portfolio=portfolio)
        csv_path = export_report_csv(risk_report, output.with_suffix(".csv"))

        console.print(f"[green]HTML report:[/green] {html_path}")
        console.print(f"[green]CSV summary:[/green] {csv_path}")
    except PortfolioSenseError as exc:
        console.print(f"[red]Error:[/red] {exc}")
        raise typer.Exit(code=1) from exc


@app.command()
def version() -> None:
    """Print the installed version."""
    from portfoliosense import __version__

    console.print(f"PortfolioSense {__version__}")


if __name__ == "__main__":  # pragma: no cover
    app()
