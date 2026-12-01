#' nswtheme
#'
#' Tools for creating data visualisations and tables consistent with the
#' NSW Government brand.
#'
#' @section How to use with ggplot2:
#'
#' * Run [set_defaults_nsw()] to update visual defaults.
#' * Create charts using ggplot2 as usual. Theme elements can be customised with [ggplot2::theme()].
#' * Change colour schemes using [scale_colour_nsw()], [scale_fill_nsw()], and related scale functions.
#' * Preview plots at standard output dimensions using [preview_nsw()].
#' * Save plots using [ggsave_nsw()].
#'
#' @section Colour palette:
#' \if{html}{\figure{nswgov_palette.png}{options: width=700 alt="NSW Government palette"}}
#'
#' @references
#' Masterbrand quick reference guide:
#' <https://www.nsw.gov.au/sites/default/files/2022-01/Quick_Reference_Guide_Masterbrand.pdf>
#'
#' @import ggplot2
#' @keywords internal
"_PACKAGE"
