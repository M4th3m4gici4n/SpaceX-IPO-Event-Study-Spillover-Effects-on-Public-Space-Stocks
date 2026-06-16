# ============================================================
# 11_did_extension.R
#
# Purpose:
# Add a difference-in-differences-style comparison between
# space-related stocks and non-space technology stocks.
#
# Main idea:
# Compare abnormal returns for space stocks versus control
# technology stocks before and after the SpaceX IPO.
# ============================================================

library(tidyverse)
library(tidyquant)
library(broom)
library(fixest)

# ------------------------------------------------------------
# 1. Load project settings
# ------------------------------------------------------------

stock_universe <- read_csv("data/processed/stock_universe.csv")
event_settings <- read_csv("data/processed/event_settings.csv")

event_date <- event_settings$event_date[1]

# ------------------------------------------------------------
# 2. Define treated and control groups
# ------------------------------------------------------------

space_symbols <- stock_universe$symbol

control_symbols <- c(
  "AAPL",
  "MSFT",
  "GOOGL",
  "AMZN",
  "META",
  "NVDA",
  "AMD",
  "INTC"
)

market_symbol <- "SPY"

all_symbols <- c(space_symbols, control_symbols, market_symbol)

# ------------------------------------------------------------
# 3. Download daily prices
# ------------------------------------------------------------

prices_did <- tq_get(
  all_symbols,
  from = "2025-01-01",
  to = Sys.Date(),
  get = "stock.prices"
)

downloaded_symbols <- unique(prices_did$symbol)
missing_symbols <- setdiff(all_symbols, downloaded_symbols)

if (length(missing_symbols) > 0) {
  warning(
    paste(
      "The following symbols were not downloaded:",
      paste(missing_symbols, collapse = ", ")
    )
  )
}

# ------------------------------------------------------------
# 4. Calculate daily returns
# ------------------------------------------------------------

returns_did <- prices_did |>
  group_by(symbol) |>
  arrange(date) |>
  mutate(
    return = adjusted / lag(adjusted) - 1
  ) |>
  ungroup()

# ------------------------------------------------------------
# 5. Add market returns
# ------------------------------------------------------------

market_returns <- returns_did |>
  filter(symbol == market_symbol) |>
  select(date, market_return = return)

did_returns <- returns_did |>
  filter(symbol != market_symbol) |>
  left_join(market_returns, by = "date") |>
  mutate(
    abnormal_return_simple = return - market_return
  )

# ------------------------------------------------------------
# 6. Create trading-day event time
# ------------------------------------------------------------

trading_days <- did_returns |>
  distinct(date) |>
  arrange(date) |>
  mutate(
    trading_day_index = row_number()
  )

event_index <- trading_days |>
  filter(date == event_date) |>
  pull(trading_day_index)

if (length(event_index) == 0) {
  stop("Event date was not found in the downloaded trading-day data.")
}

did_returns <- did_returns |>
  left_join(trading_days, by = "date") |>
  mutate(
    event_day = trading_day_index - event_index
  )

# ------------------------------------------------------------
# 7. Create treatment and post-event variables
# ------------------------------------------------------------

did_data <- did_returns |>
  mutate(
    treated = if_else(symbol %in% space_symbols, 1, 0),
    group = if_else(treated == 1, "Space stocks", "Control tech stocks"),
    post_event = if_else(event_day >= 0, 1, 0)
  )

# ------------------------------------------------------------
# 8. Keep event window for DiD-style comparison
# ------------------------------------------------------------

did_event_window <- did_data |>
  filter(event_day >= -10, event_day <= 10)

# ------------------------------------------------------------
# 9. Basic DiD-style regression
# ------------------------------------------------------------

did_model_basic <- lm(
  abnormal_return_simple ~ treated * post_event,
  data = did_event_window
)

# ------------------------------------------------------------
# 10. Fixed-effects DiD-style regression
# ------------------------------------------------------------

did_model_fe <- feols(
  abnormal_return_simple ~ treated:post_event | symbol + date,
  data = did_event_window,
  cluster = ~symbol
)

# ------------------------------------------------------------
# 11. Save regression results
# ------------------------------------------------------------

did_basic_results <- tidy(did_model_basic)
did_fe_results <- tidy(did_model_fe)

write_csv(
  did_basic_results,
  "data/processed/did_basic_results.csv"
)

write_csv(
  did_fe_results,
  "data/processed/did_fixed_effects_results.csv"
)

# ------------------------------------------------------------
# 12. Create pre/post summary table
# ------------------------------------------------------------

did_summary <- did_event_window |>
  group_by(group, post_event) |>
  summarize(
    average_abnormal_return = mean(abnormal_return_simple, na.rm = TRUE),
    average_abnormal_return_percent = 100 * average_abnormal_return,
    n = n(),
    .groups = "drop"
  ) |>
  mutate(
    period = if_else(post_event == 1, "Post-event", "Pre-event"),
    average_abnormal_return_percent = round(average_abnormal_return_percent, 3)
  ) |>
  select(group, period, average_abnormal_return_percent, n)

write_csv(
  did_summary,
  "data/processed/did_pre_post_summary.csv"
)

# ------------------------------------------------------------
# 13. Plot average abnormal returns by group
# ------------------------------------------------------------

did_plot_data <- did_event_window |>
  group_by(group, event_day) |>
  summarize(
    average_abnormal_return_percent = 100 * mean(abnormal_return_simple, na.rm = TRUE),
    .groups = "drop"
  )

did_plot <- did_plot_data |>
  ggplot(
    aes(
      x = event_day,
      y = average_abnormal_return_percent,
      color = group
    )
  ) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(
    title = "Space Stocks vs. Control Tech Stocks Around the SpaceX IPO",
    subtitle = "Average simple abnormal returns; event day 0 = SpaceX first trading day",
    x = "Event Day",
    y = "Average Abnormal Return (%)",
    color = "Group"
  ) +
  theme_minimal()

ggsave(
  filename = "output/figures/did_space_vs_control_abnormal_returns.png",
  plot = did_plot,
  width = 9,
  height = 6,
  dpi = 300
)

# ------------------------------------------------------------
# 14. Print checks
# ------------------------------------------------------------

cat("Available event days:\n")
did_event_window |>
  distinct(date, event_day) |>
  arrange(event_day) |>
  print(n = 100)

cat("\nPre/post summary:\n")
print(did_summary)

cat("\nBasic DiD model:\n")
print(summary(did_model_basic))

cat("\nFixed-effects DiD model:\n")
print(summary(did_model_fe))

cat("\nFigure saved to output/figures/did_space_vs_control_abnormal_returns.png\n")