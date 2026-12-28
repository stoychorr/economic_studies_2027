# A currency changeover with a delayed bill? Estimating the late effects of euro adoption in Bulgaria

Replication files of the paper by Stoycho Rusinov. The Excel files are the main source of the numbers. The R file repeats every estimate as a check.

## Folders

| Folder | What is inside |
|---|---|
| `paper` | The manuscript |
| `data` | `Bulgaria_euro_inflation_DiD.xlsx`, the monthly HICP indices, one sheet per item. Everything starts here |
| `figures` | One folder per figure of the main text, each with its Excel file |
| `tests` | `test.xlsx` rebuilds the estimates by hand. `df.xlsx`, `annual.xlsx` and `seasonal.xlsx` are the panels |
| `labour_costs` | `labour_cost_regressions.xlsx`, the regressions of Table 7 with LINEST |
| `R` | `DOCUMENTATION_CLEANED.Rmd` and its knitted HTML |
| `sources` | Two reports cited in the paper |
| `old` | Earlier files that nothing depends on |

## Where each result comes from

| In the paper | Excel | Section of the R file |
|---|---|---|
| Table 1 | `tests/test.xlsx`, sheet `Descriptives` | Table 1 |
| Table 2 | `tests/test.xlsx`, sheet `Table_2` | Table 2 |
| Table 3 | `tests/test.xlsx`, sheet `Table_3` | Table 3 |
| Table 4 | `tests/test.xlsx`, sheet `Table_4` (all items) | Table 4 |
| Tables 5 and 6 | | Tables 5 and 6 |
| Table 7 | `labour_costs/labour_cost_regressions.xlsx` | Numbers quoted in the text |
| Figure 1 | `figures/figure_1/fig1.xlsx` | |
| Figure 2 and Appendix 1A | `figures/figure_2/fig4.xlsx` | |
| Figure 3 | `figures/figure_3/fig5.xlsx` | |
| Tables A1 to A5, Figures A1 to A12 | | Under the same names |
| Numbers in the text that are in no table | | Numbers quoted in the text, the last section |

## Running the R file

Keep the folders as they are, open `R/DOCUMENTATION_CLEANED.Rmd` and knit it. It takes about a minute and needs `readxl`, `dplyr`, `tidyr`, `fixest`, `synthdid`, `ri2`, `ggplot2`, `knitr` and `rmarkdown`.

## Revised values

Three October 2026 values for Austria were revised by Eurostat on 17 December 2026 and were updated here in every file.

| Item | Before | Now | Source |
|---|---|---|---|
| All items | 104.26 | 104.24 | https://www.statistik.at/fileadmin/announcement/2026/12/20261217VPINovember2026EN.pdf |
| Energy | 115.09 | 114.91 | https://fred.stlouisfed.org/data/ENRGY0ATM086NEST |
| Services | 105.06 | 105.07 | https://fred.stlouisfed.org/data/SERV00ATM086NEST |

The panels in `tests` and in `figures/figure_3/fig5.xlsx` are pasted values, so a new revision has to be pasted there as well.
