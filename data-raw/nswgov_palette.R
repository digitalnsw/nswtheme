nswgov_palette_df <- read.csv("data-raw/nswgov_palette.csv")
nswgov_palette_df$tonal_row <- sprintf("%02d", nswgov_palette_df$tonal_row)

nswgov_palette <- stats::setNames(
  nswgov_palette_df$value,
  nswgov_palette_df$name
)

usethis::use_data(
  nswgov_palette_df,
  nswgov_palette,
  overwrite = TRUE
)
