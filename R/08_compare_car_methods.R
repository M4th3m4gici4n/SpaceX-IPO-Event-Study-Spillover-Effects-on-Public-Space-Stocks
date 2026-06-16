# ============================================================
# 08_compare_car_methods.R
#
# Purpose:
# Compare simple market-adjusted CARs with market-model CARs.
#
# Simple CAR:
# abnormal return = stock return - market return
#
# Market-model CAR:
# abnormal return = actual stock return - predicted stock return
# where predicted return comes from:
# stock_return = alpha + beta * market_return + error
# ============================================================

library(tidyverse)

# ------------------------------------------------------------
# 1. Load CAR results from both methods
# ------------------------------------------------------------

car_simple <- read_csv("data/processed/car_results_simple_pretty.csv")

car_model <- read_csv("data/processed/car_results_market_model_pretty.csv")

# ------------------------------------------------------------
# 2. Keep only the columns needed for comparison
# ------------------------------------------------------------

car_simple_clean <- car_simple |>
  select(
    symbol,
    company,
    category,
    event_window,
    CAR_simple_percent = CAR_percent
  )

car_model_clean <- car_model |>
  select(
    symbol,
    event_window,
    CAR_market_model_percent = CAR_percent
  )

# ------------------------------------------------------------
# 3. Merge the two methods into one table
# ------------------------------------------------------------

car_comparison <- car_simple_clean |>
  left_join(
    car_model_clean,
    by = c("symbol", "event_window")
  ) |>
  mutate(
    difference = CAR_market_model_percent - CAR_simple_percent
  )

# ------------------------------------------------------------
# 4. Create a cleaner display table
# ------------------------------------------------------------

car_comparison_pretty <- car_comparison |>
  mutate(
    CAR_simple_percent = round(CAR_simple_percent, 2),
    CAR_market_model_percent = round(CAR_market_model_percent, 2),
    difference = round(difference, 2)
  ) |>
  arrange(event_window, difference)

# ------------------------------------------------------------
# 5. Save the comparison table
# ------------------------------------------------------------

write_csv(
  car_comparison,
  "data/processed/car_simple_vs_market_model.csv"
)

write_csv(
  car_comparison_pretty,
  "data/processed/car_simple_vs_market_model_pretty.csv"
)

# ------------------------------------------------------------
# 6. Print results
# ------------------------------------------------------------

cat("Comparison of simple CAR vs market-model CAR:\n")
print(car_comparison_pretty, n = 100)

cat("\nAverage difference by event window:\n")

car_comparison |>
  group_by(event_window) |>
  summarize(
    average_difference = mean(difference, na.rm = TRUE),
    median_difference = median(difference, na.rm = TRUE),
    max_absolute_difference = max(abs(difference), na.rm = TRUE),
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    average_difference = round(average_difference, 2),
    median_difference = round(median_difference, 2),
    max_absolute_difference = round(max_absolute_difference, 2)
  ) |>
  print()