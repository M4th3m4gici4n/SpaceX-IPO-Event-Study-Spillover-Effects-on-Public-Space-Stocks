# ============================================================
# 05_simple_abnormal_returns.R
#
# Purpose:
# Calculate simple market-adjusted abnormal returns.
#
# Formula:
# abnormal return = stock return - market return
# ============================================================

library(tidyverse)

# ------------------------------------------------------------
# 1. Load event-time returns
# ------------------------------------------------------------

event_returns <- read_csv("data/processed/event_returns.csv")

# ------------------------------------------------------------
# 2. Calculate simple abnormal returns
# ------------------------------------------------------------

event_returns <- event_returns |>
  mutate(
    abnormal_return_simple = return - market_return
  )

# ------------------------------------------------------------
# 3. Add percentage versions for readability
# ------------------------------------------------------------

event_returns <- event_returns |>
  mutate(
    return_percent = 100 * return,
    market_return_percent = 100 * market_return,
    abnormal_return_simple_percent = 100 * abnormal_return_simple
  )

# ------------------------------------------------------------
# 4. Save output
# ------------------------------------------------------------

write_csv(
  event_returns,
  "data/processed/simple_abnormal_returns.csv"
)

# ------------------------------------------------------------
# 5. Print checks
# ------------------------------------------------------------

cat("Preview of simple abnormal returns:\n")

event_returns |>
  select(
    symbol,
    date,
    event_day,
    return,
    market_return,
    abnormal_return_simple,
    abnormal_return_simple_percent
  ) |>
  arrange(symbol, event_day) |>
  print(n = 30)

cat("\nReturns around the event date:\n")

event_returns |>
  filter(event_day >= -3, event_day <= 3) |>
  select(
    symbol,
    date,
    event_day,
    return_percent,
    market_return_percent,
    abnormal_return_simple_percent
  ) |>
  arrange(symbol, event_day) |>
  print(n = 100)