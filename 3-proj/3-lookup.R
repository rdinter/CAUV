# Make the data file behind the soil lookup page (soil-lookup.md)
#
# The page runs in the reader's browser, so everything it shows has to be in
#  one small file: ODT's values, our projections, and which soil each county's
#  map symbol stands for (from 1-tidy/1-tidy-soil-match.R).
#
# Output: assets/data/soil-lookup.json. Each soil and map symbol is on its own
#  line, to keep changes readable in a pull request.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("jsonlite")
source("R/cauv-years.R")

out <- "assets/data/soil-lookup.json"

proj_years <- cauv_proj_years()

cauv <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf)
proj <- read_csv(paste0("3-proj/future/projections_", min(proj_years), "-",
                        max(proj_years), ".csv"), guess_max = Inf)
match <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf)

years <- sort(unique(cauv$year))

# ---- soils --------------------------------------------------------------

# One column per year, in order, with a gap where ODT has no value
wide <- function(column) {
  cauv |>
    select(id, year, value = all_of(column)) |>
    pivot_wider(names_from = year, values_from = value) |>
    arrange(id) |>
    select(id, all_of(as.character(years)))
}
cropland <- wide("cropland")
woodland <- wide("woodland")

soils <- cauv |>
  slice_max(year, by = id, with_ties = FALSE) |>
  arrange(id) |>
  # ODT's own words for the soil, such as "AARON SIL 0-2 S MW"
  unite("name", soil_series, texture, slope, erosion, drainage, sep = " ",
        na.rm = TRUE) |>
  select(id, name, prod_index)

projected <- soils |>
  select(id) |>
  left_join(proj, by = "id") |>
  select(id, all_of(paste0(rep(c("low_", "expected_", "high_"),
                               times = length(proj_years)),
                           rep(proj_years, each = 3))))

stopifnot(identical(soils$id, cropland$id), identical(soils$id, woodland$id),
          identical(soils$id, projected$id))

# ---- map-symbols --------------------------------------------------------

# Position of each soil in the list, counted from 0 as JavaScript does
symbols <- match |>
  filter(!is.na(id)) |>
  mutate(soil = match(id, soils$id) - 1) |>
  arrange(county, musym)
stopifnot(!anyNA(symbols$soil))

# ---- write --------------------------------------------------------------

to_line <- function(...) {
  as.character(toJSON(list(...), auto_unbox = TRUE, na = "null"))
}
numbers <- function(data) unname(as.matrix(select(data, -id)))

crop_values <- numbers(cropland)
wood_values <- numbers(woodland)
proj_values <- numbers(projected)

soil_lines <- map_chr(seq_len(nrow(soils)), function(i) {
  to_line(soils$name[i], soils$prod_index[i], crop_values[i, ],
          wood_values[i, ], proj_values[i, ])
})

county_lines <- symbols |>
  mutate(line = pmap_chr(list(musym, muname, soil, match, farmable, acres),
                         to_line)) |>
  summarise(lines = paste(line, collapse = ",\n"), .by = county) |>
  mutate(lines = paste0('"', county, '": [\n', lines, "\n]"))

dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
writeLines(c("{",
             paste0('"years": ', toJSON(years), ","),
             paste0('"projected_years": ', toJSON(proj_years), ","),
             '"soils": [', paste(soil_lines, collapse = ",\n"), "],",
             '"counties": {', paste(county_lines$lines, collapse = ",\n"),
             "}", "}"), out)

# Read it back, to be sure that a browser can
check <- fromJSON(out, simplifyVector = FALSE)
stopifnot(length(check$soils) == nrow(soils), length(check$counties) == 88)
cat("Wrote", out, "with", nrow(soils), "soils and", nrow(symbols),
    "map symbols\n")
