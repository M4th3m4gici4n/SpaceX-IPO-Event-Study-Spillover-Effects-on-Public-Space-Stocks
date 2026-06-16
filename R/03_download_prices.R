# ============================================================
# 03_download_prices.R
#
# Purpose:
# Download historical stock prices and calculate daily returns
# for the SpaceX IPO event study.
# ============================================================

library(tidyverse)
library(tidyquant)
library(lubridate)

# ------------------------------------------------------------
# 1. Load stock universe
# ------------------------------------------------------------

stock_universe <- read_csv("data/processed/stock_universe.csv")

# Add SPY as the market benchmark.
symbols <- c(stock_universe$symbol, "SPY")

# ------------------------------------------------------------
# 2. Download daily stock prices
# ------------------------------------------------------------

prices <- tq_get(
  symbols,
  from = "2025-01-01",
  to = Sys.Date(),
  get = "stock.prices"
)

# ------------------------------------------------------------
# 3. Check for missing symbols
# ------------------------------------------------------------

downloaded_symbols <- unique(prices$symbol)
missing_symbols <- setdiff(symbols, downloaded_symbols)

if (length(missing_symbols) > 0) {
  warning(
    paste(
      "The following symbols were not downloaded:",
      paste(missing_symbols, collapse = ", ")
    )
  )
}

# ------------------------------------------------------------
# 4. Save raw daily prices
# ------------------------------------------------------------

write_csv(prices, "data/processed/daily_prices.csv")

# ------------------------------------------------------------
# 5. Calculate daily returns
# ------------------------------------------------------------

returns <- prices |>
  group_by(symbol) |>
  arrange(date) |>
  mutate(
    return = adjusted / lag(adjusted) - 1
  ) |>
  ungroup()

# ------------------------------------------------------------
# 6. Separate market returns
# ------------------------------------------------------------

market_returns <- returns |>
  filter(symbol == "SPY") |>
  select(date, market_return = return)

# ------------------------------------------------------------
# 7. Merge market returns onto stock returns
# ------------------------------------------------------------

stock_returns <- returns |>
  filter(symbol != "SPY") |>
  left_join(market_returns, by = "date") |>
  mutate(
    abnormal_return_simple = return - market_return
  )

# ------------------------------------------------------------
# 8. Save processed return data
# ------------------------------------------------------------

write_csv(returns, "data/processed/daily_returns_all_symbols.csv")
write_csv(market_returns, "data/processed/market_returns.csv")
write_csv(stock_returns, "data/processed/stock_returns_with_market.csv")

# ------------------------------------------------------------
# 9. Print checks
# ------------------------------------------------------------

cat("Downloaded symbols:\n")
print(downloaded_symbols)

cat("\nMissing symbols:\n")
print(missing_symbols)

cat("\nStock returns preview:\n")
print(stock_returns)