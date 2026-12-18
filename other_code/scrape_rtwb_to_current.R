library(googlesheets4)
library(rvest)
library(dplyr)

# https://josiahparry.medium.com/googlesheets4-authentication-for-deployment-9e994b4c81d6
# https://googlesheets4.tidyverse.org/articles/drive-and-sheets.html
# https://github.com/Ryo-N7/CanPL_Analysis

# If running this on your computer, uncomment the following, sign in on
#   your browser, and skip line 13
# gs4_auth()

gs4_auth(path = Sys.getenv("GDRIVE_PAT"))

n_reviewed <- function(date) {
  daily_url <- paste0(
    ## Year 2 base URL
    # 'http://dcs.whoi.edu/mdoc0722/mdoc0722_mdoc_html/mdoc0722_mdoc_summary_',
    ## Year 3 base URL
    # 'http://dcs.whoi.edu/mdoc1023/mdoc1023_mdoc_html/mdoc1023_mdoc_summary_',
    ## Year 3.5 base URL
    # 'https://dcs.whoi.edu/mdoc2410/mdoc2410_mdoc_html/mdoc2410_mdoc_summary_',
    ## Year 4 base URL
    # "http://dcs.whoi.edu/mdoc2505/mdoc2505_mdoc_html/mdoc2505_mdoc_summary_",
    ## Year 5 base URL
    "https://dcs.whoi.edu/mdoc2612/mdoc2612_mdoc_html/mdoc2612_mdoc_summary_",
    date,
    ".html"
  ) |>
    URLencode()

  read_html(daily_url) |>
    html_element(xpath = "/html/body/table") |>
    html_table(na.strings = "") |>
    dplyr::summarize(
      date = unique(gsub(" .*", "", `Date/time`)),
      n_reviewed = sum(!is.na(Tracks))
    )
}

dates <- seq(
  ## Year 2 dates
  # as.Date('2022-07-20'), as.Date('2023-10-04'),
  ## Year 3 dates
  # as.Date(STARTDATEHERE!!!), as.date('2024-10-21'),
  ## Year 3.5 dates
  # as.Date('2024-10-22'), as.Date('2025-05-19'),
  # Year 4 dates
  # as.Date("2025-05-20"), as.Date("2026-07-14"),
  ### From this date...
  as.Date("2026-12-09"),
  ### To this date...
  as.Date("2026-12-17"),
  by = "day"
)
dates <- format(dates, "%Y%m%d")

all_n_reviewed <- lapply(dates, n_reviewed) |>
  bind_rows()

write_sheet(
  all_n_reviewed,
  # Year 2 URL for "Webscraper_TallyPeriods_year2" (HIDDEN)
  # Year 3 URL for "Webscraper_TallyPeriods_year3" (HIDDEN)
  # Year 3.5 URL for "Webscraper_TallyPeriods_year3.5" (HIDDEN)
  # Year 4 URL for "Webscraper_TallyPeriods_year4" (HIDDEN)
  # Year 5 URL for "Webscraper_TallyPeriods_year5"
  "https://docs.google.com/spreadsheets/d/1WBdvc6WY73-ormX3wQ0qnxISF_R2lDWnqTc5vb0lTuE",
  sheet = 1
)
