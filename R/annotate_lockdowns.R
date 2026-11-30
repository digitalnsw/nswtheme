#' Add COVID-19 lockdown shading to a plot
#'
#' Add shaded regions representing periods of COVID-19 lockdown.
#'
#' `lockdown_shading()` is a wrapper around [ggplot2::geom_rect()] with
#' defaults for plotting lockdown periods. By default, it uses
#' [lockdowns_nsw], with `start` and `end` defining each shaded period.
#'
#' The `freq` argument adjusts lockdown start and end dates to the boundaries
#' of the requested period before the shading is added.
#'
#' @param freq Frequency at which to display lockdown periods. Defaults to
#'   `"d"`. Supported values include:
#'
#'   * `"d"` for daily;
#'   * `"w"` for weekly;
#'   * `"m"` for monthly;
#'   * `"q"` for quarterly;
#'   * `"y"` for calendar year; and
#'   * `"fy"` for financial year.
#' @param data Data frame containing lockdown periods. Defaults to
#'   [lockdowns_nsw].
#' @param mapping Aesthetic mapping passed to [ggplot2::geom_rect()]. By
#'   default, `xmin = start`, `xmax = end`, `ymin = -Inf` and
#'   `ymax = Inf`.
#' @param fill Fill colour for the shaded regions. Defaults to `grey_01`.
#' @param alpha Transparency of the shaded regions. Defaults to `0.1`.
#' @param show.legend Logical indicating whether this layer should be included
#'   in plot legends. Defaults to `FALSE`.
#' @param ... Other arguments passed to [ggplot2::geom_rect()].
#'
#' @returns A ggplot2 layer that can be added to a plot.
#'
#' @seealso [recession_shading()], [lockdowns_nsw], [lockdowns_vic],
#'   [lockdowns_qld], [lockdowns_wa]
#'
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics, aes(date, unemploy)) +
#'   lockdown_shading() +
#'   geom_line()
#'
#' # Use Victorian lockdown periods
#' ggplot(economics, aes(date, unemploy)) +
#'   lockdown_shading(data = lockdowns_vic) +
#'   geom_line()
#'
#' @export
lockdown_shading <- function(
    freq = "d",
    data = lockdowns_nsw,
    mapping = ggplot2::aes(
      xmin = .data$start,
      xmax = .data$end,
      ymin = -Inf,
      ymax = Inf
    ),
    fill = grey_01,
    alpha = 0.1,
    show.legend = FALSE,
    ...
) {

  df <- data
  f <- tolower(freq)

  df$start <- as.Date(df$start)
  df$end <- as.Date(df$end)

  # Return the first day of the month
  month_start <- function(x) {
    as.Date(format(x, "%Y-%m-01"))
  }

  # Return the last day of the month
  month_end <- function(x) {
    start <- month_start(x)

    next_month <- as.Date(
      ifelse(
        format(start, "%m") == "12",
        sprintf(
          "%d-01-01",
          as.integer(format(start, "%Y")) + 1L
        ),
        sprintf(
          "%s-%02d-01",
          format(start, "%Y"),
          as.integer(format(start, "%m")) + 1L
        )
      )
    )

    next_month - 1
  }

  # Week: Sunday to Saturday, matching lubridate's default week
  if (startsWith(f, "w")) {

    start_weekday <- as.integer(format(df$start, "%w"))
    end_weekday <- as.integer(format(df$end, "%w"))

    df$start <- df$start - start_weekday
    df$end <- df$end + (6L - end_weekday)

    # Month
  } else if (startsWith(f, "m")) {

    df$start <- month_start(df$start)
    df$end <- month_end(df$end)

    # Quarter
  } else if (startsWith(f, "q")) {

    start_year <- as.integer(format(df$start, "%Y"))
    start_month <- as.integer(format(df$start, "%m"))
    start_quarter_month <- ((start_month - 1L) %/% 3L) * 3L + 1L

    end_year <- as.integer(format(df$end, "%Y"))
    end_month <- as.integer(format(df$end, "%m"))
    end_quarter_month <- ((end_month - 1L) %/% 3L) * 3L + 3L

    df$start <- as.Date(
      sprintf(
        "%d-%02d-01",
        start_year,
        start_quarter_month
      )
    )

    df$end <- month_end(
      as.Date(
        sprintf(
          "%d-%02d-01",
          end_year,
          end_quarter_month
        )
      )
    )

    # Financial year: 1 July to 30 June
  } else if (
    startsWith(f, "fy") || endsWith(f, "fy")
  ) {

    start_year <- as.integer(format(df$start, "%Y"))
    start_month <- as.integer(format(df$start, "%m"))

    end_year <- as.integer(format(df$end, "%Y"))
    end_month <- as.integer(format(df$end, "%m"))

    start_fy_year <- ifelse(
      start_month <= 6L,
      start_year - 1L,
      start_year
    )

    end_fy_year <- ifelse(
      end_month <= 6L,
      end_year,
      end_year + 1L
    )

    df$start <- as.Date(
      sprintf(
        "%d-07-01",
        start_fy_year
      )
    )

    df$end <- as.Date(
      sprintf(
        "%d-06-30",
        end_fy_year
      )
    )

    # Calendar year: 1 January to 31 December
  } else if (
    startsWith(f, "cy") || endsWith(f, "cy") || startsWith(f, "y") || startsWith(f, "a")
  ) {

    start_year <- as.integer(format(df$start, "%Y"))
    end_year <- as.integer(format(df$end, "%Y"))

    df$start <- as.Date(
      sprintf(
        "%d-01-01",
        start_year
      )
    )

    df$end <- as.Date(
      sprintf(
        "%d-12-31",
        end_year
      )
    )
  }

  df <- df |>
    dplyr::group_by(.data$start, .data$end) |>
    dplyr::summarise(
      days = sum(.data$days),
      n_lockdowns = dplyr::n(),
      .groups = "drop"
    )

  ggplot2::geom_rect(
    data = df,
    mapping = mapping,
    fill = fill,
    alpha = alpha,
    show.legend = show.legend,
    inherit.aes = FALSE,
    ...
  )
}
