# ============================================================
# 10_statistical_tests.R
#
# Purpose:
# Run basic statistical tests on CAR results.
#
# Main test:
# For each event window, test whether average CAR differs
# from zero.
#
# Null hypothesis:
# mean(CAR) = 0
# ============================================================

library(tidyverse)

# ------------------------------------------------------------
# 1. Load CAR results
# ------------------------------------------------------------

car_market_model <- read_csv("data/processed/car_results_market_model.csv")
car_simple <- read_csv("data/processed/car_results_simple.csv")

# ------------------------------------------------------------
# 2. Helper function for significance stars
# ------------------------------------------------------------

add_significance_stars <- function(p_value) {
  case_when(
    is.na(p_value) ~ "",
    p_value < 0.01 ~ "***",
    p_value < 0.05 ~ "**",
    p_value < 0.10 ~ "*",
    TRUE ~ ""
  )
}

# ------------------------------------------------------------
# 3. Overall t-tests by event window: market model
# ------------------------------------------------------------

overall_tests_market_model <- car_market_model |>
  group_by(event_window) |>
  summarize(
    mean_CAR = mean(CAR, na.rm = TRUE),
    mean_CAR_percent = 100 * mean_CAR,
    t_stat = t.test(CAR)$statistic,
    p_value = t.test(CAR)$p.value,
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    mean_CAR_percent = round(mean_CAR_percent, 2),
    t_stat = round(t_stat, 2),
    p_value = round(p_value, 4),
    significance = add_significance_stars(p_value)
  ) |>
  arrange(event_window)

# ------------------------------------------------------------
# 4. Category t-tests: market model
# ------------------------------------------------------------

category_tests_market_model <- car_market_model |>
  group_by(category, event_window) |>
  summarize(
    mean_CAR = mean(CAR, na.rm = TRUE),
    mean_CAR_percent = 100 * mean_CAR,
    t_stat = ifelse(n() > 1, t.test(CAR)$statistic, NA),
    p_value = ifelse(n() > 1, t.test(CAR)$p.value, NA),
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    mean_CAR_percent = round(mean_CAR_percent, 2),
    t_stat = round(t_stat, 2),
    p_value = round(p_value, 4),
    significance = add_significance_stars(p_value)
  ) |>
  arrange(event_window, category)

# ------------------------------------------------------------
# 5. Overall t-tests by event window: simple market-adjusted
# ------------------------------------------------------------

overall_tests_simple <- car_simple |>
  group_by(event_window) |>
  summarize(
    mean_CAR = mean(CAR, na.rm = TRUE),
    mean_CAR_percent = 100 * mean_CAR,
    t_stat = t.test(CAR)$statistic,
    p_value = t.test(CAR)$p.value,
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    mean_CAR_percent = round(mean_CAR_percent, 2),
    t_stat = round(t_stat, 2),
    p_value = round(p_value, 4),
    significance = add_significance_stars(p_value)
  ) |>
  arrange(event_window)

# ------------------------------------------------------------
# 6. Category t-tests: simple market-adjusted
# ------------------------------------------------------------

category_tests_simple <- car_simple |>
  group_by(category, event_window) |>
  summarize(
    mean_CAR = mean(CAR, na.rm = TRUE),
    mean_CAR_percent = 100 * mean_CAR,
    t_stat = ifelse(n() > 1, t.test(CAR)$statistic, NA),
    p_value = ifelse(n() > 1, t.test(CAR)$p.value, NA),
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    mean_CAR_percent = round(mean_CAR_percent, 2),
    t_stat = round(t_stat, 2),
    p_value = round(p_value, 4),
    significance = add_significance_stars(p_value)
  ) |>
  arrange(event_window, category)

# ------------------------------------------------------------
# 7. Save outputs
# ------------------------------------------------------------

write_csv(
  overall_tests_market_model,
  "data/processed/stat_tests_overall_market_model.csv"
)

write_csv(
  category_tests_market_model,
  "data/processed/stat_tests_by_category_market_model.csv"
)

write_csv(
  overall_tests_simple,
  "data/processed/stat_tests_overall_simple.csv"
)

write_csv(
  category_tests_simple,
  "data/processed/stat_tests_by_category_simple.csv"
)

# ------------------------------------------------------------
# 8. Print checks
# ------------------------------------------------------------

cat("Overall t-tests: market model\n")
print(overall_tests_market_model, n = 100)

cat("\nCategory t-tests: market model\n")
print(category_tests_market_model, n = 100)

cat("\nOverall t-tests: simple market-adjusted model\n")
print(overall_tests_simple, n = 100)

cat("\nCategory t-tests: simple market-adjusted model\n")
print(category_tests_simple, n = 100)