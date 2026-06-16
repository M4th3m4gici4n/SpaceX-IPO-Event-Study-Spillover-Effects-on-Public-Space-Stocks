# ============================================================
# 04_create_event_time.R
#
# Purpose:
# Convert calendar dates into event-study trading days.
#
# Example:
# event_day = 0 means the SpaceX IPO trading debut date.
# event_day = -1 means one trading day before the IPO.
# event_day = +1 means one trading day after the IPO.
# ============================================================

library(tidyverse)
library(lubridate)

# ------------------------------------------------------------
# 1. Load data
# ------------------------------------------------------------

stock_returns <- read_csv("data/processed/stock_returns_with_market.csv")
event_settings <- read_csv("data/processed/event_settings.csv")

event_date <- event_settings$event_date[1]

# ------------------------------------------------------------
# 2. Create trading-day index
# ------------------------------------------------------------

trading_days <- stock_returns |>
  distinct(date) |>
  arrange(date) |>
  mutate(
    trading_day_index = row_number()
  )

# ------------------------------------------------------------
# 3. Find event-date index
# ------------------------------------------------------------

event_index <- trading_days |>
  filter(date == event_date) |>
  pull(trading_day_index)

if (length(event_index) == 0) {
  stop("Event date was not found in the trading-day data. Check your event_date and downloaded price data.")
}

# ------------------------------------------------------------
# 4. Add event-day variable
# ------------------------------------------------------------

event_returns <- stock_returns |>
  left_join(trading_days, by = "date") |>
  mutate(
    event_day = trading_day_index - event_index
  )

# ------------------------------------------------------------
# 5. Save outputs
# ------------------------------------------------------------

write_csv(event_returns, "data/processed/event_returns.csv")
write_csv(trading_days, "data/processed/trading_days.csv")

# ------------------------------------------------------------
# 6. Print checks
# ------------------------------------------------------------

cat("Event date:\n")
print(event_date)

cat("\nEvent trading-day index:\n")
print(event_index)

cat("\nTrading days around the event:\n")
event_returns |>
  filter(event_day >= -3, event_day <= 3) |>
  distinct(date, event_day) |>
  arrange(event_day) |>
  print()

cat("\nEvent returns preview:\n")
event_returns |>
  filter(event_day >= -1, event_day <= 1) |>
  select(symbol, date, event_day, return, market_return, abnormal_return_simple) |>
  arrange(symbol, event_day) |>
  print()