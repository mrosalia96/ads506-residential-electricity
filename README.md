# ADS 506 Final Project: U.S. Residential Electricity Sales

Team 9: Mason Delan, Michael Rosalia, Vince Garcia

This project forecasts monthly U.S. residential electricity sales 12 months ahead. Sales climbed about 150% from 1973 to 2010, then only about 5% from 2010 to 2025. A 12-month forecast based on the calendar is already about 2½% off. Weather is what is left.

## Findings

- **The long climb ended around 2010.** Annual sales grew about 2.5% a year from 1973 to 2010 and about 0.3% a year from 2010 to 2025, so every model is fit on January 2010 onward.
- **The seasonal peak moved from winter to summer.** In the 1970s January was the busiest month. Since 2015 July is about 30% above a typical month and January about 12%.
- **Three models, nearly tied.** On the test year (August 2025 to July 2026), ETS(M,N,M) is 2.34% off, the trend-and-month regression 2.44%, and ARIMA(0,0,1)(0,1,1)[12] with drift 2.52%.
- **The benchmark result depends on the year.** A seasonal naïve forecast (copy last year) is 1.59% off on the test year and beats all three models. Over five more forecast years inside the training sample (2020 to 2024), all three models beat it (3.96% to 4.21% against 5.03%).
- **Every model misses the same months.** The largest misses are heating and cooling months (August 2025, February 2026, July 2026). None of the models uses temperature, so heating and cooling degree days are the next step.

## Data

Residential sales to ultimate customers, from the EIA Monthly Energy Review, Table 7.6 (series ESRCPUS). Values are million kilowatthours. The series is monthly, January 1973 through July 2026, with no gaps.

Source: [EIA Monthly Energy Review, Table 7.6](https://www.eia.gov/totalenergy/data/browser/?tbl=T07.06)

A copy of the series is in `data/residential_electricity.csv`.

| Column | Description |
| --- | --- |
| `date` | First day of the month |
| `residential_million_kwh` | Residential electricity sales, million kWh |

## Notebooks

Every notebook is Jupyter, written in R with `fpp3`, and reads `data/residential_electricity.csv`. Every forecasting notebook uses the same split: train January 2010 through July 2025, test August 2025 through July 2026.

| Notebook | What it does | Lead |
| --- | --- | --- |
| `eda_residential_electricity.ipynb` | The long climb, the shape of a year, data quality, and the differencing and transformation checks | Michael Rosalia |
| `eda_report_checks.ipynb` | The summary statistics, growth rates, unit-root tests, and other numbers behind the written report | Mason Delan |
| `ets_residential_electricity.ipynb` | Exponential smoothing. The kept model, ETS(M,N,M), is about 2.3% off on the test year | Mason Delan |
| `arima_residential_electricity.ipynb` | ARIMA, with the order chosen by rolling-origin forecasts inside the training sample. The kept model is about 2.5% off on the test year | Michael Rosalia |
| `tslm_residential_electricity.ipynb` | Regression on trend and month. The kept model is about 2.4% off on the test year. A Fourier version and a log-difference version do worse | Vince Garcia |
| `model_comparison_residential_electricity.ipynb` | The three kept models against a seasonal naïve benchmark: test-year accuracy, prediction-interval coverage, residual checks, and rolling-origin cross-validation over 2020 to 2024 | Team |

## Reproducing the analysis

1. Install R (4.3 or later; the notebooks were run on R 4.3.3 and 4.4.2) and the packages:

   ```r
   install.packages(c("fpp3", "urca", "patchwork", "slider", "IRkernel"))
   IRkernel::installspec()
   ```

2. Install Jupyter (`pip install jupyter`), clone this repository, and start Jupyter from the repository root so the relative path `data/residential_electricity.csv` resolves.
3. Run the notebooks in this order: the two EDA notebooks, then ETS, ARIMA, and TSLM in any order, then the model comparison. Each notebook stands alone, so any one can also be run by itself. To run one from the command line:

   ```bash
   jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=ir model_comparison_residential_electricity.ipynb
   ```

No random numbers are drawn anywhere, so a fresh run gives the same numbers.

## Written report

The final written report is in `report/` as a Word document and a PDF.
