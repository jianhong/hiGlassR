#' Browse cool files
#' @param viewconf A named list following the HiGlass viewconf schema.
#'   Defaults to a bundled example showing GM12878 Hi-C at chr14:50–90 Mb (hg19).
#' @param width,height Widget dimensions (CSS units or pixels).
#' @param elementId Optional explicit HTML element id.
#' @return An object of class htmlwidget
#' @import htmlwidgets
#' @importFrom methods getPackageName
#' @export
coolViewer <- function(viewconf = default_viewconf(),
                       width="100%", height=600,
                       elementId = NULL){
  htmlwidgets::createWidget(
    name = 'coolviewer',
    x = list(viewconf=viewconf),
    width = width,
    height = height,
    package = getPackageName(),
    elementId = elementId
  )
}

#' Default viewconf — GM12878 Hi-C, chr14:50–90 Mb (hg19)
#'
#' Returns a minimal but complete viewconf as an R list.  Pass this to
#' \code{coolviewer()} or modify it to point at your own tilesets.
#'
#' @export
default_viewconf <- function() {
  list(
    editable  = TRUE,
    zoomFixed = FALSE,
    trackSourceServers = list("https://higlass.io/api/v1"),
    exportViewUrl      = "https://higlass.io/api/v1/viewconfs",
    views = list(
      list(
        uid = "main-view",
        # chr14:50Mb–90Mb in hg19 absolute coordinates
        # chr1–chr13 total = 1,869,342,630 bp
        initialXDomain = list(1919342630, 1959342630),
        initialYDomain = list(1919342630, 1959342630),
        genomePositionSearchBox = list(
          autocompleteServer = "https://higlass.io/api/v1",
          autocompleteId     = "OHJakQICQD6gTD7skx4EWA",
          chromInfoServer    = "https://higlass.io/api/v1",
          chromInfoId        = "hg19",
          visible            = TRUE
        ),
        layout = list(x = 0, y = 0, w = 12, h = 12,
                      i = "main-view", moved = FALSE, static = FALSE),
        tracks = list(
          top = list(
            list(
              uid    = "top-axis",
              type   = "top-axis",
              height = 20L,
              options = list(
                tickPositions      = "even",
                tickFormat         = "si",
                showMousePosition  = TRUE,
                mousePositionColor = "#999999"
              )
            )
          ),
          left = list(
            list(
              uid   = "left-axis",
              type  = "left-axis",
              width = 20L,
              options = list(
                tickPositions      = "even",
                tickFormat         = "si",
                showMousePosition  = TRUE,
                mousePositionColor = "#999999"
              )
            )
          ),
          center = list(
            list(
              uid  = "hic-heatmap",
              type = "combined",
              contents = list(
                list(
                  uid        = "hic-heatmap-inner",
                  type       = "heatmap",
                  server     = "https://higlass.io/api/v1",
                  tilesetUid = "CQMd6V_cRw6iCI_-Unl3PQ",  # Rao 2014 GM12878
                  options = list(
                    name               = "GM12878 in-situ MboI (Rao 2014)",
                    colorRange         = list("white",
                                              "rgba(245,166,35,1.0)",
                                              "rgba(208,2,27,1.0)",
                                              "black"),
                    heatmapValueScaling   = "log",
                    valueScaleMin         = 0.0001,
                    valueScaleMax         = 0.05,
                    showMousePosition     = TRUE,
                    mousePositionColor    = "#999999",
                    labelPosition         = "topLeft",
                    labelColor            = "black",
                    labelBackgroundColor  = "white",
                    labelBackgroundOpacity = 0.5,
                    showTooltip           = TRUE
                  )
                )
              )
            )
          ),
          right  = list(),
          bottom = list()
        )
      )
    ),
    zoomLocks      = list(locksByViewUid = list(), locksDict = list()),
    locationLocks  = list(locksByViewUid = list(), locksDict = list()),
    valueScaleLocks = list(locksByViewUid = list(), locksDict = list())
  )
}

#' Shiny bindings for coolViewer
#'
#' Output and render functions for using coolViewer within Shiny
#' applications and interactive Rmd documents.
#'
#' @param outputId output variable to read from
#' @param width,height Must be a valid CSS unit (like \code{'100\%'},
#'   \code{'400px'}, \code{'auto'}) or a number, which will be coerced to a
#'   string and have \code{'px'} appended.
#' @param expr An expression that generates a coolViewer
#' @param env The environment in which to evaluate \code{expr}.
#' @param quoted Is \code{expr} a quoted expression (with \code{quote()})? This
#'   is useful if you want to save an expression in a variable.
#'
#' @name coolViewer-shiny
#'
#' @export
coolViewerOutput <- function(outputId, width = '100%', height = '600px'){
  htmlwidgets::shinyWidgetOutput(outputId, 'coolviewer', width, height,
                                 package = 'hiGlassR')
}

#' @rdname coolViewer-shiny
#' @export
rendercoolViewer <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) { expr <- substitute(expr) } # force quoted
  htmlwidgets::shinyRenderWidget(expr, coolViewerOutput, env, quoted = TRUE)
}

