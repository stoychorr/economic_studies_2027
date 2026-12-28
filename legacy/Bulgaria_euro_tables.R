# Bulgaria, the euro and inflation
# The three tables of Bulgaria_euro_inflation_DiD.xlsx (Contributions, Spec_grid,
# Panel_descriptives) are reproduced here from the data sheets of the same workbook.
# The workbook has to be in the working directory.
# install.packages(c("readxl", "dplyr", "tidyr", "knitr"))

library(readxl)
library(dplyr)
library(tidyr)
library(knitr)

file <- "Bulgaria_euro_inflation_DiD.xlsx"


# 1. Data ---------------------------------------------------------------------
# The country codes are in row 4 and the monthly indices (2025 = 100) start in row 6

codes <- names(read_excel(file, sheet = "Data_ALL", range = "A4:AB4"))

hicp <- bind_rows(
  ALL  = read_excel(file, sheet = "Data_ALL",  skip = 5, col_names = codes),
  CORE = read_excel(file, sheet = "Data_CORE", skip = 5, col_names = codes),
  SERV = read_excel(file, sheet = "Data_SERV", skip = 5, col_names = codes),
  NEIG = read_excel(file, sheet = "Data_NEIG", skip = 5, col_names = codes),
  FOOD = read_excel(file, sheet = "Data_FOOD", skip = 5, col_names = codes),
  NRG  = read_excel(file, sheet = "Data_NRG",  skip = 5, col_names = codes),
  .id = "item")

labels <- c(ALL  = "All items",
            CORE = "Core, excluding energy, food, alcohol and tobacco",
            SERV = "Services",
            NEIG = "Industrial goods excluding energy",
            FOOD = "Food, alcohol and tobacco",
            NRG  = "Energy")

# monthly   100 times the change in the log index from the previous month
# annual    percentage change from the same month of the previous year
# since_dec 100 times the change in the log index from the previous December

hicp <- hicp %>%
  pivot_longer(-c(item, Month), names_to = "country", values_to = "index") %>%
  mutate(year  = as.numeric(format(Month, "%Y")),
         month = as.numeric(format(Month, "%m"))) %>%
  arrange(item, country, Month) %>%
  group_by(item, country) %>%
  mutate(monthly = 100 * (log(index) - log(lag(index))),
         annual  = 100 * (index / lag(index, 12) - 1)) %>%
  group_by(item, country, year) %>%
  mutate(since_dec = cumsum(monthly)) %>%
  ungroup()

euro19  <- c("AT", "BE", "CY", "DE", "EE", "EL", "ES", "FI", "FR", "IE",
             "IT", "LT", "LU", "LV", "MT", "NL", "PT", "SI", "SK")
noneuro <- c("CZ", "DK", "HU", "PL", "RO", "SE")


# 2. Panel_descriptives -------------------------------------------------------

monthly_panel <- hicp %>%
  filter(country %in% c("BG", euro19), year %in% c(2016:2024, 2026), month <= 11) %>%
  mutate(Panel = "Monthly inflation", inflation = monthly)

annual_panel <- hicp %>%
  filter(country %in% c("BG", euro19), year >= 2024) %>%
  mutate(Panel = "Annual inflation", inflation = annual)

descriptives <- bind_rows(monthly_panel, annual_panel) %>%
  mutate(Panel = factor(Panel, levels = c("Monthly inflation", "Annual inflation")),
         Item  = factor(item, levels = c("ALL", "CORE", "SERV", "NEIG", "FOOD", "NRG"),
                        labels = c("All items", "Core", "Services", "Industrial goods", "Food", "Energy"))) %>%
  group_by(Panel, Item, country) %>%
  mutate(country_mean = mean(inflation)) %>%
  group_by(Panel, Item) %>%
  summarise(Observations     = n(),
            Countries        = n_distinct(country),
            Months           = n_distinct(Month),
            Mean             = mean(inflation),
            SD               = sd(inflation),
            `SD between`     = sd(tapply(inflation, country, mean)),
            `SD within`      = sd(inflation - country_mean),
            `Min.`           = min(inflation),
            `Max.`           = max(inflation),
            `Mean, Bulgaria` = mean(inflation[country == "BG"]),
            `Mean, controls` = mean(inflation[country != "BG"]),
            .groups = "drop")

print(kable(descriptives, digits = 2, caption = "Panel_descriptives"))


# 3. Spec_grid ----------------------------------------------------------------
# One regression is run for each item, baseline, control pool and month.
# Inflation since December is regressed on country effects, year effects and
# a dummy for Bulgaria in 2026. The coefficient on the dummy is the excess in points.

baselines <- list("2016 to 2024"          = 2016:2024,
                  "2011 to 2019"          = 2011:2019,
                  "2011 to 2021"          = 2011:2021,
                  "2016 to 2019 and 2024" = c(2016:2019, 2024),
                  "2023 to 2024"          = 2023:2024,
                  "2016 to 2025"          = 2016:2025)

pools <- list("19 euro members"                = euro19,
              "Baltics, Slovakia and Slovenia" = c("EE", "LV", "LT", "SK", "SI"),
              "Non-euro EU"                    = noneuro,
              "All 25"                         = c(euro19, noneuro),
              "19 plus Croatia"                = c(euro19, "HR"))

spec_grid <- data.frame()

for (i in c("ALL", "CORE", "SERV")) {
  for (b in names(baselines)) {
    for (p in names(pools)) {
      for (m in c(1, 2, 11)) {
        d <- filter(hicp, item == i, month == m,
                    year %in% c(baselines[[b]], 2026),
                    country %in% c("BG", pools[[p]]))
        d$bg2026 <- as.numeric(d$country == "BG" & d$year == 2026)
        model <- lm(since_dec ~ bg2026 + factor(country) + factor(year), data = d)
        spec_grid <- rbind(spec_grid,
                           data.frame(Item = labels[[i]], Baseline = b, Pool = p,
                                      Month = month.abb[m], Excess = coef(model)[["bg2026"]]))
      }
    }
  }
}

print(kable(pivot_wider(spec_grid, names_from = Month, values_from = Excess),
            digits = 2, caption = "Spec_grid, excess in points by month of 2026"))


# 4. Contributions ------------------------------------------------------------
# The basket weights of each country and year are recovered with lm, since the all items
# index since December is the weighted sum of its four components. The weights sum to one.
# The same regression as in the grid is then run on the weighted components.

growth <- hicp %>%
  filter(country %in% c("BG", euro19), year %in% c(2016:2024, 2026), month <= 11) %>%
  mutate(percent = 100 * (exp(since_dec / 100) - 1)) %>%
  select(item, country, year, month, percent) %>%
  pivot_wider(names_from = item, values_from = percent)

parts <- data.frame()

for (g in c("BG", euro19)) {
  for (y in c(2016:2024, 2026)) {
    d <- filter(growth, country == g, year == y)
    w <- coef(lm(I(ALL - NRG) ~ 0 + I(SERV - NRG) + I(NEIG - NRG) + I(FOOD - NRG), data = d))
    w <- c(w, 1 - sum(w))
    total <- w[1] * d$SERV + w[2] * d$NEIG + w[3] * d$FOOD + w[4] * d$NRG
    to_log <- 100 * log(1 + total / 100) / total
    parts <- rbind(parts,
                   data.frame(country = g, year = y, month = d$month,
                              SERV = w[1] * d$SERV * to_log,
                              NEIG = w[2] * d$NEIG * to_log,
                              FOOD = w[3] * d$FOOD * to_log,
                              NRG  = w[4] * d$NRG  * to_log,
                              ALL  = 100 * log(1 + d$ALL / 100)))
  }
}

parts$bg2026 <- as.numeric(parts$country == "BG" & parts$year == 2026)

contributions <- data.frame()

for (m in 1:11) {
  model <- lm(cbind(SERV, NEIG, FOOD, NRG, ALL) ~ bg2026 + factor(country) + factor(year),
              data = filter(parts, month == m))
  contributions <- rbind(contributions,
                         data.frame(Month = month.abb[m], t(coef(model)["bg2026", ])))
}

names(contributions) <- c("Month 2026", labels[c("SERV", "NEIG", "FOOD", "NRG", "ALL")])

print(kable(contributions, digits = 2, caption = "Contributions to the all items excess, points"))


# 5. Comparison with the workbook ---------------------------------------------
# The largest absolute difference is printed for each table

book_desc <- read_excel(file, sheet = "Panel_descriptives", skip = 3)
book_grid <- read_excel(file, sheet = "Spec_grid", skip = 2)
book_cont <- read_excel(file, sheet = "Contributions", skip = 2)

names(book_grid) <- c("Item", "Baseline", "Pool", "Month", "Book")
both <- merge(spec_grid, book_grid)

cat("\nPanel_descriptives", max(abs(as.matrix(descriptives[, 3:13]) - as.matrix(book_desc[, 3:13]))),
    "\nSpec_grid", max(abs(both$Excess - both$Book)), "in", nrow(both), "estimates",
    "\nContributions", max(abs(as.matrix(contributions[, 2:6]) - as.matrix(book_cont[, 2:6]))), "\n")
