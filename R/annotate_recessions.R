#' Add recession shading to a plot
#'
#' Add shaded regions representing periods of economic recession.
#'
#' `recession_shading()` is a wrapper around [ggplot2::geom_rect()] with
#' defaults for plotting recession periods. By default, it uses
#' [recessions_aus], with `peak` and `trough` defining the beginning and end
#' of each shaded period.
#'
#' @param data Data frame containing recession periods. Defaults to
#'   [recessions_aus].
#' @param mapping Aesthetic mapping passed to [ggplot2::geom_rect()]. By
#'   default, `xmin = peak`, `xmax = trough`, `ymin = -Inf` and
#'   `ymax = Inf`.
#' @param fill Fill colour for the shaded regions. Defaults to `grey_01`.
#' @param alpha Transparency of the shaded regions. Defaults to `0.1`.
#' @param show.legend Logical indicating whether this layer should be included
#'   in plot legends. Defaults to `FALSE`.
#' @param ... Other arguments passed to [ggplot2::geom_rect()].
#'
#' @returns A ggplot2 layer that can be added to a plot.
#'
#' @seealso [lockdown_shading()], [recessions_aus], [recessions_nsw]
#'
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics, aes(date, unemploy)) +
#'   recession_shading() +
#'   geom_line()
#'
#' # Use NSW recession periods
#' ggplot(economics, aes(date, unemploy)) +
#'   recession_shading(data = recessions_nsw) +
#'   geom_line()
#'
#' @export
recession_shading <- function(
    data = recessions_aus,
    mapping = aes(
      xmin = .data$peak,
      xmax = .data$trough,
      ymin = -Inf,
      ymax = Inf
    ),
    fill = grey_01,
    alpha = 0.1,
    show.legend = FALSE,
    ...
) {
  geom_rect(
    data = data,
    mapping = mapping,
    fill = fill,
    alpha = alpha,
    show.legend = show.legend,
    inherit.aes = FALSE,
    ...
  )
}
