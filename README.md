
<!-- README.md is generated from README.Rmd. Please edit that file -->

# nswtheme

<!-- badges: start -->

[![R-CMD-check](https://github.com/digitalnsw/nswtheme/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/digitalnsw/nswtheme/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

The goal of `nswtheme` is to provide a R tool kit for styles, patterns
and standards following the [Digital NSW, NSW Design
System](https://github.com/digitalnsw/nsw-design-system)

## Installation

You can install nswtheme like so:

``` r
# CRAN release (not yet!)
# install.packages('nswtheme')

# development version
install.packages('pak')
pak::pak('digitalnsw/nswtheme')
```

## Usage

In many instances it may be sufficient to set the global theme using
`theme_nsw()` which will set a default NSW Government theme for
`ggplot2` visualisations

``` r
library(ggplot2)
library(nswtheme)

set_theme(theme_nsw())

# default blue + styling
ggplot(mpg, aes(x = hwy)) +
  geom_histogram()
#> `stat_bin()` using `bins = 30`. Pick better value `binwidth`.
```

<img src="man/figures/README-unnamed-chunk-2-1.png" alt="" width="100%" />

``` r

ggplot(mpg, aes(x = hwy, fill = factor(cyl))) +
  geom_histogram()
#> `stat_bin()` using `bins = 30`. Pick better value `binwidth`.
```

<img src="man/figures/README-unnamed-chunk-2-2.png" alt="" width="100%" />

More control is available through palette functions such as
`pal_waratah()`. See `vignette("nswtheme")` for usage guidelines.

# Notes

Convention A: The modern scales / tidyverse convention (recommended) In
recent versions of scales (v1.3.0+), the tidyverse standardized on
functional prefixes:

- `scale_*()`: ggplot2 scale layers (scale_colour_nsw(),
  scale_fill_nsw())
- `pal_*()`: Palette generator functions returning a closure (pal_nsw(),
  pal_waratah(), pal_manual())
- `col_*()`: Direct color lookup and manipulation (col_nsw(),
  col_distinct())
