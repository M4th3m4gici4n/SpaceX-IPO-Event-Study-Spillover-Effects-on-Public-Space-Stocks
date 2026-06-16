# ============================================================
# 01_define_stock_universe.R
#
# Purpose:
# Define the publicly traded companies used in the SpaceX IPO
# event study.
# ============================================================

library(tidyverse)

stock_universe <- tribble(
  ~symbol, ~company, ~category, ~space_exposure,

  "RKLB", "Rocket Lab", "Pure-play space",
  "Launch services and spacecraft systems",

  "ASTS", "AST SpaceMobile", "Pure-play space",
  "Satellite-to-cell broadband",

  "LUNR", "Intuitive Machines", "Pure-play space",
  "Lunar infrastructure and space services",

  "PL", "Planet Labs", "Pure-play space",
  "Earth observation satellites and geospatial data",

  "SPCE", "Virgin Galactic", "Pure-play space",
  "Space tourism",

  "RDW", "Redwire", "Pure-play space",
  "Space infrastructure and spacecraft components",

  "IRDM", "Iridium", "Satellite communications",
  "Satellite voice and data communications",

  "GSAT", "Globalstar", "Satellite communications",
  "Satellite communications services",

  "VSAT", "Viasat", "Satellite communications",
  "Satellite broadband and communications",

  "BA", "Boeing", "Defense/aerospace",
  "Large aerospace and defense contractor",

  "LMT", "Lockheed Martin", "Defense/aerospace",
  "Large defense/aerospace contractor with space systems exposure",

  "NOC", "Northrop Grumman", "Defense/aerospace",
  "Large defense/aerospace contractor with space systems exposure"
)

pure_play_space <- stock_universe |>
  filter(category == "Pure-play space") |>
  pull(symbol)

satellite_comms <- stock_universe |>
  filter(category == "Satellite communications") |>
  pull(symbol)

defense_aerospace <- stock_universe |>
  filter(category == "Defense/aerospace") |>
  pull(symbol)

write_csv(stock_universe, "data/processed/stock_universe.csv")

stock_universe