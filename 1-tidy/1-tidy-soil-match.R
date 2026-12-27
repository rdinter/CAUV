# Match every soil on NRCS's maps of Ohio to a soil in ODT's CAUV table
# Run 0-data/0-soil-db.R (the map-units section), 0-data/0-soil-grid.R, and
#  0-data/0-ohio-cauv.R first.
#
# ODT's CAUV table has no map symbols. It tells county auditors to look up each
#  soil on their county's map by name, and to use "the most comparable" soil in
#  the table when theirs isn't listed (see the Instructions sheet in ODT's
#  spreadsheets). This script does the same for the whole state:
#   1. Break both sets of names into the same parts: soil series, texture,
#      slope, erosion, and phases like "till substratum" or "variant".
#   2. For each NRCS map unit, score every CAUV soil of the same series by how
#      different it is, and keep the closest.
#   3. For the few series that ODT doesn't list, use the CAUV soil of the most
#      similar map unit that did match.
#   4. Decide which map units can be farmed.
#
# tests/validate-soil-match.R checks the results against county auditors' lists.

# ---- start --------------------------------------------------------------

library("tidyverse")

# Create a directory for the data
local_dir <- "1-tidy/soils"
if (!file.exists(local_dir)) dir.create(local_dir, recursive = TRUE)

nrcs <- read_rds("0-data/soils/nrcs_map_units.rds")
cauv <- read_rds("0-data/soils/cauv_soils.rds")

# Acres of each soil that grow crops, from satellite maps
soil_use <- read_rds("0-data/soils/nrcs_soil_use.rds") |>
  select(mukey, acres_cropped, acres_hay_pasture)

# The CAUV tables in use. Each county uses the one from its last reappraisal or
#  update, which is up to three years old (four in some counties after 2026).
value_years <- read_csv("0-data/odt/tax_reappraisals.csv") |>
  filter(year <= max(cauv$year)) |>
  summarise(year = max(year), .by = county) |>
  distinct(year) |>
  arrange(year) |>
  pull(year)

# ---- names --------------------------------------------------------------

# Textures, from NRCS's words to ODT's codes. The number puts them in order from
#  sandy to clayey, to measure how different two textures are. The longer names
#  come first so that "silty clay loam" isn't read as "clay loam".
textures <- tribble(
  ~words,                 ~code,  ~order,
  "very fine sandy loam", "VFSL", 4,
  "coarse sandy loam",    "COSL", 3,
  "fine sandy loam",      "FSL",  3.5,
  "loamy fine sand",      "LFS",  2,
  "loamy coarse sand",    "LCOS", 1.5,
  "silty clay loam",      "SICL", 7,
  "sandy clay loam",      "SCL",  6,
  "silty clay",           "SIC",  8,
  "loamy sand",           "LS",   2,
  "sandy loam",           "SL",   3,
  "clay loam",            "CL",   6.5,
  "silt loam",            "SIL",  5.5,
  "fine sand",            "FS",   1,
  "coarse sand",          "COS",  1,
  "loam",                 "L",    5,
  "sand",                 "S",    1,
  "clay",                 "C",    9,
  "muck",                 "MUCK", 20,
  "peat",                 "MUCK", 20)

# Words in front of the texture, for rock fragments
rocks <- c("channery" = "CN", "gravelly" = "GR", "flaggy" = "FL",
           "shaly" = "SH", "stony" = "ST", "bouldery" = "BY",
           "cobbly" = "CB", "mucky" = "MK", "cherty" = "CH")

texture_pattern <- paste0(
  "\\b(very |extremely |moderately )?(", paste(names(rocks), collapse = "|"),
  ")? ?(", paste(textures$words, collapse = "|"), ")s?( surface)?$")

# Phases: the words after the first comma. NRCS spells them out, ODT shortens
#  them. Both become the short name on the left. Phases that ODT doesn't use,
#  like "ground moraine", are left out.
phases <- tribble(
  ~phase,       ~nrcs,                                       ~odt,
  "variant",    "variant",                                   "V|V\\.",
  "occ_flood",  "occasionally flooded",                      "[O0]F-PH",
  "freq_flood", "frequently flo+ded",                        "FF-PH",
  "rare_flood", "rarely flooded",                            "RF-PH",
  # "Flooded" alone, as in "Toledo silty clay, flooded", is under water most of
  #  the time. Erie and Ottawa counties use ODT's ponded soil for it.
  "ponded",     "ponded|, flo+ded$",                         "PO-PH",
  "overwash",   "overwash",                                  "OV-PH|SILTED",
  "till",       "till substratum|dense till",                "T-SUBS?T?|DEEP TO TILL",
  "bedrock",    "bedrock substratum|moderately deep",        "BR-SUBST",
  "limestone",  "limestone substratum|deep to limestone",    "LM-SUBST|OVER LM|.*TO LM",
  "sandstone",  "sandstone substratum",                      "SS-SUBST",
  "shale",      "shale substratum",                          "SH-SUBST",
  "loamy",      "loamy substratum",                          "L-SUBST|LO-SUBST|M-SUBST",
  "sandy",      "sandy substratum",                          "S-SUBST",
  "gravelly",   "gravelly substratum",                       "GR-SUBST|GRAV-SUBST",
  "clayey",     "clayey substratum|clay substratum",         "C-SUBST|OVER CLAY|LAC-SUBST",
  "silty",      "silty substratum",                          "SI-SUBST",
  "stratified", "stratified substratum",                     "STRAT-SUBST|ST-SUBST",
  "channery",   "channery substratum",                       "CN-SUBST",
  "stony",      "\\bstony|bouldery",                         "STONY|VERY STONY|ST-PH",
  "alkaline",   "alkaline",                                  "ALK-PH\\.?",
  "undrained",  "undrained",                                 "UNDRAINED",
  "drained",    "(?<!un)drained",                            "DRAINED",
  "terrace",    "low terrace",                               "LOW TERRACE",
  "deep",       "deep phase",                                "DEEP-PH",
  "shallow",    "moderately shallow|shallow phase",          "(MOD\\.? ?)?SHAL(LOW)?|SH-PH",
  "thin",       "thin solum",                                "THIN SOLUM",
  "wet",        "moderately wet",                            "MOD\\.WET")

# Land that isn't soil, as it appears in NRCS map unit names
not_soil <- paste0("urban ?land|udorthents|udarents|orthents|epiaquents|",
                   "endoaquents|\\bpits?\\b|quarr|\\bwater\\b|rock outcrop|",
                   "dumps?\\b|\\bmines?\\b|landfill|made land|cut and fill|",
                   "fill land|beach|slickens|highwall|riverwash|gullied|",
                   "marsh|borrow|\\bdam\\b|abandoned canal|alluvial land|",
                   "chemical waste")

# Soil series names, written the same way on both sides
clean_series <- function(x) {
  x |>
    str_to_upper() |>
    str_remove("\\bVARIANT\\b") |>
    str_remove("\\b(VERY|MODERATELY|EXTREMELY)$") |>
    str_replace("^MC ?GARY$", "MC GARY") |>
    str_replace("^MC ?GUFFEY$", "MC GUFFEY") |>
    str_squish()
}

# Which phases are in each piece of text, as a list
find_phases <- function(x, patterns) {
  hits <- map(patterns, function(p) str_detect(x, p))
  map(seq_along(x), function(i) phases$phase[map_lgl(hits, i)])
}

# ---- parse-nrcs ---------------------------------------------------------

# "Miamian-Eldean silt loams, 6 to 12 percent slopes, eroded" becomes
#  series MIAMIAN and ELDEAN, texture SIL, slope 6 to 12, erosion M

slopes_in_name <- str_match(nrcs$muname, "(\\d+)\\s+to\\s+(\\d+)\\s+percent")

nrcs_parts <- nrcs |>
  mutate(name       = str_to_lower(muname),
         # The slope in the name, or the main soil's slope where there is none
         slope_low  = coalesce(as.numeric(slopes_in_name[, 2]), slope_low),
         slope_high = coalesce(as.numeric(slopes_in_name[, 3]), slope_high),
         # ODT's Bulletin 26 says that erosion is slight if the name doesn't
         #  mention it. For a few map symbols that end in 2, like "WeC2", some
         #  auditors use the eroded soil anyway.
         erosion    = case_when(str_detect(name, "severely eroded") ~ 3,
                                str_detect(name, "eroded")          ~ 2,
                                TRUE                                ~ 1),
         phases     = find_phases(name, phases$nrcs),
         # Everything before the first comma: the series and texture
         first      = str_remove(name, ",.*$") |>
           str_remove(" (complex|association)$"),
         tex        = str_match(first, texture_pattern),
         rock       = coalesce(unname(rocks[tex[, 3]]), ""),
         rock       = if_else(rock != "" & coalesce(str_trim(tex[, 2]), "") ==
                                "very", paste0(rock, "V"), rock),
         texture    = textures$code[match(tex[, 4], textures$words)],
         series     = first |>
           str_remove(texture_pattern) |>
           str_remove(" soils$") |>
           str_split("-| and "),
         # Drop urban land and the like, and keep the real soils in order.
         #  A name can have the texture inside ("Genesee loam-Urban land").
         series     = map(series, function(s) {
           s <- s[!str_detect(s, not_soil)] |>
             str_trim() |>
             str_remove(texture_pattern) |>
             clean_series()
           s[s != ""]
         })) |>
  select(-tex, -first)

# ---- parse-cauv ---------------------------------------------------------

# "MIAMIAN-ELDEAN,C" with slope "6-12" and erosion "M" gets the same parts

cauv_values <- cauv |>
  filter(year %in% value_years) |>
  select(id, year, cropland, woodland) |>
  pivot_wider(names_from = year, values_from = c(cropland, woodland))

cauv_parts <- cauv |>
  filter(year == max(year)) |>
  select(id, soil_series, texture, slope, erosion, drainage, prod_index) |>
  # ODT added three soils in 2021 that have no parts in our data, only an id
  mutate(new_soil = is.na(soil_series),
         parts    = str_match(id, "^(.+?)(SICL|SIL)(\\d+-\\d+)(S|M|SE)(W|VP)$"),
         soil_series = if_else(new_soil, parts[, 2], soil_series),
         texture     = if_else(new_soil, parts[, 3], texture),
         slope       = if_else(new_soil, parts[, 4], slope),
         erosion     = if_else(new_soil, parts[, 5], erosion),
         drainage    = if_else(new_soil, parts[, 6], drainage)) |>
  select(-parts, -new_soil)

# The words between commas are phases, apart from C (complex) and AS
#  (association). A few names have a second series after them, like
#  "FRANKSTOWN,V-MERTZ,C".
cauv_words <- cauv_parts$soil_series |>
  str_replace_all(",([^,]*?)-(?=(MERTZ|MILTON|GLYNWOOD))", ",\\1,-") |>
  str_split(",")

cauv_parts <- cauv_parts |>
  mutate(series = map(cauv_words, function(w) {
           paste0(w[1], paste(w[str_detect(w, "^-")], collapse = "")) |>
             str_remove("\\(.*\\)") |>
             str_split_1("-") |>
             clean_series()
         }),
         phases = map(cauv_words, function(w) {
           w     <- str_trim(w[-1])
           w     <- w[!str_detect(w, "^(C\\.?|AS)$|^-")]
           found <- map(phases$odt, function(p) {
             str_detect(w, paste0("^(", p, ")$"))
           })
           # A phase that isn't in the list ("DARK SURFACE") counts as "other",
           #  so that the plain soil is preferred
           c(phases$phase[map_lgl(found, any)],
             if (length(w) > 0 && !all(reduce(found, `|`))) "other")
         }),
         slope_low  = as.numeric(str_extract(slope, "^\\d+")),
         slope_high = as.numeric(str_extract(slope, "\\d+$")),
         erosion    = c(S = 1, M = 2, SE = 3)[erosion],
         rock       = coalesce(str_extract(texture, "^[A-Z]+(?=-)"), ""),
         texture    = str_remove(texture, "^[A-Z]+-")) |>
  left_join(cauv_values, by = "id")

# ---- score --------------------------------------------------------------

# How different a CAUV soil is from a map unit. The points are roughly the
#  difference each thing makes to the productivity index in ODT's table.

texture_order <- distinct(textures, code, order) |> deframe()

drainage_order <- c("Excessively drained" = 1,
                    "Somewhat excessively drained" = 1.5, "Well drained" = 2,
                    "Moderately well drained" = 3,
                    "Somewhat poorly drained" = 4, "Poorly drained" = 5,
                    "Very poorly drained" = 6)
drainage_codes <- c(E = 1, W = 2, MW = 3, SWP = 4, P = 5, VP = 6)

# The series names: is it the same soil, or a mix with one soil in common?
series_points <- function(a, b) {
  case_when(identical(a, b)              ~ 0,
            setequal(a, b)               ~ 0.5,
            a[1] == b[1] & length(b) == 1 ~ 3,
            a[1] == b[1]                 ~ 4,
            a[1] %in% b                  ~ 5,
            TRUE                         ~ 6)
}

# A list of every map unit and CAUV soil with a series in common
nrcs_long <- nrcs_parts |> select(mukey, series) |> unnest(series) |> distinct()
cauv_long <- cauv_parts |> select(id, series) |> unnest(series) |> distinct()

pairs <- inner_join(nrcs_long, cauv_long, by = "series",
                    relationship = "many-to-many") |>
  distinct(mukey, id)

a <- nrcs_parts[match(pairs$mukey, nrcs_parts$mukey), ]
b <- cauv_parts[match(pairs$id, cauv_parts$id), ]

pairs <- pairs |>
  mutate(
    series_diff  = map2_dbl(a$series, b$series, series_points),
    slope_diff   = (abs(a$slope_low - b$slope_low) +
                      abs(a$slope_high - b$slope_high)) / 2,
    slope_diff   = coalesce(slope_diff, 5),
    erosion_diff = abs(a$erosion - b$erosion),
    texture_diff = abs(texture_order[a$texture] - texture_order[b$texture]),
    # Complexes often have no texture. That's a small difference.
    texture_diff = case_when(is.na(a$texture) & is.na(b$texture) ~ 0,
                             is.na(texture_diff)                 ~ 0.2,
                             TRUE ~ pmin(texture_diff, 6)),
    rock_diff    = as.numeric(a$rock != b$rock),
    variant_diff = map2_lgl(a$phases, b$phases, function(x, y)
      ("variant" %in% x) != ("variant" %in% y)),
    phase_diff   = map2_int(a$phases, b$phases, function(x, y)
      length(setdiff(union(x, y), c(intersect(x, y), "variant")))),
    drain_diff   = abs(drainage_order[a$drainage_class] -
                         drainage_codes[b$drainage]),
    drain_diff   = coalesce(unname(drain_diff), 0),
    index_diff   = coalesce(abs(a$nrcs_prod_index - b$prod_index), 0),
    points = series_diff + 0.7 * slope_diff + 3 * erosion_diff +
      1.5 * texture_diff + 2 * rock_diff + 5 * variant_diff +
      0.7 * phase_diff + 0.5 * drain_diff)

# Keep the closest. The productivity index only settles ties, so that it can
#  still be used to check the matches.
best <- pairs |>
  arrange(mukey, round(points, 1), index_diff, id) |>
  distinct(mukey, .keep_all = TRUE)

# ---- unlisted -----------------------------------------------------------

# Series that ODT doesn't list. Compare the map unit with all the ones that did
#  match, on what NRCS knows about them, and borrow the closest one's CAUV soil.

unlisted <- nrcs_parts |>
  filter(lengths(series) > 0, !mukey %in% pairs$mukey, !is.na(slope_high))

# Only borrow from good matches
donors <- nrcs_parts |>
  semi_join(filter(best, points <= 3), by = "mukey")

most_similar <- function(i, from = donors) {
  u <- unlisted[i, ]
  points <-
    0.7 * abs((u$slope_low + u$slope_high) -
                (from$slope_low + from$slope_high)) / 2 +
    3 * abs(u$erosion - from$erosion) +
    1.5 * coalesce(abs(texture_order[u$texture] -
                         texture_order[from$texture]), 1) +
    2 * (u$rock != from$rock) +
    2 * coalesce(abs(drainage_order[u$drainage_class] -
                       drainage_order[from$drainage_class]), 1) +
    # The last word of the taxonomy is the great group, like "Hapludalfs"
    4 * coalesce(word(u$taxonomy, -1) != word(from$taxonomy, -1), TRUE) +
    2 * coalesce(u$taxonomy != from$taxonomy, TRUE) +
    # The productivity index is the best guide, where NRCS has one
    1 * coalesce(abs(u$nrcs_prod_index - from$nrcs_prod_index), 0) +
    # Prefer a soil from the same county
    0.5 * (u$areasymbol != from$areasymbol)
  closest <- which.min(points)
  tibble(mukey = u$mukey, similar_to = from$mukey[closest],
         points = unname(points[closest]))
}

borrowed <- map(seq_len(nrow(unlisted)), most_similar) |>
  bind_rows() |>
  left_join(select(best, similar_to = mukey, id), by = "similar_to")

# ---- combine ------------------------------------------------------------

soil_match <- nrcs_parts |>
  left_join(bind_rows(select(best, mukey, id, points, series_diff,
                             slope_diff, erosion_diff, texture_diff, rock_diff,
                             variant_diff, phase_diff),
                      mutate(borrowed, unlisted = TRUE)), by = "mukey") |>
  mutate(match = case_when(
    lengths(series) == 0 ~ "not soil",
    is.na(id)            ~ "none",
    !is.na(unlisted)     ~ "similar soil",
    # Same series, slope, erosion and texture, give or take the phase
    series_diff <= 0.5 & slope_diff == 0 & erosion_diff == 0 &
      texture_diff <= 0.5 & rock_diff == 0 & !variant_diff &
      phase_diff == 0    ~ "exact",
    series_diff <= 0.5 & slope_diff == 0 & erosion_diff == 0 &
      texture_diff <= 0.5 & rock_diff == 0 & !variant_diff ~ "exact but phase",
    series_diff <= 0.5 & points <= 5 ~ "close",
    series_diff <= 0.5   ~ "same series",
    TRUE                 ~ "one soil of a mix"),
    match = factor(match, levels = c("exact", "exact but phase", "close",
                                     "same series", "one soil of a mix",
                                     "similar soil", "none", "not soil")))

# ---- farmable -----------------------------------------------------------

# Which map units can be farmed? NRCS puts soils in land capability classes.
#  Classes 1 to 4 are suited to crops, and 5 to 8 generally aren't. ODT's table
#  covers slopes up to 25 percent, and steeper land gets the lowest value.
soil_match <- soil_match |>
  mutate(land_capability = as.numeric(land_capability),
         farmable = case_when(
           match %in% c("not soil", "none")  ~ "not soil",
           # Land in town: subdivisions, shopping centers and so on
           str_detect(name, paste0("urban ?land|udorthents|udarents|orthents|",
                                   "cut and fill|\\bpits?\\b|quarr")) ~
             "developed or disturbed",
           slope_low >= 25 | slope_high > 35 ~ "too steep",
           land_capability <= 4              ~ "cropland",
           TRUE                              ~ "pasture or woodland"))

# ---- save ---------------------------------------------------------------

cauv_columns <- cauv_parts |>
  select(id, cauv_series = soil_series, cauv_slope = slope,
         cauv_prod_index = prod_index,
         starts_with("cropland_"), starts_with("woodland_")) |>
  left_join(cauv |> filter(year == max(year)) |>
              select(id, cauv_texture = texture, cauv_erosion = erosion,
                     cauv_drainage = drainage), by = "id")

soil_match <- soil_match |>
  mutate(county = str_remove(areaname, " County, Ohio$")) |>
  select(mukey, areasymbol, county, musym, muname, acres = muacres, farmable,
         match, points, id, slope_low, slope_high, land_capability,
         farmland_class = farmlndcl, nrcs_prod_index) |>
  left_join(cauv_columns, by = "id") |>
  left_join(soil_use, by = "mukey") |>
  # A few tiny map units are too small to show up on the 30-meter maps
  mutate(across(c(acres_cropped, acres_hay_pasture),
                function(x) coalesce(x, 0))) |>
  relocate(acres_cropped, acres_hay_pasture, .after = acres) |>
  relocate(cauv_series, cauv_texture, cauv_slope, cauv_erosion, cauv_drainage,
           cauv_prod_index, .after = id) |>
  # Land too steep for ODT's table gets the lowest value in it: $350 if it's
  #  farmed, as county auditors value it, and $230 if it's wooded
  mutate(across(matches("^(crop|wood)land_\\d{4}$"), function(x) {
    minimum <- min(cauv_columns[[cur_column()]], na.rm = TRUE)
    if_else(farmable == "too steep", minimum, x)
  })) |>
  arrange(areasymbol, musym)

# Stop if a map unit was lost or repeated along the way
stopifnot(nrow(soil_match) == nrow(nrcs), !anyDuplicated(soil_match$mukey))

write_csv(soil_match, paste0(local_dir, "/soil_match.csv"))
write_rds(soil_match, paste0(local_dir, "/soil_match.rds"), compress = "gz")

# How it went, by acres
soil_match |>
  group_by(farmable, match) |>
  summarise(map_units = n(), acres = sum(acres, na.rm = TRUE),
            acres_cropped = sum(acres_cropped),
            .groups = "drop") |>
  print(n = 40)
