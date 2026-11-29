# ADS 506 Final Project: U.S. Residential Electricity Sales

Team 9: Mason Delan, Michael Rosalia, Vince Garcia

This project forecasts monthly U.S. residential electricity sales. Sales climbed about 150% from 1973 to 2010, then only about 3% from 2010 to 2024. A 12-month forecast based on the calendar is already about 2½% off. Weather is what is left.

## Data

Residential sales to ultimate customers, from the EIA Monthly Energy Review, Table 7.6 (series ESRCPUS). Values are million kilowatthours. The series is monthly, January 1973 through July 2026, with no gaps.

Source: [EIA Monthly Energy Review, Table 7.6](https://www.eia.gov/totalenergy/data/browser/?tbl=T07.06)

A copy of the series is in `data/residential_electricity.csv`.

| Column | Description |
| --- | --- |
| `date` | First day of the month |
| `residential_million_kwh` | Residential electricity sales, million kWh |

## Notebooks

Every notebook is Jupyter, written in R with `fpp3`, and reads `data/residential_electricity.csv`. The three forecasting notebooks use the same split: train January 2010 through July 2025, test August 2025 through July 2026.

- `eda_residential_electricity.ipynb` shows the long climb, the shape of a year, and the shift from a winter peak to a summer peak.
- `eda_report_checks.ipynb` holds the summary statistics, growth rates, and checks behind the written report.
- `ets_residential_electricity.ipynb` forecasts with exponential smoothing. The kept model is about 2.3% off on the test year.
- `arima_residential_electricity.ipynb` forecasts with ARIMA. The kept model is about 2.5% off on the test year.
- `tslm_residential_electricity.ipynb` forecasts with a regression on trend and month. The kept model is about 2.4% off on the test year. A Fourier version and a log-difference version are included for comparison and do worse.
