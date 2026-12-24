# The tax years the pipeline projects: the three years after the latest
#  tax year ODT has published (odt_values_used.csv). Set the environment
#  variable CAUV_PROJ_YEARS (for example "2027:2029") to override.

cauv_last_tax_year <- function(path = "0-data/odt/odt_values_used.csv") {
  odt <- readr::read_csv(path, show_col_types = FALSE)
  max(odt$tax_year[!is.na(odt$corn_yield_odt)])
}

cauv_proj_years <- function() {
  override <- Sys.getenv("CAUV_PROJ_YEARS")
  if (nzchar(override)) return(eval(parse(text = override)))
  cauv_last_tax_year() + 1:3
}

# Future rows to add to a component's data so that it reaches the last
#  projected tax year
cauv_future_years <- function(data_years) {
  last <- max(cauv_proj_years())
  if (max(data_years) >= last) return(numeric(0))
  seq(max(data_years) + 1, last)
}
