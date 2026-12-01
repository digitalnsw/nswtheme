#' NSW Government flextable themes
#'
#' Apply NSW Government styling to a [flextable::flextable()] object.
#'
#' The themes format table fonts, text colours, borders, header and body
#' backgrounds, alignment and numeric values.
#'
#' @param x A [flextable::flextable()] object.
#' @param base_size Base font size, in points.
#' @param digits Number of decimal places used to format numeric columns.
#' @param ink Foreground colour used for body and footer text and table
#'   borders.
#' @param paper Background colour used as the default table background.
#' @param accent Accent colour used by the theme.
#' @param odd_header,even_header Background colours for odd and even header
#'   rows.
#' @param odd_body,even_body Background colours for odd and even body rows.
#'
#' @returns A formatted [flextable::flextable()] object.
#'
#' @examples
#' library(flextable)
#'
#' ft <- flextable(head(airquality))
#'
#' # Standard NSW Government theme
#' theme_nsw_flextable(ft)
#'
#' @seealso
#' [flextable::flextable()], [set_defaults_nsw()]
#'
#' @export
theme_nsw_flextable <- function (x, base_size = 9, digits = 1,
                                 ink = grey_01, paper = 'white', accent = blue_04, 
                                 odd_header = blue_01, even_header = blue_01, 
                                 odd_body = paper, even_body = accent){
  
  if (!requireNamespace("flextable", quietly = TRUE)) {
    stop(
      "Package 'flextable' is required to use `theme_nsw_flextable()`. ",
      "Install it with `install.packages(\"flextable\")`.",
      call. = FALSE
    )
  }
    
  # Adapted from theme_zebra()
  if (!inherits(x, 'flextable')) {
    stop("`theme_nsw_flextable()` supports only flextable objects.")
  }
  h_nrow <- flextable::nrow_part(x, 'header')
  f_nrow <- flextable::nrow_part(x, 'footer')
  b_nrow <- flextable::nrow_part(x, 'body')
  
  x <- flextable::border_remove(x)
  
  std_border <- flextable::fp_border_default(width = 1, color = ink)
  x <- flextable::fontsize(x, size = base_size, part = 'all')
  x <- flextable::font(x, fontname = 'Public Sans', part = 'all')
  x <- flextable::bold(x, bold = FALSE, part = 'all')
  x <- flextable::font(x, fontname = 'Public Sans SemiBold', part = 'header')
  x <- flextable::color(x, color = paper, part = 'header')
  x <- flextable::color(x, color = ink, part = 'body')
  x <- flextable::color(x, color = ink, part = 'footer')
  
  # Borders
  x <- flextable::hline_bottom(x, part = 'body', border = std_border )
  
  # Header background  
  x <- flextable::bold(x = x, bold = TRUE, part = 'header')
  if (h_nrow > 0) {
    even <- seq_len(h_nrow) %%2 == 0
    odd <- !even
    x <- flextable::bg(x = x, i = odd, bg = odd_header, part = 'header')
    x <- flextable::bg(x = x, i = even, bg = even_header, part = 'header')
  }
  
  # Body background
  if (b_nrow > 0) {
    even <- seq_len(b_nrow)%%2 == 0
    odd <- !even
    x <- flextable::bg(x = x, i = odd, bg = odd_body, part = 'body')
    x <- flextable::bg(x = x, i = even, bg = even_body, part = 'body')
  }
  
  x <- flextable::align(x = x, align = 'center', part = 'header')
  x <- flextable::valign(x, valign = 'top', part = 'footer')
  
  x <- flextable::align_text_col(x, align = 'left', header = FALSE)
  x <- flextable::align_nottext_col(x, align = 'right', header = FALSE)
  x <- flextable::colformat_double(x, big.mark = ",", digits = digits)
  flextable::fix_border_issues(x)
}
