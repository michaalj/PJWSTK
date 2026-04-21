# Metrics Glossary

A plain-language reference for every metric produced by PortfolioSense.

## Annualised Return

Formula: `(1 + mean_daily_return) ** 252 - 1`

The compounded rate of return you would earn per year if every trading
day produced the same average return.

## Annualised Volatility

Formula: `std_daily_return * sqrt(252)`

The standard deviation of daily returns scaled up to yearly units. Higher
volatility means a wider dispersion of outcomes and therefore more risk.

## Sharpe Ratio

Formula: `(annualised_return - risk_free_rate) / annualised_volatility`

Reward per unit of total risk. A Sharpe above 1.0 is considered good,
above 2.0 very good, and above 3.0 exceptional.

## Sortino Ratio

Like Sharpe but the denominator uses only downside deviation (returns
below the risk-free rate). Treats upside volatility as "free" - which
most investors prefer.

## Maximum Drawdown

Formula: `min(cumulative_wealth_t / rolling_peak_t - 1)`

The largest peak-to-trough percentage decline observed in the portfolio's
cumulative value. Answers: "What is the worst losing streak I would have
lived through?"

## Value-at-Risk (VaR)

The X-th percentile of the daily-return distribution (X = 5 for the 95%
confidence level). A VaR of -1.84% at 95% confidence means: on 95% of
days the loss did not exceed 1.84%.

## Conditional VaR (CVaR / Expected Shortfall)

The average return in the tail below VaR. Where VaR tells you the edge
of the danger zone, CVaR tells you how deep the zone is on average.

## Beta

Formula: `Cov(portfolio_returns, benchmark_returns) / Var(benchmark_returns)`

Sensitivity to the benchmark. Beta of 1.0 means the portfolio moves in
lockstep with the benchmark; 1.5 means it moves 1.5x as much in either
direction.

## Alpha

Formula: `R_p - (R_f + beta * (R_m - R_f))`

The excess return that cannot be explained by market exposure alone.
Positive alpha is what active managers are paid to produce.
