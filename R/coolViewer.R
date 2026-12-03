#' Browse cool files
#' @param viewconf A named list following the HiGlass viewconf schema.
#'   Defaults to a bundled example showing GM12878 Hi-C at chr14:50–90 Mb (hg19).
#' @param width,height Widget dimensions (CSS units or pixels).
#' @param elementId Optional explicit HTML element id.
#' @return An object of class htmlwidget
#' @importFrom htmlwidgets createWidget shinyWidgetOutput shinyRenderWidget
#' @importFrom methods getPackageName
#' @export
coolViewer <- function(viewconf = default_viewconf(),
                       width="100%", height=600,
                       elementId = NULL){
  localFile=FALSE ## currently localFile does not work. can not regist the dataFetcher.
  createWidget(
    name = 'coolviewer',
    x = list(viewconf=viewconf, localFile=localFile),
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
    viewEditable = TRUE,
    tracksEditable = TRUE,
    hideHeader = FALSE,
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
          # chromInfoPath = 'https://s3.amazonaws.com/pkerp/data/hg19/chromSizes.tsv',
          # hideAvailableAssemblies = TRUE,
          autocompleteServer = "https://higlass.io/api/v1",
          autocompleteId     = "OHJakQICQD6gTD7skx4EWA",
          chromInfoServer    = "https://higlass.io/api/v1",
          chromInfoId        = "hg19",
          visible            = TRUE
        ),
        layout = list(x = 0, y = 0, w = 12, h = 12,
                      i = "main-view", moved = FALSE, static = FALSE),
        genome = "hg19",
        tracks = list(
          top = list(
            list(
              uid = "OHJakQICQD6gTD7skx4EWA",
              type = "horizontal-gene-annotations",
              tilesetUid = 'OHJakQICQD6gTD7skx4EWA',
              server = 'https://higlass.io/api/v1',
              height = 60L,
              options = list(
                name = "Gene Annotations (hg19)",
                fontSize = 10,
                labelColor = "black",
                labelBackgroundColor = "#ffffff",
                labelPosition = "hidden",
                labelLeftMargin = 0,
                labelRightMargin = 0,
                labelTopMargin = 0,
                labelBottomMargin = 0,
                minHeight = 24,
                plusStrandColor = "blue",
                minusStrandColor = "red",
                trackBorderWidth = 0,
                trackBorderColor = "black",
                showMousePosition = FALSE,
                mousePositionColor = "#000000",
                geneAnnotationHeight = 16,
                geneLabelPosition = "outside",
                geneStrandSpacing = 4
              )
            ),
            list(
                chromInfoPath= "https://s3.amazonaws.com/pkerp/data/hg19/chromSizes.tsv",
                type="horizontal-chromosome-labels",
                height = 30L,
                uid= "X4e_1DKiQHmyghDa6lLMVA",
                tilesetUid = 'N12wVGG9SPiTkk03yUayUw',
                server = 'https://higlass.io/api/v1',
                options = list(
                  color= "#808080",
                  stroke= "#ffffff",
                  fontSize = 12,
                  fontIsLeftAligned = FALSE,
                  showMousePosition = FALSE,
                  mousePositionColor= "#000000",
                  reverseOrientation = FALSE
                )
            )
          ),
          left = list(

          ),
          center = list(
            list(
              uid  = "hic-heatmap",
              type = "combined",
              contents = list(
                list(
                  uid        = "GjuZed1ySGW1IzZZqFB9BA",
                  type       = "heatmap",
                  server     = "https://higlass.io/api/v1",
                  tilesetUid = "CQMd6V_cRw6iCI_-Unl3PQ",  # Rao 2014 GM12878
                  options = list(
                    maxZoom = NULL,
                    labelPosition = "bottomRight",
                    name = "Rao et al. (2014) GM12878 MboI (allreps) 1kb",
                    backgroundColor = "#eeeeee",
                    labelLeftMargin = 0,
                    labelRightMargin = 0,
                    labelTopMargin = 0,
                    labelBottomMargin = 0,
                    labelShowResolution = TRUE,
                    labelShowAssembly = TRUE,
                    colorRange = list(
                      "white",
                      "rgba(245,166,35,1.0)",
                      "rgba(208,2,27,1.0)",
                      "black"
                    ),
                    colorbarBackgroundColor = "#ffffff",
                    minWidth = 100,
                    minHeight = 100,
                    colorbarPosition = "topRight",
                    trackBorderWidth = 0,
                    trackBorderColor = "black",
                    heatmapValueScaling = "log",
                    showMousePosition = FALSE,
                    mousePositionColor = "#000000",
                    showTooltip = FALSE,
                    extent = "full",
                    zeroValueColor = NULL,
                    scaleStartPercent = "0.00000",
                    scaleEndPercent = "1.00000"
                  ),
                  transforms = list(name='ICE', value='weight')
                )
                # ,list(
                #   type = "2d-chromosome-grid",
                #   local = TRUE,
                #   orientation = "2d",
                #   chromInfoPath = "https://s3.amazonaws.com/pkerp/data/hg19/chromSizes.tsv",
                #   thumbnail = NULL,
                #   uid = "dg7XLo2kT2CxvJb6cAKBQQ",
                #   options = list(
                #     lineStrokeWidth = 1,
                #     lineStrokeColor = "black"
                #   )
                # )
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
  shinyWidgetOutput(outputId, 'coolviewer', width, height,
                                 package = 'hiGlassR')
}

#' @rdname coolViewer-shiny
#' @export
rendercoolViewer <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) { expr <- substitute(expr) } # force quoted
  shinyRenderWidget(expr, coolViewerOutput, env, quoted = TRUE)
}

