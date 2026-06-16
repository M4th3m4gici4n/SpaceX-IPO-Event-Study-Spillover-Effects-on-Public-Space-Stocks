# ============================================================
# 02_define_event_windows.R
#
# Purpose:
# Define the SpaceX IPO event date and the event windows used
# in the event study.
# ============================================================

library(tidyverse)
library(lubridate)

# ------------------------------------------------------------
# 1. Define event date
# ------------------------------------------------------------

# Main event date:
# SpaceX's first trading day on Nasdaq.
event_date <- as.Date("2026-06-12")

# Optional robustness date:
# SpaceX IPO pricing date.
robustness_event_date <- as.Date("2026-06-11")

# ------------------------------------------------------------
# 2. Define event windows
# ------------------------------------------------------------

event_windows <- list(
  "[-10,+10]" = c(-10, 10),
  "[-5,+5]"   = c(-5, 5),
  "[-1,+1]"   = c(-1, 1),
  "[0,+1]"    = c(0, 1)
)

# Convert event windows into a table.
event_window_table <- tibble(
  event_window = names(event_windows),
  start_day = map_dbl(event_windows, 1),
  end_day = map_dbl(event_windows, 2)
)

# ------------------------------------------------------------
# 3. Save event settings
# ------------------------------------------------------------

event_settings <- tibble(
  event_name = "SpaceX IPO Nasdaq trading debut",
  event_date = event_date,
  robustness_event_date = robustness_event_date,
  notes = "Main event date is first trading day. Robustness event date is IPO pricing date."
)

write_csv(event_settings, "data/processed/event_settings.csv")
write_csv(event_window_table, "data/processed/event_windows.csv")

# ------------------------------------------------------------
# 4. Print outputs to check
# ------------------------------------------------------------

event_settings
event_window_table