# ============================================================
# 06_calculate_car.R
#
# Purpose:
# Calculate cumulative abnormal returns, usually called CAR,
# for each stock across several event windows.
# ============================================================

library(tidyverse)

event_returns <- read_csv("data/processed/simple_abnormal_returns.csv")
event_windows <- read_csv("data/processed/event_windows.csv")
stock_universe <- read_csv("data/processed/stock_universe.csv")

calculate_car <- function(data, window_name, start_day, end_day) {
  data |>
    filter(event_day >= start_day, event_day <= end_day) |>
    group_by(symbol) |>
    summarize(
      event_window = window_name,
      start_day = start_day,
      end_day = end_day,
      CAR = sum(abnormal_return_simple, na.rm = TRUE),
      n_days = n(),
      .groups = "drop"
    )
}

car_results <- pmap_dfr(
  event_windows,
  function(event_window, start_day, end_day) {
    calculate_car(
      data = event_returns,
      window_name = event_window,
      start_day = start_day,
      end_day = end_day
    )
  }
)

expected_days <- event_windows |>
  mutate(
    expected_n_days = end_day - start_day + 1
  ) |>
  select(event_window, expected_n_days)

car_results <- car_results |>
  left_join(stock_universe, by = "symbol") |>
  left_join(expected_days, by = "event_window") |>
  mutate(
    CAR_percent = 100 * CAR,
    complete_window = n_days == expected_n_days
  )

car_results_pretty <- car_results |>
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

write_csv(car_results, "data/processed/car_results_simple.csv")
write_csv(car_results_pretty, "data/processed/car_results_simple_pretty.csv")

cat("CAR results preview:\n")
print(car_results_pretty, n = 100)

cat("\nWindow completeness check:\n")
car_results |>
  count(event_window, complete_window) |>
  print()

cat("\nAverage CAR by event window:\n")
car_results |>
  group_by(event_window) |>
  summarize(
    average_CAR_percent = mean(CAR_percent, na.rm = TRUE),
    median_CAR_percent = median(CAR_percent, na.rm = TRUE),
    n_stocks = n(),
    all_complete = all(complete_window),
    .groups = "drop"
  ) |>
  arrange(event_window) |>
  print()

# ------------------------------------------------------------
# 7. Summarize CAR by company category
# ------------------------------------------------------------

missing_categories <- car_results |>
  filter(is.na(category)) |>
  distinct(symbol)

if (nrow(missing_categories) > 0) {
  warning(
    paste(
      "Some symbols are missing categories:",
      paste(missing_categories$symbol, collapse = ", ")
    )
  )
}

category_car <- car_results |>
  group_by(category, event_window) |>
  summarize(
    average_CAR = mean(CAR, na.rm = TRUE),
    median_CAR = median(CAR, na.rm = TRUE),
    average_CAR_percent = mean(CAR_percent, na.rm = TRUE),
    median_CAR_percent = median(CAR_percent, na.rm = TRUE),
    n = n(),
    .groups = "drop"
  )

category_car_pretty <- category_car |>
  mutate(
    average_CAR_percent = round(average_CAR_percent, 2),
    median_CAR_percent = round(median_CAR_percent, 2)
  ) |>
  arrange(event_window, average_CAR_percent)

write_csv(category_car, "data/processed/category_car_simple.csv")
write_csv(category_car_pretty, "data/processed/category_car_simple_pretty.csv")

cat("\nAverage CAR by company category:\n")
print(category_car_pretty, n = 100)