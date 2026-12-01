#' NSW Government plot dimensions
#'
#' Resolve standard dimensions for NSW Government plots.
#'
#' `dimensions_nsw()` provides the default dimensions used by
#' [preview_nsw()] and [ggsave_nsw()]. The default plot size is
#' 15.24 cm wide by 9.98 cm high. When the default height is used,
#' additional height is allowed for a plot title.
#'
#' User-supplied dimensions override the corresponding defaults.
#'
#' @param plot Plot to calculate dimensions for. Defaults to
#'   [ggplot2::last_plot()].
#' @param width,height Plot dimensions. If `NULL`, the NSW Government
#'   defaults are used.
#' @param units Units for `width` and `height`. Defaults to `"cm"`.
#'
#' @returns A list containing `width`, `height` and `units`.
#'
#' @examples
#' library(ggplot2)
#'
#' p <- ggplot(mpg, aes(displ, hwy)) +
#'   geom_point()
#'
#' # Standard dimensions
#' dimensions_nsw(p)
#'
#' # Additional height is allowed for a title
#' p_title <- p +
#'   labs(title = "Fuel economy")
#'
#' dimensions_nsw(p_title)
#'
#' # Override one or both dimensions
#' dimensions_nsw(p, width = 20)
#' dimensions_nsw(p, width = 20, height = 12)
#'
#' @seealso [preview_nsw()], [ggsave_nsw()]
#'
#' @export
dimensions_nsw <- function(
    plot = ggplot2::last_plot(),
    width = NULL,
    height = NULL,
    units = "cm"
) {
  default_width <- 15.24
  default_height <- 9.98
  title_height <- 0.5
  
  units <- match.arg(
    units, 
    c("cm", "mm", "in")
  )
  
  # Convert NSW defaults from cm to requested units
  cm_to_units <- switch(
    units,
    "cm" = 1,
    "mm" = 10,
    "in" = 1 / 2.54
  )
  
  if (is.null(width)) {
    width <- default_width * cm_to_units
  }
  
  if (is.null(height)) {
    height <- default_height
    
    # Additional height adjustment if title element detected, and height is NULL
    if (!is.null(plot$labels$title)) {
      height <- height + title_height
    }
    
    height <- height * cm_to_units
  }
  
  list(
    width = width,
    height = height,
    units = units
  )
}


#' Save a plot with NSW Government defaults
#'
#' Save a plot using standard NSW Government dimensions and convenient
#' output-device defaults.
#'
#' `ggsave_nsw()` is a wrapper around [ggplot2::ggsave()]. Plot dimensions
#' are resolved using [dimensions_nsw()], giving the same dimensions used
#' by [preview_nsw()].
#'
#' For PDF and EPS output, an appropriate Cairo graphics device is selected
#' automatically unless `device` is supplied.
#'
#' @param filename File name for the saved plot.
#' @inheritParams dimensions_nsw
#' @param dpi Plot resolution. Defaults to `700`.
#' @param device Graphics device. If `NULL`, an appropriate device is
#'   selected from the file extension where supported.
#' @param ... Other arguments passed to [ggplot2::ggsave()].
#'
#' @returns Invisibly returns the value returned by [ggplot2::ggsave()].
#'
#' @examples
#' library(ggplot2)
#'
#' p <- ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   labs(title = "Fuel economy")
#'
#' \dontrun{
#' # Save using the standard NSW dimensions
#' ggsave_nsw(
#'   "charts_folder/fuel-economy.png",
#'   p
#' )
#'
#' # Override the default dimensions
#' ggsave_nsw(
#'   "charts_folder/fuel-economy.png",
#'   p,
#'   width = 20,
#'   height = 12
#' )
#' }

#' @references
#' \url{https://nswgov.sharepoint.com/sites/inside-treasury/SitePages/Brand-Hub.aspx}
#'
#' @seealso [dimensions_nsw()], [preview_nsw()], [ggplot2::ggsave()]
#'
#' @export
ggsave_nsw <- function(filename, 
                       plot = ggplot2::last_plot(), 
                       width = NULL, 
                       height = NULL, 
                       units = 'cm', 
                       dpi = 700, 
                       device = NULL, 
                       ...
                       ){
  
  dims <- dimensions_nsw(
    plot = plot,
    width = width,
    height = height,
    units = units
  )
  
  # Guess the optimal cairo device... 
  dev <- device
  
  if(is.null(dev)){
    if(endsWith(tolower(filename), ".pdf")){
      dev <- grDevices::cairo_pdf
    } else if(endsWith(tolower(filename), ".eps")){
      dev <- grDevices::cairo_ps
    } else if(endsWith(tolower(filename), ".png")){
      dev <- grDevices::png
    } else{NULL}
  }
  
  ggplot2::ggsave(
    filename = filename,
    plot = plot,
    width = dims$width,
    height = dims$height,
    units = dims$units,
    dpi = dpi,
    device = dev,
    # type = type,
    # bg = bg,
    ...
  )
}
