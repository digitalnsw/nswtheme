# Convert physical dimensions to inches.
#
# @param x Numeric dimension.
# @param units Units used for x.
#
# @return Numeric dimension in inches.
# @noRd
dimension_to_inches <- function(x, units) {
  switch(
    units,
    "cm" = x / 2.54,
    "mm" = x / 25.4,
    "in" = x,
    stop(
      "Unsupported units: ", units,
      call. = FALSE
    )
  )
}

# Return the transformation associated with a scale.
#
# ggplot2 4.0.0 provides get_transformation(), while the fallback supports
# earlier scale structures.
#
# @param scale A ggplot2 position scale.
#
# @return A scales transformation object.
# @noRd
scale_transformation <- function(scale) {
  
  transformation <- tryCatch(
    scale$get_transformation(),
    error = function(error) NULL
  )
  
  if (is.null(transformation)) {
    transformation <- scale$trans
  }
  
  if (
    is.null(transformation) ||
    !is.function(transformation$inverse)
  ) {
    stop(
      "Could not determine an inverse transformation for the scale.",
      call. = FALSE
    )
  }
  
  transformation
}


# Create a lookup table from panel space to the original data scale.
#
# Mouse positions are linear in panel space. For transformed scales, such as
# logarithmic or reversed scales, the corresponding data values are obtained by
# applying the scale's inverse transformation.
#
# @param scale A ggplot2 position scale.
# @param range Trained panel-space range.
# @param reverse Whether to construct the lookup from the second endpoint to
#   the first. Used for the vertical HTML coordinate, which runs top-to-bottom.
# @param length Number of values in the lookup table.
#
# @return A numeric vector in the original data scale.
# @noRd
scale_lookup <- function(
    scale,
    range,
    reverse = FALSE,
    length = 1001L
) {
  
  if (
    length(range) != 2L ||
    anyNA(range) ||
    any(!is.finite(range))
  ) {
    stop(
      "Could not determine the trained axis range.",
      call. = FALSE
    )
  }
  
  transformation <- scale_transformation(scale)
  
  panel_values <- if (reverse) {
    seq(
      from = range[[2]],
      to = range[[1]],
      length.out = length
    )
  } else {
    seq(
      from = range[[1]],
      to = range[[2]],
      length.out = length
    )
  }
  
  data_values <- transformation$inverse(panel_values)
  
  data_values <- as.numeric(data_values)
  
  if (
    length(data_values) != length ||
    anyNA(data_values) ||
    any(!is.finite(data_values))
  ) {
    stop(
      paste0(
        "The axis transformation could not be inverted over ",
        "the visible plotting range."
      ),
      call. = FALSE
    )
  }
  
  data_values
}


# Convert a numeric vector to a JavaScript array.
#
# @param x Numeric vector.
#
# @return Character scalar containing a JavaScript array.
# @noRd
javascript_numeric_array <- function(x) {
  
  if (!is.numeric(x) || anyNA(x) || any(!is.finite(x))) {
    stop(
      "JavaScript coordinate values must be finite numeric values.",
      call. = FALSE
    )
  }
  
  paste0(
    "[",
    paste(
      sprintf("%.15g", x),
      collapse = ","
    ),
    "]"
  )
}


# Render a plot and, where supported, locate its plotting panel.
#
# Coordinate inspection is deliberately limited to a single Cartesian panel
# with continuous numeric or Date axes.
#
# @param plot A ggplot object.
# @param filename Output PNG filename.
# @param dimensions Dimensions returned by dimensions_nsw().
# @param dpi Resolution in dots per inch.
# @param coordinates Whether to attempt coordinate inspection.
#
# @return A list containing coordinate metadata, or NULL where unsupported.
# @noRd
# Render a plot and, where supported, locate its plotting panel.
#
# Coordinate inspection supports a single Cartesian panel with continuous
# numeric or Date axes. Flipped coordinates and invertible scale
# transformations are supported.
#
# @param plot A ggplot object.
# @param filename Output PNG filename.
# @param dimensions Dimensions returned by dimensions_nsw().
# @param dpi Resolution in dots per inch.
# @param coordinates Whether to attempt coordinate inspection.
#
# @return A list containing coordinate metadata, NULL when coordinate
#   inspection is disabled, or an nsw_preview_coordinates_unavailable object
#   when the rendered plot cannot be inspected reliably.
# @noRd
render_preview_nsw <- function(
    plot,
    filename,
    dimensions,
    dpi,
    coordinates = TRUE
) {
  
  width_in <- dimension_to_inches(
    dimensions$width,
    dimensions$units
  )
  
  height_in <- dimension_to_inches(
    dimensions$height,
    dimensions$units
  )
  
  width_px <- round(width_in * dpi)
  height_px <- round(height_in * dpi)
  
  built <- ggplot2::ggplot_build(plot)
  
  grDevices::png(
    filename = filename,
    width = width_px,
    height = height_px,
    units = "px",
    res = dpi
  )
  
  on.exit(
    grDevices::dev.off(),
    add = TRUE
  )
  
  print(plot)
  
  if (!coordinates) {
    return(NULL)
  }
  
  tryCatch(
    {
      # Coordinate inspection currently depends on identifying one plotting
      # panel and one set of trained scales.
      if (length(built$layout$panel_params) != 1L) {
        stop(
          paste0(
            "Coordinate inspection currently supports a single panel; ",
            "this plot contains ",
            length(built$layout$panel_params),
            "."
          ),
          call. = FALSE
        )
      }
      
      coord <- built$layout$coord
      coord_class <- class(coord)[[1]]
      
      unsupported_coord <- inherits(
        coord,
        c(
          "CoordPolar",
          "CoordSf",
          "CoordMap",
          "CoordQuickmap",
          "CoordTrans"
        )
      )
      
      if (
        !inherits(coord, "CoordCartesian") ||
        unsupported_coord
      ) {
        stop(
          paste0(
            "Coordinate inspection is not available for ",
            coord_class,
            "."
          ),
          call. = FALSE
        )
      }
      
      flipped <- inherits(coord, "CoordFlip")
      
      panel_params <- built$layout$panel_params[[1]]
      
      horizontal_range <- panel_params$x.range
      vertical_range <- panel_params$y.range
      
      if (
        length(horizontal_range) != 2L ||
        length(vertical_range) != 2L ||
        anyNA(horizontal_range) ||
        anyNA(vertical_range) ||
        any(!is.finite(horizontal_range)) ||
        any(!is.finite(vertical_range))
      ) {
        stop(
          "Could not determine the trained panel ranges.",
          call. = FALSE
        )
      }
      
      x_scale <- built$layout$panel_scales_x[[1]]
      y_scale <- built$layout$panel_scales_y[[1]]
      
      if (
        inherits(x_scale, "ScaleDiscrete") ||
        inherits(y_scale, "ScaleDiscrete")
      ) {
        stop(
          "Coordinate inspection requires continuous x and y axes.",
          call. = FALSE
        )
      }
      
      x_is_date <- inherits(
        x_scale,
        "ScaleContinuousDate"
      )
      
      y_is_date <- inherits(
        y_scale,
        "ScaleContinuousDate"
      )
      
      # After coord_flip(), the horizontal panel direction represents the
      # original y scale and the vertical direction represents the original
      # x scale.
      horizontal_scale <- if (flipped) {
        y_scale
      } else {
        x_scale
      }
      
      vertical_scale <- if (flipped) {
        x_scale
      } else {
        y_scale
      }
      
      horizontal_lookup <- scale_lookup(
        scale = horizontal_scale,
        range = horizontal_range,
        reverse = FALSE
      )
      
      # Browser y coordinates run downwards from the top of the image.
      vertical_lookup <- scale_lookup(
        scale = vertical_scale,
        range = vertical_range,
        reverse = TRUE
      )
      
      grid::grid.force()
      
      viewport_listing <- grid::grid.ls(
        viewports = TRUE,
        grobs = FALSE,
        print = FALSE
      )
      
      panel_viewports <- unique(
        grep(
          "^panel\\.",
          viewport_listing$name,
          value = TRUE
        )
      )
      
      if (length(panel_viewports) != 1L) {
        stop(
          "Could not identify a single plotting-panel viewport.",
          call. = FALSE
        )
      }
      
      grid::seekViewport(panel_viewports[[1]])
      
      bottom_left <- grid::deviceLoc(
        x = grid::unit(0, "npc"),
        y = grid::unit(0, "npc"),
        valueOnly = TRUE
      )
      
      top_right <- grid::deviceLoc(
        x = grid::unit(1, "npc"),
        y = grid::unit(1, "npc"),
        valueOnly = TRUE
      )
      
      grid::upViewport(0)
      
      panel_left <- bottom_left$x * dpi
      panel_right <- top_right$x * dpi
      panel_top <- height_px - top_right$y * dpi
      panel_bottom <- height_px - bottom_left$y * dpi
      
      if (
        panel_right <= panel_left ||
        panel_bottom <= panel_top
      ) {
        stop(
          "The plotting-panel dimensions could not be determined.",
          call. = FALSE
        )
      }
      
      list(
        image_width = width_px,
        image_height = height_px,
        panel_left = panel_left,
        panel_right = panel_right,
        panel_top = panel_top,
        panel_bottom = panel_bottom,
        horizontal_lookup = horizontal_lookup,
        vertical_lookup = vertical_lookup,
        flipped = flipped,
        x_is_date = x_is_date,
        y_is_date = y_is_date,
        coord_class = coord_class
      )
    },
    error = function(error) {
      structure(
        list(
          message = conditionMessage(error)
        ),
        class = "nsw_preview_coordinates_unavailable"
      )
    }
  )
}


#' Preview a plot at NSW Government dimensions
#'
#' `preview_nsw()` renders the plot to a temporary PNG using dimensions
#' resolved by [dimensions_nsw()]. This provides a fixed-layout preview that
#' is not affected by the current graphics device.
#'
#' For supported plots, moving the pointer over the plotting panel displays the
#' corresponding data coordinates. Clicking selects the coordinates and enables
#' them to be copied in an R-ready form.
#'
#' Coordinate inspection supports single-panel Cartesian plots with continuous
#' numeric or date axes. Flipped coordinates and invertible scale
#' transformations, including logarithmic, square-root and reversed scales, are
#' supported.
#'
#' Coordinate inspection is unavailable for faceted plots, discrete axes,
#' polar coordinates, maps and other non-Cartesian coordinate systems. The
#' rendered preview remains available when coordinate inspection is unsupported.
#'
#' @inheritParams dimensions_nsw
#' @param dpi Resolution of the rendered preview, in dots per inch.
#'   Defaults to `150`.
#' @param viewer Logical. If `TRUE`, display the preview in the RStudio Viewer
#'   when available. Otherwise, open the preview in the default browser.
#'   Defaults to `TRUE`.
#' @param coordinates Logical. If `TRUE`, provide an interactive coordinate
#'   readout for supported plots. Move the pointer over the plotting panel to
#'   inspect coordinates, then click to select and copy them. Coordinate
#'   inspection supports single-panel Cartesian plots with continuous numeric
#'   or date axes, including flipped coordinates and invertible scale
#'   transformations. Defaults to `TRUE`.
#'
#' @returns Invisibly returns `plot`.
#'
#' @examples
#' library(ggplot2)
#'
#' p <- ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   labs(title = "Fuel economy")
#'
#' # Preview at the standard NSW dimensions
#' preview_nsw(p)
#'
#' # Preview using custom dimensions
#' preview_nsw(p, width = 20, height = 12)
#'
#' # Preview a transformed scale
#' preview_nsw(
#'   p + scale_y_log10()
#' )
#'
#' # Preview flipped coordinates
#' preview_nsw(
#'   p + coord_flip()
#' )
#'
#' @seealso [dimensions_nsw()], [ggsave_nsw()]
#'
#' @export
preview_nsw <- function(
    plot = ggplot2::last_plot(),
    width = NULL,
    height = NULL,
    units = "cm",
    dpi = 150,
    viewer = TRUE,
    coordinates = TRUE
) {
  
  dims <- dimensions_nsw(
    plot = plot,
    width = width,
    height = height,
    units = units
  )
  
  # Retain each preview separately so the RStudio Viewer history works.
  preview_dir <- tempfile(
    pattern = "nswtheme-preview-"
  )
  
  dir.create(preview_dir)
  
  image_file <- file.path(
    preview_dir,
    "preview.png"
  )
  
  html_file <- file.path(
    preview_dir,
    "preview.html"
  )
  
  coordinate_metadata <- render_preview_nsw(
    plot = plot,
    filename = image_file,
    dimensions = dims,
    dpi = dpi,
    coordinates = coordinates
  )
  
  coordinates_available <-
    coordinates &&
    !is.null(coordinate_metadata) &&
    !inherits(
      coordinate_metadata,
      "nsw_preview_coordinates_unavailable"
    )
  
  if (coordinates_available) {
    
    coordinate_values <- paste0(
      "const plotInfo = {",
      "imageWidth: ",
      sprintf(
        "%.10f",
        coordinate_metadata$image_width
      ),
      ",",
      "imageHeight: ",
      sprintf(
        "%.10f",
        coordinate_metadata$image_height
      ),
      ",",
      "panelLeft: ",
      sprintf(
        "%.10f",
        coordinate_metadata$panel_left
      ),
      ",",
      "panelRight: ",
      sprintf(
        "%.10f",
        coordinate_metadata$panel_right
      ),
      ",",
      "panelTop: ",
      sprintf(
        "%.10f",
        coordinate_metadata$panel_top
      ),
      ",",
      "panelBottom: ",
      sprintf(
        "%.10f",
        coordinate_metadata$panel_bottom
      ),
      ",",
      "horizontalLookup: ",
      javascript_numeric_array(
        coordinate_metadata$horizontal_lookup
      ),
      ",",
      "verticalLookup: ",
      javascript_numeric_array(
        coordinate_metadata$vertical_lookup
      ),
      ",",
      "flipped: ",
      tolower(
        as.character(
          coordinate_metadata$flipped
        )
      ),
      ",",
      "xIsDate: ",
      tolower(
        as.character(
          coordinate_metadata$x_is_date
        )
      ),
      ",",
      "yIsDate: ",
      tolower(
        as.character(
          coordinate_metadata$y_is_date
        )
      ),
      "};"
    )
    
  } else {
    
    coordinate_values <- "const plotInfo = null;"
  }
  
  coordinate_status <- if (!coordinates) {
    
    "Coordinate inspection disabled."
    
  } else if (!coordinates_available) {
    
    paste0(
      "Coordinate inspection unavailable: ",
      coordinate_metadata$message
    )
    
  } else {
    
    "Move over the plotting panel. Click to select coordinates."
  }
  
  dimensions_label <- sprintf(
    "%g x %g %s",
    dims$width,
    dims$height,
    dims$units
  )
  
  html <- paste0(
    '<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>nswtheme preview</title>

<style>
  html,
  body {
    margin: 0;
    width: 100%;
    height: 100%;
    background: #ebebeb;
    font-family: Arial, sans-serif;
    color: #22272b;
  }

  body {
    display: flex;
    align-items: center;
    justify-content: center;
  }

  .preview {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 10px;
    width: 100%;
    height: 100%;
    padding: 18px;
    box-sizing: border-box;
  }

  .image-container {
    position: relative;
    display: inline-block;
    max-width: 100%;
    max-height: calc(100% - 92px);
    line-height: 0;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.16);
  }

  #plot-image {
    display: block;
    max-width: 100%;
    max-height: calc(100vh - 128px);
    width: auto;
    height: auto;
    object-fit: contain;
  }

  #interaction-layer {
    position: absolute;
    inset: 0;
    cursor: crosshair;
  }

  .crosshair {
    position: absolute;
    display: none;
    pointer-events: none;
    background: rgba(20, 108, 253, 0.75);
  }

  #crosshair-x {
    width: 1px;
    top: 0;
    bottom: 0;
  }

  #crosshair-y {
    height: 1px;
    left: 0;
    right: 0;
  }

  .toolbar {
    display: flex;
    align-items: center;
    justify-content: center;
    flex-wrap: wrap;
    gap: 8px 12px;
    min-height: 28px;
    font-size: 13px;
  }

  #coordinates {
    font-family: Consolas, "Courier New", monospace;
    font-size: 13px;
    min-width: 250px;
    text-align: center;
    user-select: all;
    cursor: text;
  }

  #copy-button {
    border: 1px solid #495054;
    border-radius: 3px;
    background: white;
    color: #22272b;
    padding: 4px 9px;
    cursor: pointer;
    font-size: 12px;
  }

  #copy-button:hover {
    background: #cbedfd;
  }

  #copy-button:disabled {
    cursor: default;
    opacity: 0.45;
    background: white;
  }

  .status {
    color: #495054;
    font-size: 12px;
    text-align: center;
  }

  .dimensions {
    color: #495054;
    font-size: 12px;
  }
</style>
</head>

<body>

<div class="preview">

  <div
    class="image-container"
    id="image-container"
  >

    <img
      id="plot-image"
      src="preview.png"
      alt="Plot preview"
    >

    <div id="interaction-layer">

      <div
        id="crosshair-x"
        class="crosshair"
      ></div>

      <div
        id="crosshair-y"
        class="crosshair"
      ></div>

    </div>

  </div>

  <div class="toolbar">

    <span id="coordinates">
      Click inside the plotting panel to select coordinates
    </span>

    <button
      id="copy-button"
      type="button"
      disabled
    >
      Copy
    </button>

  </div>

  <div class="status">',
    coordinate_status,
    '</div>

  <div class="dimensions">',
    dimensions_label,
    '</div>

</div>

<script>
',
    coordinate_values,
    '

const image =
  document.getElementById("plot-image");

const layer =
  document.getElementById("interaction-layer");

const coordinatesOutput =
  document.getElementById("coordinates");

const copyButton =
  document.getElementById("copy-button");

const crosshairX =
  document.getElementById("crosshair-x");

const crosshairY =
  document.getElementById("crosshair-y");

let selectedText = "";


function formatNumber(value) {
  return Number(
    value.toPrecision(6)
  ).toString();
}


function formatDate(daysSinceEpoch) {
  const milliseconds =
    Math.round(daysSinceEpoch) * 86400000;

  const date = new Date(milliseconds);

  return date
    .toISOString()
    .slice(0, 10);
}


function formatCoordinate(
  value,
  isDate,
  name
) {
  if (isDate) {
    return (
      name +
      " = as.Date(\\\"" +
      formatDate(value) +
      "\\\")"
    );
  }

  return (
    name +
    " = " +
    formatNumber(value)
  );
}


/*
 * Return the data value corresponding to a position along a
 * lookup table.
 *
 * This replaces the old direct interpolation between xMin/xMax
 * and yMin/yMax.
 */
function interpolateLookup(
  lookup,
  fraction
) {
  const boundedFraction = Math.max(
    0,
    Math.min(1, fraction)
  );

  const exactIndex =
    boundedFraction *
    (lookup.length - 1);

  const lowerIndex =
    Math.floor(exactIndex);

  const upperIndex = Math.min(
    lowerIndex + 1,
    lookup.length - 1
  );

  const remainder =
    exactIndex - lowerIndex;

  return (
    lookup[lowerIndex] +
    remainder *
      (
        lookup[upperIndex] -
        lookup[lowerIndex]
      )
  );
}


function locateCoordinate(event) {
  if (!plotInfo) {
    return null;
  }

  const imageRectangle =
    image.getBoundingClientRect();

  if (
    imageRectangle.width <= 0 ||
    imageRectangle.height <= 0
  ) {
    return null;
  }

  const displayedX =
    event.clientX -
    imageRectangle.left;

  const displayedY =
    event.clientY -
    imageRectangle.top;

  /*
   * Convert the displayed image position back to the pixel
   * dimensions of the original rendered PNG.
   */
  const scaleX =
    plotInfo.imageWidth /
    imageRectangle.width;

  const scaleY =
    plotInfo.imageHeight /
    imageRectangle.height;

  const imageX =
    displayedX * scaleX;

  const imageY =
    displayedY * scaleY;

  const insidePanel =
    imageX >= plotInfo.panelLeft &&
    imageX <= plotInfo.panelRight &&
    imageY >= plotInfo.panelTop &&
    imageY <= plotInfo.panelBottom;

  if (!insidePanel) {
    return null;
  }

  /*
   * Calculate the pointer position as a fraction of the
   * plotting-panel width and height.
   */
  const horizontalFraction =
    (
      imageX -
      plotInfo.panelLeft
    ) /
    (
      plotInfo.panelRight -
      plotInfo.panelLeft
    );

  const verticalFraction =
    (
      imageY -
      plotInfo.panelTop
    ) /
    (
      plotInfo.panelBottom -
      plotInfo.panelTop
    );

  /*
   * Convert the panel fractions to values on the original data
   * scales. The lookup tables already account for log, square-root,
   * reverse and other invertible scale transformations.
   */
  const horizontalValue =
    interpolateLookup(
      plotInfo.horizontalLookup,
      horizontalFraction
    );

  const verticalValue =
    interpolateLookup(
      plotInfo.verticalLookup,
      verticalFraction
    );

  /*
   * With coord_flip(), horizontal panel movement represents the
   * original y aesthetic and vertical movement represents x.
   */
  const x = plotInfo.flipped
    ? verticalValue
    : horizontalValue;

  const y = plotInfo.flipped
    ? horizontalValue
    : verticalValue;

  return {
    x: x,
    y: y,
    displayedX: displayedX,
    displayedY: displayedY
  };
}


function coordinateText(position) {
  return (
    formatCoordinate(
      position.x,
      plotInfo.xIsDate,
      "x"
    ) +
    ", " +
    formatCoordinate(
      position.y,
      plotInfo.yIsDate,
      "y"
    )
  );
}


function showCrosshair(position) {
  crosshairX.style.display = "block";
  crosshairY.style.display = "block";

  crosshairX.style.left =
    position.displayedX + "px";

  crosshairY.style.top =
    position.displayedY + "px";
}


function hideCrosshair() {
  crosshairX.style.display = "none";
  crosshairY.style.display = "none";
}


if (!plotInfo) {
  layer.style.cursor = "default";

  coordinatesOutput.textContent =
    "Coordinate inspection is not available for this plot.";
}


layer.addEventListener(
  "mousemove",
  function(event) {
    const position =
      locateCoordinate(event);

    if (!position) {
      hideCrosshair();
      return;
    }

    showCrosshair(position);

    if (!selectedText) {
      coordinatesOutput.textContent =
        coordinateText(position);
    }
  }
);


layer.addEventListener(
  "mouseleave",
  function() {
    hideCrosshair();

    if (
      !selectedText &&
      plotInfo
    ) {
      coordinatesOutput.textContent =
        "Click inside the plotting panel to select coordinates";
    }
  }
);


layer.addEventListener(
  "click",
  function(event) {
    const position =
      locateCoordinate(event);

    if (!position) {
      return;
    }

    selectedText =
      coordinateText(position);

    coordinatesOutput.textContent =
      selectedText;

    copyButton.disabled = false;

    showCrosshair(position);
  }
);


async function copyCoordinates(text) {

  /*
   * Prefer the modern Clipboard API. This may be unavailable
   * in local HTML files or embedded IDE viewers.
   */
  if (
    navigator.clipboard &&
    typeof navigator.clipboard.writeText === "function"
  ) {
    try {
      await navigator.clipboard.writeText(text);
      return true;
    } catch (error) {
      /*
       * Continue to the fallback method.
       */
    }
  }

  /*
   * Fallback for local files and embedded viewers.
   */
  const textarea =
    document.createElement("textarea");

  textarea.value = text;

  textarea.setAttribute(
    "readonly",
    ""
  );

  textarea.style.position = "fixed";
  textarea.style.left = "-9999px";
  textarea.style.top = "0";

  document.body.appendChild(textarea);

  textarea.focus();
  textarea.select();

  textarea.setSelectionRange(
    0,
    textarea.value.length
  );

  let copied = false;

  try {
    copied =
      document.execCommand("copy");
  } catch (error) {
    copied = false;
  }

  document.body.removeChild(textarea);

  if (!copied) {
    throw new Error(
      "Clipboard access unavailable"
    );
  }

  return true;
}


copyButton.addEventListener(
  "click",
  async function() {
    if (!selectedText) {
      return;
    }

    const originalLabel =
      copyButton.textContent;

    try {
      await copyCoordinates(
        selectedText
      );

      copyButton.textContent =
        "Copied";

      window.setTimeout(
        function() {
          copyButton.textContent =
            originalLabel;
        },
        1200
      );

    } catch (error) {

      copyButton.textContent =
        "Copy failed";

      window.setTimeout(
        function() {
          copyButton.textContent =
            originalLabel;
        },
        1800
      );
    }
  }
);

</script>

</body>
</html>'
  )
  
  writeLines(
    html,
    html_file,
    useBytes = TRUE
  )
  
  viewer_fun <- getOption("viewer")
  
  if (
    viewer &&
    is.function(viewer_fun)
  ) {
    
    viewer_fun(html_file)
    
  } else {
    
    utils::browseURL(html_file)
  }
  
  invisible(plot)
}
