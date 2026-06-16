# ============================================================
# 07_market_model_abnormal_returns.R
#
# Purpose:
# Estimate market-model abnormal returns and calculate CAR.
#
# Market model:
# stock_return = alpha + beta * market_return + error
#
# Abnormal return:
# actual stock return - predicted stock return
# ============================================================

library(tidyverse)
library(broom)

# ------------------------------------------------------------
# 1. Load data
# ------------------------------------------------------------

event_returns <- read_csv("data/processed/event_returns.csv")
event_windows <- read_csv("data/processed/event_windows.csv")
stock_universe <- read_csv("data/processed/stock_universe.csv")

# ------------------------------------------------------------
# 2. Define estimation window
# ------------------------------------------------------------

estimation_data <- event_returns |>
  filter(event_day >= -250, event_day <= -30)

# ------------------------------------------------------------
# 3. Check estimation-window sample sizes
# ------------------------------------------------------------

estimation_check <- estimation_data |>
  group_by(symbol) |>
  summarize(
    n_days = n(),
    first_date = min(date, na.rm = TRUE),
    last_date = max(date, na.rm = TRUE),
    .groups = "drop"
  )

low_observation_symbols <- estimation_check |>
  filter(n_days < 100)

if (nrow(low_observation_symbols) > 0) {
  warning(
    paste(
      "Some symbols have fewer than 100 estimation-window observations:",
      paste(low_observation_symbols$symbol, collapse = ", ")
    )
  )
}

# ------------------------------------------------------------
# 4. Estimate market model for each stock
# ------------------------------------------------------------

market_models <- estimation_data |>
  group_by(symbol) |>
  nest() |>
  mutate(
    model = map(data, ~ lm(return ~ market_return, data = .x))
  )

# ------------------------------------------------------------
# 5. Extract alpha and beta
# ------------------------------------------------------------

model_coefficients <- market_models |>
  mutate(tidy_model = map(model, tidy)) |>
  select(symbol, tidy_model) |>
  unnest(tidy_model) |>
  select(symbol, term, estimate) |>
  pivot_wider(
    names_from = term,
    values_from = estimate
  ) |>
  rename(
    alpha = `(Intercept)`,
    beta = market_return
  )

# ------------------------------------------------------------
# 6. Calculate market-model abnormal returns
# ------------------------------------------------------------

event_returns_model <- event_returns |>
  left_join(model_coefficients, by = "symbol") |>
  mutate(
    expected_return = alpha + beta * market_return,
    abnormal_return_market_model = return - expected_return,
    expected_return_percent = 100 * expected_return,
    abnormal_return_market_model_percent = 100 * abnormal_return_market_model
  )

# ------------------------------------------------------------
# 7. Define market-model CAR function
# ------------------------------------------------------------

calculate_car_model <- function(data, window_name, start_day, end_day) {
  data |>
    filter(event_day >= start_day, event_day <= end_day) |>
    group_by(symbol) |>
    summarize(
      event_window = window_name,
      start_day = start_day,
      end_day = end_day,
      CAR = sum(abnormal_return_market_model, na.rm = TRUE),
      n_days = n(),
      .groups = "drop"
    )
}

# ------------------------------------------------------------
# 8. Calculate market-model CAR for all windows
# ------------------------------------------------------------

car_market_model <- pmap_dfr(
  event_windows,
  function(event_window, start_day, end_day) {
    calculate_car_model(
      data = event_returns_model,
      window_name = event_window,
      start_day = start_day,
      end_day = end_day
    )
  }
)

# ------------------------------------------------------------
# 9. Add expected days, company categories, and percentages
# ------------------------------------------------------------

expected_days <- event_windows |>
  mutate(
    expected_n_days = end_day - start_day + 1
  ) |>
  select(event_window, expected_n_days)

car_market_model <- car_market_model |>
  left_join(stock_universe, by = "symbol") |>
  left_join(expected_days, by = "event_window") |>
  mutate(
    CAR_percent = 100 * CAR,
    complete_window = n_days == expected_n_days
  )

# ------------------------------------------------------------
# 10. Create clean firm-level table
# ------------------------------------------------------------

car_market_model_pretty <- car_market_model |>
  select(
    symbol,
    company,
    category,
    event_window,
    start_day,
    end_day,
    n_days,
    expected_n_days,
    complete_window,
    CAR,
    CAR_percent
  ) |>
  arrange(event_window, CAR_percent)

# ------------------------------------------------------------
# 11. Summarize market-model CAR by category
# ------------------------------------------------------------

category_car_market_model <- car_market_model |>
  group_by(category, event_window) |>
  summarize(
    average_CAR = mean(CAR, na.rm = TRUE),
    median_CAR = median(CAR, na.rm = TRUE),
    average_CAR_percent = mean(CAR_percent, na.rm = TRUE),
    median_CAR_percent = median(CAR_percent, na.rm = TRUE),
    n = n(),
    .groups = "drop"
  )

category_car_market_model_pretty <- category_car_market_model |>
  mutate(
    average_CAR_percent = round(average_CAR_percent, 2),
    median_CAR_percent = round(median_CAR_percent, 2)
  ) |>
  arrange(event_window, average_CAR_percent)

# ------------------------------------------------------------
# 12. Save outputs
# ------------------------------------------------------------

write_csv(estimation_check, "data/processed/market_model_estimation_check.csv")
write_csv(model_coefficients, "data/processed/market_model_coefficients.csv")
write_csv(event_returns_model, "data/processed/market_model_abnormal_returns.csv")
write_csv(car_market_model, "data/processed/car_results_market_model.csv")
write_csv(car_market_model_pretty, "data/processed/car_results_market_model_pretty.csv")
write_csv(category_car_market_model, "data/processed/category_car_market_model.csv")
write_csv(category_car_market_model_pretty, "data/processed/category_car_market_model_pretty.csv")

# ------------------------------------------------------------
# 13. Print checks
# ------------------------------------------------------------

cat("Estimation-window check:\n")
print(estimation_check, n = 100)

cat("\nMarket-model coefficients:\n")
print(model_coefficients, n = 100)

cat("\nMarket-model abnormal returns around the event:\n")
event_returns_model |>
  filter(event_day >= -3, event_day <= 3) |>
  select(
    symbol,
    date,
    event_day,
    return,
    market_return,
    expected_return,
    abnormal_return_market_model,
    abnormal_return_market_model_percent
  ) |>
  arrange(symbol, event_day) |>
  print(n = 100)

cat("\nMarket-model CAR results:\n")
print(car_market_model_pretty, n = 100)

cat("\nAverage market-model CAR by company category:\n")
print(category_car_market_model_pretty, n = 100)