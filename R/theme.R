# Resolve NSW gridline theme elements
#
# @param gridlines Which major gridlines to display.
# @param ink_gridlines Gridline colour.
# @param flip Whether to swap x and y gridlines. Used in coord_flip_nsw()
#
# @return A list containing x and y theme elements.
# @noRd
gridlines_nsw <- function(
    gridlines = "both",
    ink_gridlines = grey_04,
    flip = FALSE
) {
  
  gridlines <- match.arg(
    gridlines,
    c("both", "y", "x", "none")
  )
  
  if (flip) {
    gridlines <- switch(
      gridlines,
      x = "y",
      y = "x",
      gridlines
    )
  }
  
  gridline <- ggplot2::element_line(
    linetype = 1,
    colour = ink_gridlines
  )
  
  list(
    x = if (gridlines %in% c("both", "x")) {
      gridline
    } else {
      ggplot2::element_blank()
    },
    y = if (gridlines %in% c("both", "y")) {
      gridline
    } else {
      ggplot2::element_blank()
    }
  )
}


#' NSW Government ggplot theme
#'
#' A ggplot2 theme based on NSW Government brand guidelines.
#'
#' `theme_nsw()` provides the standard theme. `theme_nsw_map()` adapts the
#' theme for maps by removing axes and grid lines and optionally displaying
#' a water background.
#'
#' @param textbox Logical. If `TRUE`, use ggtext textbox elements for the
#'   plot title and caption.
#' @param gridlines Character string specifying which major grid lines to
#'   display. One of `"both"`, `"y"`, `"x"` or `"none"`. If `NULL`, the
#'   selected style determines the default.
#' @param palette_variant Character string selecting the colour-palette variant.
#' @param base_size Base font size, in points.
#' @param base_line_size Base line width.
#' @param base_family Font family used for general text.
#' @param header_family Font family used for headings.
#' @param ink Foreground colour used for text, axes and other theme elements.
#' @param ink_gridlines Colour used for major grid lines.
#' @param ink_title Colour used for plot titles, subtitles and tags.
#' @param paper Background colour used for the plot.
#' @param accent Accent colour used for grid lines and other theme elements.
#' @param strip_background Background colour used for facet strips.
#' @param strip_text Text colour used for facet strips.
#' @param legend.position Position of the legend. Defaults to `"inside"` for
#'   `theme_nsw()`.
#' @param legend.position.inside Two-element numeric vector specifying the
#'   position of an inside legend. Defaults to `c(0.02, 0.98)`.
#' @param legend.justification Justification of the legend. Defaults to
#'   `c(0, 1)` for `theme_nsw()`.
#' @param water_background Logical. For maps, whether to use a blue panel
#'   background to represent water.
#' @param ... Additional arguments passed to [ggplot2::theme()].
#'
#' @returns A [ggplot2::theme()] object.
#'
#' @references
#' NSW Government masterbrand guidelines:
#' \url{https://www.nsw.gov.au/sites/default/files/_static/nsw-gov-masterbrand-guidelines.pdf}
#'
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy, colour = class)) +
#'   geom_point() +
#'   theme_nsw() +
#'   scale_colour_nsw()
#'
#' # Facets
#' ggplot(mpg, aes(displ, hwy, colour = class)) +
#'   geom_jitter() +
#'   facet_wrap(~manufacturer, nrow = 3) +
#'   theme_nsw() +
#'   scale_colour_nsw()
#'
#' @name theme_nsw
NULL

#' @rdname theme_nsw
#' @export
theme_nsw <- function(
    textbox = FALSE,
    gridlines = NULL, 
    palette_variant = NULL,
    base_size = NULL, 
    base_line_size = NULL, 
    base_family = NULL, 
    header_family = NULL, 
    ink = NULL, 
    ink_gridlines = NULL,
    ink_title = blue_01,
    paper = NULL, 
    accent = NULL, 
    strip_background = NULL,
    strip_text = NULL,
    legend.position = "inside", 
    legend.position.inside = c(0.02,0.98), 
    legend.justification = c(0,1), 
    ...){
  
  defaults <- getOption("nswtheme.defaults", list())
  
  # Resolve theme defaults 
  # Hierarchy: 1) user-input, 2) defaults set in set_defaults_nsw() and 3) fallback defaults...
  base_size        <- base_size        %||% defaults$base_size        %||% 9
  base_line_size   <- base_line_size   %||% defaults$base_line_size   %||% (base_size / 22)
  base_family      <- base_family      %||% defaults$base_family      %||% "Public Sans"
  header_family    <- header_family    %||% defaults$header_family    %||% "Public Sans SemiBold"
  
  ink              <- ink              %||% defaults$ink              %||% grey_01
  ink_gridlines    <- ink_gridlines    %||% defaults$ink_gridlines    %||% grey_04
  paper            <- paper            %||% defaults$paper            %||% "white"
  accent           <- accent           %||% defaults$accent           %||% blue_02
  
  gridlines        <- gridlines        %||% defaults$gridlines        %||% "both"
  palette_variant  <- palette_variant  %||% defaults$variant          %||% "base"
  strip_background <- strip_background %||% defaults$strip_background %||% blue_01
  strip_text       <- strip_text       %||% defaults$strip_text       %||% paper
  
  half_line <- base_size / 2
  half_line_mm <- half_line / ggplot2::.pt

  palette_variant <- validate_palette_variant(palette_variant)
  
  grid <- gridlines_nsw(
    gridlines = gridlines,
    ink_gridlines = ink_gridlines
  )
  
  if(textbox){
    plot_title <- ggtext::element_textbox(family = header_family, colour = ink_title, size = rel(11/9), hjust = 0.5, vjust = 1, halign = 0.5, margin = margin(t = 0, r = 0, b = 2, l = 0, unit = 'mm'), width = grid::unit(1, "npc"))
    plot_caption <- ggtext::element_textbox_simple(size = base_size, hjust = 0, margin = margin(t = 3-half_line_mm, r = 0, b = 0, l = 0, unit = 'mm'))
  } else{
    plot_title <- element_text(family = header_family, colour = ink_title, size = rel(11/9), hjust = 0.5, vjust = 1, margin = margin(t = 0, r = 0, b = 2, l = 0, unit = 'mm'))
    plot_caption <- element_text(size = base_size, hjust = 0, margin = margin(t = 3-half_line_mm, r = 0, b = 0, l = 0, unit = 'mm'))
  }
  
  new_theme <- 
    ggplot2::theme_grey(
      base_size = base_size, 
      base_family = base_family, 
      header_family = header_family, 
      base_line_size = base_line_size, 
      base_rect_size = base_line_size, 
      ink = ink, 
      paper = paper, 
      accent = accent
    ) %+replace% 
    ggplot2::theme(
      # Main elements
      text = element_text(family = base_family, colour = ink, size = base_size), 
      line = element_line(colour = ink, linewidth = base_line_size),
      rect = element_rect(fill = NA, colour = NA, linewidth = base_line_size),
      
      # Geom elements (verison 4.0.0 onwards)
      geom = ggplot2::element_geom(
        family = header_family
      ),
      
      palette.colour.discrete = nswgov_pal(variant = palette_variant),
      palette.fill.discrete = nswgov_pal(variant = palette_variant),
      
      # Plot elements
      plot.background = element_rect(fill = paper),
      plot.title = plot_title,
      plot.title.position = 'plot',
      plot.subtitle = element_text(colour = ink_title, size = base_size, hjust = 0.5, vjust = 1, margin = margin(t = 0, r = 0, b = 3-half_line_mm, l = 0, unit = 'mm')),
      
      plot.caption = plot_caption,
      plot.caption.position = 'plot',
      
      plot.tag = element_text(family = header_family, colour = ink_title, size = base_size),
      plot.tag.position = 'top',
      
      # Axis elements
      axis.title = element_text(family = base_family),
      axis.text = element_text(size = base_size),

      axis.line = element_line(colour = ink, lineend = "square"),
      axis.ticks = element_line(colour = ink),
      axis.ticks.length = grid::unit(1, units = 'mm'),
      axis.minor.ticks.length = rel(1),
      
      # Legend elements
      legend.position = legend.position,
      legend.position.inside = legend.position.inside,
      legend.justification = legend.justification,
      
      legend.text = element_text(size = base_size, 
                                 margin = margin(l = half_line / 2, r = half_line, unit = "pt")),
      legend.margin = margin(0, half_line, 0, half_line),
      legend.key.size = grid::unit(0.75, 'lines'),
      legend.key = element_blank(),
      legend.title = element_blank(),
      legend.background = element_blank(),
      legend.spacing.x = grid::unit(half_line, 'pt'),
      legend.spacing.y = grid::unit(0, 'pt'),
      
      # Panel elements (borders, background and gridlines)
      panel.border = element_blank(),
      panel.background = element_rect(fill = NA, colour = NA),
      
      panel.grid.major.x = grid$x,
      panel.grid.minor.x = element_blank(),
      panel.grid.major.y = grid$y,
      panel.grid.minor.y = element_blank(),
      
      # Strip (facet label) elements
      strip.background = element_rect(fill = strip_background, colour = strip_background, linewidth = base_line_size),
      strip.text = element_text(family = header_family, colour = strip_text, margin = margin(t = 0.5, r = 0.5, b = 0.5, l = 0.5, unit = 'mm')),
      ...
    )
  
  new_theme
}

#' @rdname theme_nsw
#' @export
theme_nsw_map <- function(
    water_background = FALSE,
    legend.position = c(0.97, 0.03),
    legend.justification = c(1, 0),
    ...
) {
  
  water_bg <- if (water_background) blue_04 else NA
  
  theme_nsw(
    legend.position = legend.position,
    legend.justification = legend.justification,
    ...
  ) %+replace%
    ggplot2::theme(
      panel.background = element_rect(fill = water_bg),
      panel.grid = element_blank(),
      axis.title = element_blank(),
      axis.ticks = element_blank(),
      axis.line = element_blank(),
      axis.text = element_blank(),
      plot.margin = margin(0, 0, 0, 0)
    )
}


#' Adjust the plot margin
#'
#' Increase one or more margins around a plot. For example, increase `r`
#' when additional space is needed for an x-axis label.
#'
#' @param t,r,b,l Amount, in points, to add to each plot
#'   margin. Defaults to `0`.
#'
#' @returns A [ggplot2::theme()] object that modifies the plot margin.
#'
#' @export
add_margin_nsw <- function(t = 0, r = 0, b = 0, l = 0) {
  base_size <- ggplot2::theme_get()$text$size
  half_line <- base_size / 2
  
  ggplot2::theme(
    plot.margin = ggplot2::margin(
      t = half_line + t,
      r = half_line + r,
      b = half_line + b,
      l = half_line + l
    )
  )
}


#' Plot labels with useful defaults
#'
#' A wrapper around [ggplot2::labs()] with defaults used by nswtheme.
#'
#' Compared with [ggplot2::labs()], `labs_nsw()`:
#'
#' * combines `tag` and `title` on the same line;
#' * defaults to `x = NULL`, which is useful for untitled date axes; and
#' * can convert the combined tag and title to uppercase.
#'
#' @param title Plot title.
#' @param x X-axis title. Defaults to `NULL`.
#' @param ... Other arguments passed to [ggplot2::labs()].
#' @param tag Plot tag. When supplied, it is combined with `title`.
#' @param uppercase Logical. If `TRUE`, convert the tag and title to
#'   uppercase. Defaults to `FALSE`.
#'
#' @returns A ggplot2 labels object.
#'
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics, aes(date, uempmed)) +
#'   geom_line() +
#'   labs_nsw(
#'     tag = "Figure 0.0:",
#'     title = "Median duration of unemployment",
#'     y = "Weeks"
#'   )
#'
#' @export
labs_nsw <- function(title = NULL, x = NULL, ..., tag = NULL, uppercase = FALSE) {
  if (!is.null(tag)) {
    if (uppercase) {
      tag <- paste0("**", tag, "**")
    }
      title <- paste(tag, title)
  }
  if (uppercase & !is.null(title)){
    title <- toupper(title)
  }
  labs(title = title, x = x, ...)
}
