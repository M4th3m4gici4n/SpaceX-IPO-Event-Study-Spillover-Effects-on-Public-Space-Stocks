# ============================================================
# 09_visualize_results.R
#
# Purpose:
# Create figures for the SpaceX IPO event study.
#
# Figures:
# 1. Average abnormal returns by event day and company category
# 2. CAR by company for selected event windows
# 3. Average CAR by company category
# ============================================================

library(tidyverse)

# ------------------------------------------------------------
# 1. Load data
# ------------------------------------------------------------

event_returns_model <- read_csv("data/processed/market_model_abnormal_returns.csv")
car_market_model <- read_csv("data/processed/car_results_market_model.csv")
stock_universe <- read_csv("data/processed/stock_universe.csv")

# ------------------------------------------------------------
# 2. Plot average abnormal returns by event day
# ------------------------------------------------------------

avg_abnormal_returns <- event_returns_model |>
  left_join(stock_universe, by = "symbol") |>
  filter(event_day >= -10, event_day <= 10) |>
  group_by(category, event_day) |>
  summarize(
    avg_abnormal_return = mean(abnormal_return_market_model, na.rm = TRUE),
    avg_abnormal_return_percent = 100 * avg_abnormal_return,
    .groups = "drop"
  )

plot_avg_abnormal_returns <- avg_abnormal_returns |>
  ggplot(
    aes(
      x = event_day,
      y = avg_abnormal_return_percent,
      color = category
    )
  ) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(
    title = "Average Abnormal Returns Around the SpaceX IPO",
    subtitle = "Event day 0 = SpaceX first trading day",
    x = "Event Day",
    y = "Average Abnormal Return (%)",
    color = "Company Category"
  ) +
  theme_minimal()

ggsave(
  filename = "output/figures/average_abnormal_returns_by_event_day.png",
  plot = plot_avg_abnormal_returns,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 3. Plot CAR by company for [-1,+1]
# ------------------------------------------------------------

car_by_company_minus1_plus1 <- car_market_model |>
  filter(event_window == "[-1,+1]") |>
  mutate(
    CAR_percent = 100 * CAR
  )

plot_car_by_company_minus1_plus1 <- car_by_company_minus1_plus1 |>
  ggplot(
    aes(
      x = reorder(symbol, CAR_percent),
      y = CAR_percent,
      fill = category
    )
  ) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Cumulative Abnormal Returns Around the SpaceX IPO",
    subtitle = "Market-model CAR, window: [-1,+1]",
    x = "Company",
    y = "CAR (%)",
    fill = "Company Category"
  ) +
  theme_minimal()

ggsave(
  filename = "output/figures/car_by_company_minus1_plus1.png",
  plot = plot_car_by_company_minus1_plus1,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 4. Plot average CAR by company category
# ------------------------------------------------------------

category_car_plot_data <- car_market_model |>
  group_by(category, event_window) |>
  summarize(
    average_CAR_percent = mean(100 * CAR, na.rm = TRUE),
    .groups = "drop"
  )

plot_category_car <- category_car_plot_data |>
  ggplot(
    aes(
      x = event_window,
      y = average_CAR_percent,
      fill = category
    )
  ) +
  geom_col(position = "dodge") +
  labs(
    title = "Average CAR by Company Category",
    subtitle = "Market-model cumulative abnormal returns",
    x = "Event Window",
    y = "Average CAR (%)",
    fill = "Company Category"
  ) +
  theme_minimal()

ggsave(
  filename = "output/figures/average_car_by_category.png",
  plot = plot_category_car,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 5. Print confirmation
# ------------------------------------------------------------

cat("Figures saved to output/figures/\n")
cat("1. average_abnormal_returns_by_event_day.png\n")
cat("2. car_by_company_minus1_plus1.png\n")
cat("3. average_car_by_category.png\n")