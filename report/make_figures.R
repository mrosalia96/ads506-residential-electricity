# Figures for the written report.
#
# Run from the repository root:  Rscript report/make_figures.R
# Writes PNG files to report/figures/. The plots are the same as the ones in the
# notebooks, without the in-image titles (the report gives each figure an APA
# number and title instead).

suppressWarnings(suppressPackageStartupMessages({
  library(fpp3)
  library(patchwork)
}))

out_dir <- file.path("report", "figures")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
save_fig <- function(plot, name, height) {
  ggsave(file.path(out_dir, name), plot, width = 6.5, height = height, dpi = 300, bg = "white")
}

navy <- "#1F3354"
orange <- "#D95F27"
base <- 10

# Data and the shared split ---------------------------------------------------
sales <- read.csv("data/residential_electricity.csv") |>
  mutate(Month = yearmonth(as.Date(date)), Sales = residential_million_kwh) |>
  select(Month, Sales) |>
  as_tsibble(index = Month)

window <- sales |> filter_index("2010 Jan" ~ "2026 Jul")
train  <- window |> filter_index(~ "2025 Jul")
test   <- window |> filter_index("2025 Aug" ~ .)
stopifnot(nrow(window) == 199, nrow(train) == 187, nrow(test) == 12)

# Figure 1: full history with a 12-month average ---------------------------------
fig1 <- sales |>
  mutate(MA12 = slider::slide_dbl(Sales, mean, .before = 11, .complete = TRUE)) |>
  ggplot(aes(x = as.Date(Month))) +
  geom_line(aes(y = Sales, colour = "Monthly sales"), linewidth = 0.3) +
  geom_line(data = \(df) filter(df, !is.na(MA12)), aes(y = MA12, colour = "12-month average"), linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2010-01-01"), linetype = "dashed", colour = "grey40") +
  scale_colour_manual(values = c("Monthly sales" = navy, "12-month average" = orange),
                      breaks = c("Monthly sales", "12-month average")) +
  scale_y_continuous(labels = scales::comma) +
  labs(x = NULL, y = "Million kilowatthours", colour = NULL) +
  theme_classic(base_size = base) +
  theme(legend.position = "bottom")
save_fig(fig1, "fig1_full_history.png", 3.2)

# Figure 2: seasonal plot, complete years in the modeling window ---------------
complete <- window |> filter_index("2010 Jan" ~ "2024 Dec")
fig2 <- complete |>
  gg_season(Sales, labels = "none") +
  scale_y_continuous(labels = scales::comma) +
  labs(x = NULL, y = "Million kilowatthours", colour = "Year") +
  theme_classic(base_size = base) +
  theme(legend.position = "right")
save_fig(fig2, "fig2_seasonal_plot.png", 3.6)

# Figure 3: STL decomposition of the modeling window ---------------------------
fig3 <- window |>
  model(STL(Sales ~ season(window = "periodic"))) |>
  components() |>
  autoplot(colour = navy) +
  labs(title = NULL, subtitle = NULL, x = NULL) +
  theme_classic(base_size = base) +
  theme(strip.background = element_blank())
save_fig(fig3, "fig3_stl_window.png", 5.0)

# Figure 4: modeling window and the train/test split ---------------------------
fig4 <- window |>
  ggplot(aes(x = as.Date(Month), y = Sales)) +
  annotate("rect", xmin = as.Date("2025-07-15"), xmax = as.Date("2026-07-20"),
           ymin = -Inf, ymax = Inf, fill = "#F5CDB3", alpha = 0.6) +
  geom_line(colour = navy, linewidth = 0.4) +
  geom_vline(xintercept = as.Date("2025-07-15"), linetype = "dashed", colour = "grey40") +
  annotate("text", x = as.Date("2017-10-01"), y = 174000, label = "Training: Jan 2010 to Jul 2025 (187 months)",
           size = 3.2, colour = "grey20") +
  annotate("text", x = as.Date("2026-01-20"), y = 174000, label = "Test", size = 3.2, colour = "grey20") +
  scale_y_continuous(labels = scales::comma, limits = c(80000, 175000)) +
  labs(x = NULL, y = "Million kilowatthours") +
  theme_classic(base_size = base)
save_fig(fig4, "fig4_modeling_window.png", 3.0)

# Figure 5: ACF of the level and of the 12-month difference -----------------
acf_a <- window |> ACF(Sales, lag_max = 36) |> autoplot() +
  labs(title = "A. Sales", x = "Lag (months)", y = "ACF") + theme_classic(base_size = base)
acf_b <- window |> ACF(difference(Sales, 12), lag_max = 36) |> autoplot() +
  labs(title = "B. After a 12-month difference", x = "Lag (months)", y = "ACF") + theme_classic(base_size = base)
save_fig(acf_a / acf_b, "fig5_acf.png", 4.6)

# Models: the three locked specifications and the benchmark ---------------------
fit_models <- function(.data) {
  .data |>
    model(
      snaive = SNAIVE(Sales),
      ets    = ETS(Sales ~ error("M") + trend("N") + season("M")),
      arima  = ARIMA(Sales ~ 1 + pdq(0, 0, 1) + PDQ(0, 1, 1)),
      tslm   = TSLM(Sales ~ trend() + season())
    )
}
model_names <- c(ets = "ETS(M,N,M)", arima = "ARIMA(0,0,1)(0,1,1)[12] with drift",
                 tslm = "TSLM (trend + month)", snaive = "Seasonal naive")

# Figure 6: test-year forecasts with 80% and 95% intervals -----------------------
fc <- fit_models(train) |> forecast(h = 12)
intervals <- fc |>
  hilo(level = c(80, 95)) |>
  unpack_hilo(c(`80%`, `95%`)) |>
  as_tibble() |>
  mutate(Model = factor(unname(model_names[.model]), levels = unname(model_names)))
recent <- window |> filter_index("2024 Jan" ~ .) |> as_tibble()

fig6 <- ggplot(intervals, aes(x = as.Date(Month))) +
  geom_ribbon(aes(ymin = `95%_lower`, ymax = `95%_upper`, fill = "95% interval")) +
  geom_ribbon(aes(ymin = `80%_lower`, ymax = `80%_upper`, fill = "80% interval")) +
  geom_line(data = recent, aes(x = as.Date(Month), y = Sales, colour = "Actual"), inherit.aes = FALSE, linewidth = 0.4) +
  geom_point(data = as_tibble(test), aes(x = as.Date(Month), y = Sales, colour = "Actual"), size = 0.8, inherit.aes = FALSE) +
  geom_line(aes(y = .mean, colour = "Forecast"), linewidth = 0.4) +
  geom_point(aes(y = .mean, colour = "Forecast"), size = 0.8) +
  geom_vline(xintercept = as.Date("2025-07-15"), linetype = "dashed", colour = "grey40") +
  facet_wrap(~ Model, ncol = 2) +
  scale_fill_manual(values = c("95% interval" = "#F5CDB3", "80% interval" = "#E3A277"),
                    breaks = c("95% interval", "80% interval"), name = NULL) +
  scale_colour_manual(values = c(Actual = navy, Forecast = orange), name = NULL) +
  scale_x_date(date_breaks = "6 months", date_labels = "%b\n%Y") +
  scale_y_continuous(labels = scales::comma) +
  labs(x = NULL, y = "Million kilowatthours") +
  guides(fill = guide_legend(order = 1), colour = guide_legend(order = 2)) +
  theme_classic(base_size = base) +
  theme(legend.position = "top", strip.background = element_blank(),
        strip.text = element_text(face = "bold"))
save_fig(fig6, "fig6_test_forecasts.png", 5.4)

# Figure 7: rolling-origin cross-validation, MAPE by forecast year -------------
cv <- train |> slice(1:(n() - 12)) |> stretch_tsibble(.init = 120, .step = 12)
cv_fc <- fit_models(cv) |> forecast(h = 12)
stopifnot(max(cv_fc$Month) < min(test$Month))

cv_by_year <- cv_fc |>
  as_tibble() |>
  select(.model, Month, .mean) |>
  left_join(as_tibble(train) |> rename(Actual = Sales), by = "Month") |>
  group_by(Year = year(Month), .model) |>
  summarise(MAPE = 100 * mean(abs((Actual - .mean) / Actual)), .groups = "drop") |>
  mutate(Model = factor(unname(model_names[.model]), levels = unname(model_names)))

fig7 <- ggplot(cv_by_year, aes(x = factor(Year), y = MAPE, fill = Model)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  scale_fill_manual(values = c(navy, orange, "#E3A277", "#9AA5B1"), name = NULL) +
  labs(x = "Forecast year", y = "MAPE (%)") +
  guides(fill = guide_legend(nrow = 2)) +
  theme_classic(base_size = base) +
  theme(legend.position = "top")
save_fig(fig7, "fig7_cv_mape.png", 3.4)

cat("Wrote", length(list.files(out_dir, pattern = "\\.png$")), "figures to", out_dir, "\n")
