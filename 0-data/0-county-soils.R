# The CAUV that county auditors assign to each soil
#
# Some auditors let anyone download their appraisal records. Those list every
#  CAUV parcel by soil and use (cropland, pasture, woodland or conservation),
#  with the acres and value of each. Added up, they show which soils are really
#  enrolled in CAUV, how they're used, and what else is in a county's total.
#
# The records also have owners' names and addresses. This script unzips only the
#  soil and land tables, deletes the rest of the download, and saves totals by
#  soil. Nothing about a single parcel is saved in the repository.
#
# The downloads add up to about 3 GB, and are only made once. To get newer
#  records, delete the county's folder in 0-data/soils/raw/counties.
#
# Six counties' sites have to be opened in a browser. Download the zip file, and
#  put only these files in 0-data/soils/raw/counties/<county>. The other files
#  have names in them.
#   Champaign   Parcel Soil.xml and Parcel Land.xml, from champaignoh.zip
#   Medina      GovernmaxLandExtract.txt, from its newest "land extract"
#   Richland    AGLAND.DAT, from the "Regional" folder
#   Stark       the whole file, cama_data_stark_oh.zip, still zipped
#   Van Wert    LandAg.txt and Land.txt, from VANWERT_OH.zip
#   Washington  TB_ARC_Land.txt, from cama_data.zip

# ---- start --------------------------------------------------------------

library("tidyverse")
library("httr")
library("readxl")
library("xml2")

# Create a directory for the data
local_dir  <- "0-data/soils"
county_dir <- paste0(local_dir, "/raw/counties")
if (!file.exists(county_dir)) dir.create(county_dir, recursive = TRUE)

# ---- sources ------------------------------------------------------------

# Links from each auditor's own download page, December 2026.
#  value_year is the year of the ODT table the records use: the county's last
#  reappraisal or update. Change it when a county moves to a new table.
#  by_hand is TRUE for the counties whose files have to be downloaded in a
#  browser.
#  Kinds of files:
#   xml, xlsx  "Parcel Soil" and "Parcel Land" tables
#   agland     one table of soils, which has the homesites in it too
#   access     the same as agland, inside a Microsoft Access database. Reading it
#               needs mdb-export, from the mdbtools program.
#   governmax  one table of every piece of land in the county
#   stark      the land and total value of every parcel, but not its soils
#   vision     a table of soils, and another of all land with the soils' names
#   arc        one table of every piece of land in the county
sources <- tribble(
  ~county, ~kind, ~value_year, ~url,
  # The link to Adams' zip changes, so this is the page that has it
  "adams",      "governmax", 2025, "http://adamscountyauditor.org",
  "belmont",    "xml",    2024, "https://belmontcountyauditor.org/api/Document/PublicRecordsRequest.zip",
  "brown",      "xml",    2024, "https://realestate.browncountyauditor.org/api/Document/ExtractXML.zip",
  "carroll",    "xml",    2025, "https://carrollcountyauditor.us/api/Document/PublicRecords.zip",
  "champaign",  "xml",    2025, "https://auditor.co.champaign.oh.us/Posts?category=CAMA+Data",
  "clermont",   "agland", 2026, "https://www.clermontauditor.org/wp-content/uploads/PublicAccess/CLERMONT_AA407.ZIP",
  "clinton",    "xml",    2023, "https://clintoncountyauditor.org/api/Document/PublicRecordsXML.zip",
  "erie",       "xml",    2024, "https://auditor.eriecounty.oh.gov/api/Document/PublicRecordsRequest.zip",
  "fairfield",  "agland", 2025, "https://share.pivotpoint.us/oh/fairfield/cama/fairfieldaa407.zip",
  "fayette",    "xml",    2024, "https://www.fayettecountyauditor.org/api/Document/PublicRecordsRequest.zip",
  "holmes",     "xml",    2025, "https://www.holmescountyauditor.org/api/Document/PublicRecordsXml.zip",
  "huron",      "xml",    2024, "https://huron-auditor-public.issg.io/api/Document/PublicRecords.zip",
  "knox",       "xml",    2023, "https://auditor.knoxcounty.oh.gov/api/Media?p=Documents/PublicRecords.zip",
  "logan",      "xml",    2025, "https://realestate.logancountyohio.gov/api/Document/PublicRecordsXML.zip",
  "lorain",     "xml",    2024, "https://loraincountyauditor.gov/api/Document/PublicRecordsXML.zip",
  "medina",     "governmax", 2025, "https://medinacountyauditor.org/download-data.htm",
  "morgan",     "xml",    2024, "https://www.morgancountyauditor.org/api/Document/XMLExtract.zip",
  "ottawa",     "xlsx",   2024, "https://auditor.co.ottawa.oh.us/api/Document/PublicRecordsExtract.zip",
  "pickaway",   "access", 2026, "https://share.pivotpoint.us/oh/pickaway/cama/pickawayoh.zip",
  "richland",   "agland", 2026, "https://www.richlandcountyoh.gov/departments/auditor/camadata",
  "seneca",     "xml",    2023, "https://senecacountyauditoroh.gov/api/Media?p=Documents/PublicRecords.zip",
  "stark",      "stark",  2024, "https://portal-starkcountyohio.opendata.arcgis.com/pages/data-downloads",
  "tuscarawas", "xml",    2025, "https://auditor.co.tuscarawas.oh.us/media/Documents/PublicRecordsXML.zip",
  "van wert",   "vision", 2026, "https://auditor.vanwertcountyohio.gov/Posts",
  "washington", "arc",    2025, "https://auditorwashingtoncountyohio.gov/Posts?category=Data+Downloads") |>
  mutate(by_hand = county %in% c("champaign", "medina", "richland", "stark",
                                 "van wert", "washington"))

# ---- download -----------------------------------------------------------

tables <- list(xml    = c("Parcel Soil.xml", "Parcel Land.xml"),
               xlsx   = c("Parcel Soil.xlsx", "Parcel Land.xlsx"),
               agland = "AGLAND.DAT",
               access = "Pickawayoh.mdb",
               governmax = "GovernmaxLandExtract.txt",
               stark  = "cama_data_stark_oh.zip",
               vision = c("LandAg.txt", "Land.txt"),
               arc    = "TB_ARC_Land.txt")

# The end of Adams' zip file is missing, so unzip() can't open it. The table we
#  need is complete. This finds it by its name and saves its compressed bytes as
#  a .gz file, which R can read.
unzip_broken <- function(zipped, wanted, folder) {
  bytes <- readBin(zipped, "raw", file.size(zipped))
  # Each file starts with "PK", a header of 30 bytes, and its name
  start <- grepRaw(paste0("PK\x03\x04.{26}", wanted), bytes)
  if (length(start) == 0) stop(wanted, " isn't in the zip file")
  # Numbers are stored with the smallest byte first
  number <- function(from, size) {
    sum(as.integer(bytes[start + from + seq_len(size) - 1]) *
          256^(seq_len(size) - 1))
  }
  first  <- start + 30 + number(26, 2) + number(28, 2)
  packed <- bytes[first + seq_len(number(18, 4)) - 1]
  gz <- tempfile(fileext = ".gz")
  writeBin(c(as.raw(c(0x1f, 0x8b, 8, 0, 0, 0, 0, 0, 0, 3)), packed,
             bytes[start + 14:17], bytes[start + 22:25]), gz)
  on.exit(unlink(gz))
  size <- number(22, 4)
  opened <- gzfile(gz, "rb")
  table <- readBin(opened, "raw", size)
  close(opened)
  if (length(table) != size) stop(wanted, " is damaged")
  writeBin(table, file.path(folder, wanted))
}

pwalk(sources, function(county, kind, url, by_hand, ...) {
  folder <- paste0(county_dir, "/", county)
  wanted <- tables[[kind]]
  soils  <- if (kind == "access") "agland.csv" else wanted
  if (all(file.exists(file.path(folder, soils)))) return(invisible())
  if (by_hand) {
    stop("Download ", county, "'s records by hand from ", url, " and put ",
         paste(wanted, collapse = " and "), " in ", folder)
  }

  dir.create(folder, showWarnings = FALSE)
  zipped <- tempfile(fileext = ".zip")
  on.exit(unlink(zipped))
  message("Downloading ", county)
  if (county == "adams") {
    links <- read_html(url) |> xml_find_all("//a") |> xml_attr("href")
    url   <- str_subset(links, "\\.zip")[1]
  }
  RETRY("GET", url, write_disk(zipped, overwrite = TRUE), times = 3,
        pause_base = 10, timeout(1200)) |>
    stop_for_status()
  if (county == "adams") {
    unzip_broken(zipped, wanted, folder)
  } else {
    unzip(zipped, files = wanted, exdir = folder)
  }

  if (kind == "access") {
    # Take out the soil table, and delete the database
    database <- file.path(folder, wanted)
    status <- system2("mdb-export", c(shQuote(database), "AglandDAT"),
                      stdout = file.path(folder, "agland.csv"))
    unlink(database)
    if (status != 0) stop("Install mdbtools to read ", county, "'s records")
  }
})

# ---- read ---------------------------------------------------------------

# Every row of an xml table, as text
read_rows <- function(file, columns) {
  rows <- read_xml(file) |> xml_children()
  map(set_names(columns), function(x) xml_attr(rows, x)) |> as_tibble()
}

# Soil and land lines from the "Parcel Soil" and "Parcel Land" tables. The
#  parcel's number is only used here, to find the land lines of CAUV parcels.
read_parcel <- function(folder, kind) {
  soil_columns <- c("Property_ID", "Tax_Year", "Type", "Use", "Acres", "Value")
  land_columns <- c("Property_ID", "Tax_Year", "Type", "Dim1", "Label",
                    "Final_Value")
  if (kind == "xml") {
    soils <- read_rows(paste0(folder, "/Parcel Soil.xml"), soil_columns)
    land  <- read_rows(paste0(folder, "/Parcel Land.xml"), land_columns)
  } else {
    read_sheet <- function(file, columns) {
      sheet <- read_excel(file, col_types = "text")
      names(sheet) <- str_replace_all(names(sheet), " ", "_")
      select(sheet, all_of(columns))
    }
    soils <- read_sheet(paste0(folder, "/Parcel Soil.xlsx"), soil_columns)
    land  <- read_sheet(paste0(folder, "/Parcel Land.xlsx"), land_columns)
  }
  # Some counties include earlier years. Keep the newest.
  soils <- soils |>
    mutate(across(c(Tax_Year, Acres, Value), as.numeric)) |>
    filter(Tax_Year == max(Tax_Year))
  # Land on these parcels that isn't farmed, like the homesite
  land <- land |>
    mutate(across(c(Tax_Year, Dim1, Final_Value), as.numeric)) |>
    filter(Tax_Year == max(soils$Tax_Year),
           Property_ID %in% soils$Property_ID,
           str_detect(Type, paste0("(?i)home ?site|residual|primary|secondary|",
                                   "undeveloped|small acreage|solar|trailer|",
                                   "tower|well site|non cauv"))) |>
    transmute(parcel = Property_ID, tax_year = Tax_Year,
              symbol = NA_character_, soil_name = NA_character_,
              use   = if_else(str_detect(Type, "(?i)home ?site"), "homesite",
                              "other land"),
              acres = if_else(Label == "Acres", Dim1, 0), value = Final_Value)
  soils |>
    transmute(parcel = Property_ID, tax_year = Tax_Year,
              # "MRB-MORRISTOWN LOAM" is the map symbol and the name
              symbol    = str_to_upper(str_extract(Type, "^[^-]+")),
              soil_name = str_remove(Type, "^[^-]+-"),
              use = Use, acres = Acres, value = Value) |>
    bind_rows(land)
}

read_agland <- function(file) {
  read_csv(file, col_types = cols(.default = "c"),
           name_repair = "unique_quiet") |>
    transmute(parcel = PARID, tax_year = as.numeric(TAXYR),
              symbol = str_to_upper(SOIL), soil_name = NA_character_,
              # The homesites are in the same table, with a code for the soil
              use = case_when(SOIL %in% c("HOME", "HM1") ~ "homesite",
                              SOIL %in% c("RES", "PRIME", "SCND", "PR1", "PR2") ~
                                "other land",
                              str_detect(SOIL, "^CRP") ~ "crp",
                              TRUE ~ USE),
              acres = as.numeric(ACRES), value = as.numeric(SOILVAL))
}

# Medina and Adams list the land of a CAUV parcel twice: at market value (AgUse
#  is N) and by soil (AgUse is Y). The soils replace all of the market land
#  except the homesites and the road, which has no value. Homesites are land
#  types 9 and 11 in Medina, and AH and H in Adams. Adams also has a few sites
#  at market price (S1 to S3) with the soils.
read_governmax <- function(file) {
  rows <- read_delim(file, delim = "|", quote = "", trim_ws = TRUE,
                     col_types = cols(.default = "c"),
                     name_repair = "unique_quiet") |>
    transmute(parcel = PropertyNumber, tax_year = 2025, AgUse, LandType,
              symbol = str_to_upper(SoilType), soil_name = NA_character_,
              use = case_when(LandType %in% c("AH", "H") ~ "homesite",
                              LandType %in% c("S1", "S2", "S3") ~ "other land",
                              SoilType == "CRP" | LandType == "CV" ~
                                "conservation",
                              LandUsageType == "C" ~ "cropland",
                              LandUsageType == "P" ~ "pasture",
                              LandUsageType == "W" ~ "woodland",
                              TRUE                 ~ "other"),
              acres = as.numeric(NumAcres),
              # Slivers worth less than $5 have no value
              value = coalesce(as.numeric(AssessValue), 0))
  soils <- filter(rows, AgUse == "Y")
  homes <- rows |>
    filter(AgUse == "N", LandType %in% c("9", "11", "AH", "H"),
           parcel %in% soils$parcel) |>
    mutate(use = "homesite")
  bind_rows(soils, homes) |>
    select(-AgUse, -LandType)
}

# Read a table with | between the columns, as text
read_bars <- function(file) {
  read_delim(file, delim = "|", col_types = cols(.default = "c"),
             name_repair = "unique_quiet")
}

# Van Wert's table of soils has the CAUV values, and its table of all land has
#  the soils' names. Land that's only in the second table isn't priced by its
#  soil.
read_vision <- function(folder) {
  land <- read_bars(paste0(folder, "/Land.txt")) |>
    transmute(parcel = LND_PID, line = LND_LINE_NUM, symbol = LND_LOT_TYPE,
              soil_name = LND_LOT_TYPE_DESC,
              # Some lines are measured in feet
              land_acres = if_else(LND_UNIT_TYPE == "AC",
                                   as.numeric(LND_UNITS), 0),
              land_value = as.numeric(LND_APPRAIS_VAL))
  soils <- read_bars(paste0(folder, "/LandAg.txt")) |>
    filter(LDA_SRC == "A") |>
    transmute(parcel = LDA_PID, line = LDA_MKT_LINE_NUM, type = LDA_TYPE,
              acres = as.numeric(LDA_ACRES),
              rate = as.numeric(LDA_UNIT_PRICE),
              value = as.numeric(LDA_APPRAIS_VAL))
  other <- land |>
    filter(parcel %in% soils$parcel) |>
    anti_join(soils, by = c("parcel", "line")) |>
    filter(land_value > 0) |>
    transmute(parcel, use = if_else(symbol %in% "HS", "homesite", "other land"),
              acres = land_acres, value = land_value)
  soils |>
    left_join(select(land, parcel, line, symbol, soil_name),
              by = c("parcel", "line")) |>
    # Cropland is worth at least $350, so $230 means it's in a conservation
    #  program
    mutate(use = if_else(type == "C" & rate == 230, "conservation", type)) |>
    select(parcel, symbol, soil_name, use, acres, value) |>
    bind_rows(other) |>
    mutate(tax_year = 2026)
}

# Washington has its own numbers for soils, which aren't on NRCS's maps. The file
#  doesn't have a year. It's from December 2026.
read_arc <- function(file) {
  rows <- read_bars(file) |>
    filter(Code != "ADJ")
  in_cauv <- unique(rows$Parcel[rows$`Qualifies For CAUV` == "1"])
  rows |>
    filter(Parcel %in% in_cauv) |>
    transmute(parcel = Parcel, tax_year = 2026, symbol = Soil,
              soil_name = `Soil Description`,
              use = case_when(Code == "HS"                   ~ "homesite",
                              `Qualifies For CAUV` != "1"    ~ "other land",
                              Code == "CR"                   ~ "cropland",
                              Code %in% c("PA", "PA2")       ~ "pasture",
                              Code == "WD"                   ~ "woodland",
                              TRUE                           ~ "other"),
              acres = as.numeric(Acres),
              value = if_else(use %in% c("homesite", "other land"),
                              as.numeric(Value), as.numeric(`CAUV Value`)))
}

# Stark doesn't say which soils a parcel has. But it lists every piece of land at
#  market price, and the parcel's total with CAUV. Only the tillable land,
#  pasture and woods get CAUV values. Everything else stays at market price, so
#  taking that away from the total leaves the value of the soils.
read_stark <- function(file) {
  # Read only the columns we need, and leave the names in the zip file
  parcels <- read_csv(unz(file, "SC_EXP_BASE.csv"),
                      col_select = c(PARCEL_ID, APPR_LAND_VAL,
                                     CAUV_MKT_VAL_DEFERRED),
                      col_types = cols(PARCEL_ID = "c", .default = "d")) |>
    filter(CAUV_MKT_VAL_DEFERRED != 0) |>
    distinct(PARCEL_ID, .keep_all = TRUE)
  land <- read_csv(unz(file, "SC_EXP_LAND.csv"),
                   col_types = cols(PARCEL_ID = "c", LAND_TYPE = "c",
                                    METHOD = "c", ROLL_TYPE = "c",
                                    ADJ_REASON = "c", .default = "d")) |>
    semi_join(parcels, by = "PARCEL_ID") |>
    mutate(type = str_sub(LAND_TYPE, 1, 2),
           use = case_when(type %in% c("90", "45") ~ "farmed",
                           type == "97"            ~ "woodland",
                           type %in% c("01", "02") ~ "homesite",
                           TRUE                    ~ "other land"),
           acres = coalesce(ACRES, 0),
           value = coalesce(OVERRIDE_VAL, PRICE, 0))
  
  soils <- land |>
    group_by(PARCEL_ID) |>
    summarise(farmed = sum(acres[use == "farmed"]),
              woodland = sum(acres[use == "woodland"]),
              market = sum(value[use %in% c("homesite", "other land")])) |>
    inner_join(parcels, by = "PARCEL_ID") |>
    mutate(soil_value = APPR_LAND_VAL - market)
  
  # Test it on parcels where the only CAUV land is woods. ODT's value for those
  #  is $230 an acre.
  woods <- filter(soils, farmed == 0, woodland > 5)
  stopifnot(nrow(woods) > 100,
            abs(median(woods$soil_value / woods$woodland) - 230) < 5)
  
  bind_rows(
    # Woods are worth $230 an acre, and the farmed land is the rest
    soils |>
      mutate(woodland_value = pmin(230 * woodland, soil_value),
             farmed_value = soil_value - woodland_value) |>
      select(PARCEL_ID, farmed, woodland, farmed_value, woodland_value) |>
      pivot_longer(c(farmed, woodland), names_to = "use",
                   values_to = "acres") |>
      mutate(value = if_else(use == "farmed", farmed_value, woodland_value)) |>
      filter(acres > 0 | value > 0),
    filter(land, use %in% c("homesite", "other land"))
  ) |>
    transmute(parcel = PARCEL_ID, tax_year = max(land$TAX_YEAR),
              symbol = NA_character_, soil_name = NA_character_, use, acres,
              value)
}

lines <- pmap(sources, function(county, kind, value_year, ...) {
  folder <- paste0(county_dir, "/", county)
  rows <- switch(kind,
                 agland = read_agland(paste0(folder, "/AGLAND.DAT")),
                 access = read_agland(paste0(folder, "/agland.csv")),
                 governmax = read_governmax(paste0(folder, "/",
                                                   tables[[kind]])),
                 stark = read_stark(paste0(folder, "/", tables[[kind]])),
                 vision = read_vision(folder),
                 arc = read_arc(paste0(folder, "/", tables[[kind]])),
                 read_parcel(folder, kind))
  mutate(rows, county = county, value_year = value_year)
}) |>
  bind_rows()

# ---- uses ---------------------------------------------------------------

# Each county has its own names for the uses
lines <- lines |>
  filter(!is.na(acres)) |>
  mutate(use = case_when(
    # Stark's cropland and pasture can't be separated, so they're "farmed"
    use %in% c("homesite", "other land", "farmed") ~ use,
    str_detect(use, "(?i)crop|till|^c$")      ~ "cropland",
    str_detect(use, "(?i)past|^p$")           ~ "pasture",
    str_detect(use, "(?i)wood|^w$")           ~ "woodland",
    # CRP, GRP and WRP are federal conservation programs. Pickaway's code R
    #  isn't explained, but all of its land gets the conservation value,
    #  whatever the soil
    str_detect(use, "(?i)cons|crp|grp|wrp|^con|^r$") ~ "conservation",
    # Roads, ponds, waste land and so on
    TRUE                                      ~ "other"))

# ---- save ---------------------------------------------------------------

# By soil and use. Stark isn't in this one.
county_soils <- lines |>
  filter(!use %in% c("homesite", "other land"), county != "stark") |>
  group_by(county, tax_year, value_year, symbol, use) |>
  summarise(soil_name = first(na.omit(soil_name)), parcels = n_distinct(parcel),
            # The value per acre, from lines big enough for rounding not to matter
            rate  = round(median(value[acres >= 0.5] / acres[acres >= 0.5]), -1),
            acres = round(sum(acres), 1), value = sum(value),
            .groups = "drop") |>
  relocate(soil_name, .after = symbol) |>
  arrange(county, symbol, use)

# By county and use, including the land that isn't priced by its soil
county_parts <- lines |>
  group_by(county, tax_year, value_year, use) |>
  summarise(parcels = n_distinct(parcel), acres = round(sum(acres), 1),
            value = sum(value, na.rm = TRUE), .groups = "drop") |>
  arrange(county, use)

# Stop if a county's records weren't read
stopifnot(setequal(county_parts$county, sources$county),
          setequal(county_soils$county, setdiff(sources$county, "stark")),
          all(county_parts$acres >= 0))

write_csv(county_soils, paste0(local_dir, "/county_soil_use.csv"))
write_rds(county_soils, paste0(local_dir, "/county_soil_use.rds"),
          compress = "gz")
write_csv(county_parts, paste0(local_dir, "/county_cauv_parts.csv"))
write_rds(county_parts, paste0(local_dir, "/county_cauv_parts.rds"),
          compress = "gz")

county_parts |>
  mutate(value = round(value / 1e6, 1), acres = round(acres)) |>
  as.data.frame() |>
  print()

# ---- single-fields ------------------------------------------------------

# An auditor can adjust the value of a single field, for flooding and the like.
#  How often is a field's value different from the county's usual value for its
#  soil? Small fields are left out, because their values are rounded.
fields <- lines |>
  filter(use == "cropland", county != "stark", acres >= 2) |>
  mutate(rate = value / acres) |>
  mutate(usual = round(median(rate), -1), fields = n(),
         .by = c(county, symbol)) |>
  filter(fields >= 5) |>
  mutate(different = abs(rate - usual) > pmax(20, 0.02 * usual))
cat("\nCropland entries with a different value from the rest of their soil: ",
    round(100 * mean(fields$different), 2), "%. By county:\n", sep = "")
fields |>
  summarise(entries = n(), different = round(mean(different), 4),
            .by = county) |>
  arrange(desc(different)) |>
  as.data.frame() |>
  print()
