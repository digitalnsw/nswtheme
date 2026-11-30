#' NSW Government colour palette data frame
#'
#' A dataset containing the NSW Government palette.
#'
#' @format A data frame with 6 variables:
#'
#' * `name`: programmatic colour name, e.g. `"blue_01"`.
#' * `name_formatted`: formatted colour name, e.g. `"Blue 01"`.
#' * `value`: HEX value.
#' * `colour_col`: colour column of the palette.
#' * `tonal_row`: tonal row of the palette, one of `"01"`, `"02"`, `"03"`,
#'   or `"04"`.
#' * `variant`: palette grid, currently `"base"` or `"aboriginal"`.
#' * `corporate`: `TRUE` if the colour is for corporate use.
#' * `core`: `TRUE` if the colour is a core colour.
#'
#' @section Illustration:
#' \if{html}{\figure{nswgov_palette.png}{
#'   options: width=750 alt="NSW Government palette"
#' }}
#'
#' @references
#' Masterbrand quick reference guide:
#' <https://www.nsw.gov.au/sites/default/files/2022-01/Quick_Reference_Guide_Masterbrand.pdf>
#'
#' @seealso
#' [`nswgov_palette`] is a *named vector* equivalent, which does not include
#' the additional columns.
#'
#' @name nswgov_palette_df
NULL

#' @rdname nswgov_palette_df
"nswgov_palette_df"


#' NSW Government colour palette
#'
#' NSW Government palette in the form of a named character vector.
#' Names are programmatic colour identifiers such as `"blue_01"` and
#' `"billabong_blue"`; values are hexadecimal colour values.
#'
#' @section Illustration:
#' \if{html}{\figure{nswgov_palette.png}{
#'   options: width=750 alt="NSW Government palette"
#' }}
#'
#' @examples
#' nswgov_palette["blue_01"]
#' nswgov_palette["billabong_blue"]
#'
#' @references
#' Masterbrand quick reference guide:
#' <https://www.nsw.gov.au/sites/default/files/2022-01/Quick_Reference_Guide_Masterbrand.pdf>
#'
#' @seealso
#' [`nswgov_palette_df`] is a *data frame* equivalent with additional
#' information.
#'
#' @name nswgov_palette
NULL

#' @rdname nswgov_palette
"nswgov_palette"


utils::globalVariables(c(
  "nswgov_palette",
  "nswgov_palette_df"
))
