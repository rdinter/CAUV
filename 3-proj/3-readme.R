# Keep the projections table in README.md current. This script fills in the
#  table from the averages that 3-projection.R saves, so nobody has to type
#  the numbers. The rest of README.md is left alone.

# ---- start --------------------------------------------------------------

library("tidyverse")

readme  <- "README.md"
summary <- read_csv("3-proj/future/projections_summary.csv",
                    show_col_types = F) |>
  filter(indx == "avg_cauv")

# ---- table --------------------------------------------------------------

# The latest year ODT has published, then the projected years
published <- summary |>
  filter(scenario == "published") |>
  slice_max(year, n = 1) |>
  mutate(row = paste0("| ", year, " (published) | | ",
                      scales::dollar(val, accuracy = 1), " | |"))

projected <- summary |>
  filter(scenario != "published") |>
  mutate(val = scales::dollar(val, accuracy = 1)) |>
  pivot_wider(names_from = scenario, values_from = val) |>
  arrange(year) |>
  mutate(row = paste0("| ", year, " | ", low, " | ", expected, " | ",
                      high, " |"))

new_table <- c("| Tax year | Low | Expected | High |",
               "|---------:|----:|---------:|-----:|",
               published$row, projected$row)

# ---- write --------------------------------------------------------------

# The table sits between two comments in README.md, which don't show up on
#  the website. Replace whatever is between them.
text  <- read_lines(readme)
start <- which(text == "<!-- projections table: start -->")
end   <- which(text == "<!-- projections table: end -->")
if (length(start) != 1 || length(end) != 1 || start > end) {
  stop("README.md needs one start and one end comment around its ",
       "projections table")
}

write_lines(c(text[1:start], "", new_table, "", text[end:length(text)]),
            readme)
