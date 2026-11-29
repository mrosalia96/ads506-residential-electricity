# ADS-506 Final Project: U.S. Residential Electricity Demand

Team 9: Mason Delan, Michael Rosalia, Vince Garcia

This project forecasts monthly U.S. residential electricity sales. Home electricity use peaks in the summer and again in the winter, and the goal is a 12-month forecast of that demand.

## Dataset

Residential sales to ultimate customers, from the EIA Monthly Energy Review, Table 7.6 (series ESRCPUS). Values are million kilowatthours. The series is monthly, January 1973 through July 2026.

Source: [EIA Monthly Energy Review, Table 7.6](https://www.eia.gov/totalenergy/data/browser/?tbl=T07.06)

A copy of the monthly residential series is in `data/residential_electricity.csv`.

| Column | Description |
| --- | --- |
| `date` | First day of the month |
| `residential_million_kwh` | Residential electricity sales, million kWh |

## Notebooks

Every notebook is Jupyter, written in R with `fpp3`, and reads `data/residential_electricity.csv`. The forecasting notebooks use the same split: train January 2010 through July 2025, test August 2025 through July 2026.

```
eda_residential_electricity.ipynb
eda_report_checks.ipynb
arima_residential_electricity.ipynb
ets_residential_electricity.ipynb
tslm_residential_electricity.ipynb
data/residential_electricity.csv
```
