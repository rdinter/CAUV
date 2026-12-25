# Ohio Taxation statistics:
# https://tax.ohio.gov/government/real-state/cauv
# ODT publishes an "Explanation of YYYY calculations" PDF for each tax year.
#  The files live on the state's asset server (PDFs under image/upload/).
#  tax.ohio.gov itself blocks scripted requests (checked 2026-12), so new
#  links are found by browsing the page above and added to expl_files below.

# ---- start --------------------------------------------------------------

library("tidyverse")

folder_create <- function(x, y = "") {
  temp <- paste0(y, x)
  if (!file.exists(temp)) dir.create(temp, recursive = T)
  return(temp)
}

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
explainers   <- folder_create("/explainers", local_dir)

# Header to bypass tax.ohio forcing 403 errors
moz_head <- c("user-agent" =
                paste0("Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:73.0) ",
                       "Gecko/20100101 Firefox/73.0"))

# ---- explainers ---------------------------------------------------------

# Need to update the links, see top of file
base_url   <- "https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/"

expl_files <- c("2009" = paste0("real_property/cauv_2009_explanation_of_",
                                "the_cauv_calculation.pdf"),
                "2010" = "real_property/cauv_memorandum_2010.pdf",
                "2011" = paste0("real_property/explanation%20of%202011%20cauv",
                                "%20calculation%20-%20final.pdf"),
                "2012" = "personal_property/cauv%202012%20revised%20explanation.pdf",
                "2013" = "personal_property/explanation_of_2013_calculations.pdf",
                "2014" = "personal_property/explanation%202014.pdf",
                "2015" = "personal_property/explanation2015.pdf",
                "2016" = "personal_property/explanation2016.pdf",
                "2017" = "personal_property/explanation2017.pdf",
                "2018" = "personal_property/explanation2018.pdf",
                "2019" = "personal_property/explanation2019.pdf",
                "2020" = "real_property/2020explanationwithexhibits.pdf",
                "2021" = "real_property/2021explanationwithexhibits.pdf",
                "2022" = "real_property/2022Explanationwithexhibts.pdf",
                "2023" = "real_property/2023explanationwithexhibts.pdf",
                "2024" = "real_property/2024explanationwithexhibts.pdf",
                "2025" = "real_property/2025explanationwithexhibts.pdf",
                "2026" = "real_property/2026explanationwithexhibts.pdf")

expl_urls  <- paste0(base_url, expl_files)
expl_local <- paste0(explainers, "/Explanation of ", names(expl_files),
                     " calculations.pdf")

map2(expl_urls, expl_local, function(x, file_name) {
  if (!file.exists(file_name)) {
    tryCatch(download.file(x, file_name, mode = "wb", headers = moz_head),
             error = function(e) {
               if (file.exists(file_name)) file.remove(file_name)
               warning("Could not download ", x, ": ", conditionMessage(e))
             })
  }
})

# ---- text ---------------------------------------------------------------

# Save the text of each PDF, for 0-odt-values.R to read, with the pages
#  marked the same way as in the OCR files. The PDFs before 2020 are scans
#  with no usable text: see explainers/ocr/. This needs pdftotext (from
#  poppler-utils), but only for a PDF that is new.
text_dir <- folder_create("/text", explainers)

save_text <- function(pdf, text) {
  if (Sys.which("pdftotext") == "") {
    warning("Install poppler-utils (pdftotext) to save the text of ", pdf)
    return(invisible())
  }
  lines <- system2("pdftotext", c("-layout", "-enc", "UTF-8",
                                  shQuote(pdf), "-"), stdout = TRUE)
  # pdftotext starts each new page with a form feed, and ends with one
  if (last(lines) == "\f") lines <- head(lines, -1)
  page   <- cumsum(str_count(lines, "\f")) + 1
  starts <- which(!duplicated(page))
  lines  <- str_remove_all(lines, "\f")
  lines[starts] <- paste0("===== PAGE ", page[starts], " =====\n",
                          lines[starts])
  write_lines(str_trim(lines, "right"), text)
}

expl_text <- paste0(text_dir, "/", names(expl_files), ".txt")
to_save   <- names(expl_files) >= "2020" & file.exists(expl_local) &
  !file.exists(expl_text)
walk2(expl_local[to_save], expl_text[to_save], save_text)
