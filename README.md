# SpaceX IPO Event Study: Spillover Effects on Public Space Stocks

## Overview

This project studies whether the SpaceX IPO was associated with abnormal returns in publicly traded space-related companies.

The main research question is:

> Did the SpaceX IPO reprice publicly traded firms connected to the commercial space economy?

The project combines a financial event study with an optional survey-experiment extension. The event study examines abnormal stock returns around the SpaceX IPO, while the survey module can be used to study whether different news frames about the IPO change investor optimism toward space-related sectors.

The proposed writeup title is:

> **Did the SpaceX IPO Reprice the Space Economy? Event-Study Evidence and Survey Experimental Evidence**

## Project Goals

This project is designed as a beginner-friendly R project that demonstrates:

* Financial data collection and cleaning
* Event-study methodology
* Market-adjusted abnormal returns
* Market-model abnormal returns
* Cumulative abnormal returns, or CAR
* Basic statistical testing
* Difference-in-differences-style comparison
* Clear empirical writeup and visualization

## Research Design

The main event is the SpaceX IPO trading debut.

```r
event_date <- as.Date("2026-06-12")
```

The event study examines public space-related stocks around the IPO date using the following event windows:

| Event Window | Meaning                                                      |
| ------------ | ------------------------------------------------------------ |
| `[-10,+10]`  | 10 trading days before through 10 trading days after the IPO |
| `[-5,+5]`    | 5 trading days before through 5 trading days after the IPO   |
| `[-1,+1]`    | 1 trading day before through 1 trading day after the IPO     |
| `[0,+1]`     | IPO day and the next trading day                             |

The main outcome is cumulative abnormal return:

```text
CAR = sum of abnormal returns over the event window
```

## Stock Universe

The project studies publicly traded firms with direct or indirect exposure to the space economy.

| Symbol | Company            | Category                 | Space Exposure                                                 |
| ------ | ------------------ | ------------------------ | -------------------------------------------------------------- |
| RKLB   | Rocket Lab         | Pure-play space          | Launch services and spacecraft systems                         |
| ASTS   | AST SpaceMobile    | Pure-play space          | Satellite-to-cell broadband                                    |
| LUNR   | Intuitive Machines | Pure-play space          | Lunar infrastructure and space services                        |
| PL     | Planet Labs        | Pure-play space          | Earth observation satellites and geospatial data               |
| SPCE   | Virgin Galactic    | Pure-play space          | Space tourism                                                  |
| RDW    | Redwire            | Pure-play space          | Space infrastructure and spacecraft components                 |
| IRDM   | Iridium            | Satellite communications | Satellite voice and data communications                        |
| GSAT   | Globalstar         | Satellite communications | Satellite communications services                              |
| VSAT   | Viasat             | Satellite communications | Satellite broadband and communications                         |
| BA     | Boeing             | Defense/aerospace        | Large aerospace and defense contractor                         |
| LMT    | Lockheed Martin    | Defense/aerospace        | Large defense/aerospace contractor with space systems exposure |
| NOC    | Northrop Grumman   | Defense/aerospace        | Large defense/aerospace contractor with space systems exposure |

The broad market benchmark is:

| Symbol | Description            |
| ------ | ---------------------- |
| SPY    | SPDR S&P 500 ETF Trust |

## Methods

### 1. Simple Market-Adjusted Abnormal Returns

The first abnormal-return model is:

```text
abnormal_return = stock_return - market_return
```

In this project:

```text
market_return = SPY return
```

This method asks whether a stock outperformed or underperformed the broad market on a given trading day.

For example, if Rocket Lab returned `-7%` and SPY returned `0.5%`, then Rocket Lab’s abnormal return is:

```text
-7% - 0.5% = -7.5%
```

### 2. Market-Model Abnormal Returns

The second abnormal-return model estimates each stock’s normal relationship with the market:

```text
stock_return = alpha + beta * market_return + error
```

Then abnormal return is calculated as:

```text
abnormal_return = actual_return - predicted_return
```

The market model is estimated using a pre-event estimation window:

```text
event_day -250 through event_day -30
```

This avoids estimating normal returns using the event period itself.

### 3. Cumulative Abnormal Returns

For each stock and event window, cumulative abnormal return is calculated as:

```text
CAR = sum of abnormal returns
```

For example:

```text
CAR[-1,+1] = AR[-1] + AR[0] + AR[+1]
```

### 4. Category-Level Analysis

After calculating firm-level CAR, the project summarizes results by company category:

```text
Pure-play space
Satellite communications
Defense/aerospace
```

This allows the project to test whether firms with more direct exposure to the commercial space economy reacted differently from larger diversified aerospace firms.

### 5. Statistical Tests

The project runs one-sample t-tests to test whether average CAR differs from zero.

The null hypothesis is:

```text
H0: average CAR = 0
```

The alternative hypothesis is:

```text
H1: average CAR != 0
```

Because the sample is small, these tests should be interpreted cautiously.

### 6. Difference-in-Differences-Style Extension

As an extension, the project compares space-related stocks to a control group of large technology stocks.

Example control group:

```r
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
```

The basic regression is:

```text
abnormal_return = treated + post_event + treated * post_event
```

The key term is:

```text
treated * post_event
```

This asks whether space stocks moved differently after the IPO compared with control technology stocks.

This extension should be interpreted as a descriptive comparison, not definitive causal proof, because the control group may not satisfy the parallel-trends assumption.

## Project Structure

```text
spacex-ipo-event-study/
│
├── README.md
├── spacex_ipo_event_study.Rproj
│
├── data/
│   └── processed/
│       ├── stock_universe.csv
│       ├── event_settings.csv
│       ├── event_windows.csv
│       ├── daily_prices.csv
│       ├── daily_returns_all_symbols.csv
│       ├── market_returns.csv
│       ├── stock_returns_with_market.csv
│       ├── trading_days.csv
│       ├── event_returns.csv
│       ├── simple_abnormal_returns.csv
│       ├── car_results_simple.csv
│       ├── car_results_market_model.csv
│       ├── car_simple_vs_market_model.csv
│       ├── category_car_simple.csv
│       ├── category_car_market_model.csv
│       ├── stat_tests_overall_market_model.csv
│       ├── stat_tests_by_category_market_model.csv
│       ├── did_basic_results.csv
│       └── did_fixed_effects_results.csv
│
├── R/
│   ├── 01_define_stock_universe.R
│   ├── 02_define_event_windows.R
│   ├── 03_download_prices.R
│   ├── 04_create_event_time.R
│   ├── 05_simple_abnormal_returns.R
│   ├── 06_calculate_car.R
│   ├── 07_market_model_abnormal_returns.R
│   ├── 08_compare_car_methods.R
│   ├── 09_visualize_results.R
│   ├── 10_statistical_tests.R
│   └── 11_did_extension.R
│
├── output/
│   ├── figures/
│   │   ├── average_abnormal_returns_by_event_day.png
│   │   ├── car_by_company_minus1_plus1.png
│   │   ├── average_car_by_category.png
│   │   └── did_space_vs_control_abnormal_returns.png
│   │
│   └── tables/
│
└── writeup/
    └── spacex_ipo_event_study.qmd
```

## Scripts

### `01_define_stock_universe.R`

Defines the companies used in the event study.

Outputs:

```text
data/processed/stock_universe.csv
```

### `02_define_event_windows.R`

Defines the SpaceX IPO event date and the event windows.

Outputs:

```text
data/processed/event_settings.csv
data/processed/event_windows.csv
```

### `03_download_prices.R`

Downloads daily stock prices using Yahoo Finance through `tidyquant`.

Outputs:

```text
data/processed/daily_prices.csv
data/processed/daily_returns_all_symbols.csv
data/processed/market_returns.csv
data/processed/stock_returns_with_market.csv
```

### `04_create_event_time.R`

Converts calendar dates into event-study trading days.

Example:

```text
event_day = -1 means one trading day before the IPO
event_day = 0 means the IPO trading day
event_day = +1 means one trading day after the IPO
```

Outputs:

```text
data/processed/event_returns.csv
data/processed/trading_days.csv
```

### `05_simple_abnormal_returns.R`

Calculates simple market-adjusted abnormal returns.

Formula:

```text
abnormal_return_simple = stock_return - market_return
```

Output:

```text
data/processed/simple_abnormal_returns.csv
```

### `06_calculate_car.R`

Calculates cumulative abnormal returns using the simple market-adjusted abnormal-return model.

Outputs:

```text
data/processed/car_results_simple.csv
data/processed/car_results_simple_pretty.csv
data/processed/category_car_simple.csv
data/processed/category_car_simple_pretty.csv
```

### `07_market_model_abnormal_returns.R`

Estimates the market model for each stock and calculates market-model abnormal returns and CAR.

Market model:

```text
stock_return = alpha + beta * market_return + error
```

Outputs:

```text
data/processed/market_model_estimation_check.csv
data/processed/market_model_coefficients.csv
data/processed/market_model_abnormal_returns.csv
data/processed/car_results_market_model.csv
data/processed/car_results_market_model_pretty.csv
data/processed/category_car_market_model.csv
data/processed/category_car_market_model_pretty.csv
```

### `08_compare_car_methods.R`

Compares simple market-adjusted CAR with market-model CAR.

Outputs:

```text
data/processed/car_simple_vs_market_model.csv
data/processed/car_simple_vs_market_model_pretty.csv
```

### `09_visualize_results.R`

Creates the main figures.

Outputs:

```text
output/figures/average_abnormal_returns_by_event_day.png
output/figures/car_by_company_minus1_plus1.png
output/figures/average_car_by_category.png
```

### `10_statistical_tests.R`

Runs t-tests on CAR results.

Outputs:

```text
data/processed/stat_tests_overall_market_model.csv
data/processed/stat_tests_by_category_market_model.csv
data/processed/stat_tests_overall_simple.csv
data/processed/stat_tests_by_category_simple.csv
```

### `11_did_extension.R`

Adds a difference-in-differences-style comparison between space stocks and control technology stocks.

Outputs:

```text
data/processed/did_basic_results.csv
data/processed/did_fixed_effects_results.csv
data/processed/did_pre_post_summary.csv
output/figures/did_space_vs_control_abnormal_returns.png
```

## Installation

Install the required R packages:

```r
install.packages(c(
  "tidyverse",
  "tidyquant",
  "lubridate",
  "broom",
  "fixest",
  "gt"
))
```

Then load the main packages:

```r
library(tidyverse)
library(tidyquant)
library(lubridate)
library(broom)
library(fixest)
library(gt)
```

## How to Run the Project

Run the scripts in order:

```r
source("R/01_define_stock_universe.R")
source("R/02_define_event_windows.R")
source("R/03_download_prices.R")
source("R/04_create_event_time.R")
source("R/05_simple_abnormal_returns.R")
source("R/06_calculate_car.R")
source("R/07_market_model_abnormal_returns.R")
source("R/08_compare_car_methods.R")
source("R/09_visualize_results.R")
source("R/10_statistical_tests.R")
source("R/11_did_extension.R")
```

The scripts should be run sequentially because later scripts depend on files created by earlier scripts.

## Main Outputs

The most important empirical outputs are:

```text
data/processed/car_results_simple_pretty.csv
data/processed/car_results_market_model_pretty.csv
data/processed/category_car_market_model_pretty.csv
data/processed/car_simple_vs_market_model_pretty.csv
data/processed/stat_tests_overall_market_model.csv
data/processed/stat_tests_by_category_market_model.csv
```

The most important figures are:

```text
output/figures/average_abnormal_returns_by_event_day.png
output/figures/car_by_company_minus1_plus1.png
output/figures/average_car_by_category.png
output/figures/did_space_vs_control_abnormal_returns.png
```

## Interpreting the Results

A positive CAR means that a stock outperformed its expected return over the event window.

A negative CAR means that a stock underperformed its expected return over the event window.

For example, if Rocket Lab has:

```text
CAR[-1,+1] = -8.4%
```

then the interpretation is:

> Rocket Lab underperformed its expected return by 8.4 percentage points from one trading day before through one trading day after the SpaceX IPO.

If pure-play space firms have a more negative average CAR than defense/aerospace firms, the result may suggest that investors viewed SpaceX as a competitive threat to smaller public space companies. If pure-play space firms have a positive average CAR, the result may suggest that the IPO increased investor optimism toward the broader space economy.

The correct language is:

```text
The SpaceX IPO was associated with abnormal returns in public space-related firms.
```

Avoid stronger causal language such as:

```text
The SpaceX IPO caused these stocks to rise or fall.
```

The event study is suggestive because other market events can occur at the same time.

## Survey Experiment Extension

The optional survey module studies whether IPO news framing affects optimism about the space economy.

Participants can be randomly assigned to one of two groups:

| Group                 | Information Shown                                                       |
| --------------------- | ----------------------------------------------------------------------- |
| Positive IPO news     | Emphasizes investor demand, growth, and validation of the space economy |
| Risk-focused IPO news | Emphasizes valuation risk, competition, and uncertainty                 |

Possible survey outcomes include optimism about:

* Launch companies
* Satellite internet
* Space tourism
* Defense/aerospace contractors
* General technology IPOs

The survey experiment has a cleaner causal interpretation than the event study because participants are randomly assigned to treatment conditions.

## Limitations

This project has several important limitations.

First, the event-study evidence is not fully causal. Other market-moving events may occur around the SpaceX IPO date.

Second, the sample of public space-related companies is small. This limits the statistical power of firm-level and category-level tests.

Third, the control group used in the difference-in-differences-style extension is imperfect. Large technology firms differ from space-related firms in size, volatility, business model, and investor base.

Fourth, event windows that extend far after the IPO should only be interpreted once the full post-event data are available.

Because of these limitations, the results should be interpreted as evidence of market repricing around the IPO, not definitive proof of causation.

## Future Improvements

Possible extensions include:

* Add more international space-related public companies
* Compare results using other market benchmarks
* Use Fama-French factor models instead of only SPY
* Add intraday returns if available
* Expand the survey experiment
* Add a Quarto report with tables, figures, and written interpretation
* Add automated tests for the data-cleaning pipeline
* Add a reproducible `renv` environment
* Add a GitHub Actions workflow to check that scripts run successfully

## Suggested Writeup Structure

A final paper or project report could use the following structure:

```text
1. Introduction
2. Research Question
3. Data
4. Stock Universe
5. Event-Study Methodology
6. Market-Model Methodology
7. Results
8. Difference-in-Differences-Style Extension
9. Survey Experiment Extension
10. Limitations
11. Conclusion
```

## Summary

This project uses R to study whether the SpaceX IPO was associated with abnormal returns among publicly traded space-related companies. It estimates abnormal returns using both a simple market-adjusted model and a market-model specification, calculates cumulative abnormal returns across multiple event windows, compares results across firm categories, and adds a difference-in-differences-style extension using non-space technology stocks as a comparison group.

The project is intended to demonstrate practical skills in financial data analysis, causal inference reasoning, large-data cleaning, visualization, and empirical research writing.
