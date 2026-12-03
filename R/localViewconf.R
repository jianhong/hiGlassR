#' Default local viewconf — GM12878 Hi-C, chr14:50–90 Mb (hg19)
#'
#' Returns a minimal but complete viewconf as an R list.  Pass this to
#' \code{coolviewer()} or modify it to point at your own tilesets.
#' @param localhost the hostname.
#' @param port the port number.
#' @export
default_local_viewconf <- function(localhost="http://127.0.0.1", port=3838) {
  localhost <- paste(localhost, port, sep=':')
  default_router <- .globals$api_path
  full_router <- paste0(localhost, default_router)
  list0L <- setNames(list(), character(0))
  list(
    editable  = TRUE,
    tracksEditable = TRUE,
    hideHeader = FALSE,
    zoomFixed = FALSE,
    trackSourceServers = list(full_router, "https://higlass.io/api/v1"),          # same origin — no port juggling
    exportViewUrl      = paste0(default_router, "/viewconfs"),
    views = list(
      list(
        uid = "main-view",
        initialXDomain = list(0, 2000000000),
        initialYDomain = list(0, 2000000000),
        genomePositionSearchBox = list(
           autocompleteServer = full_router,
           autocompleteId     = "autocompleteId",
           chromInfoServer    = full_router,
           chromInfoId        = "hg19",
           visible            = FALSE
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
                name = 'top coordinates',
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
              width = 80L,
              options = list(
                name = 'left-axis1',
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
                  server     = full_router, # same origin
                  tilesetUid = "synthetic-hic-uuid-0001",  # Rao 2014 GM12878
                  options = list(
                    name               = "Synthetic Hi-C",
                    colorRange         = list("white",
                                              "rgba(245,166,35,1.0)",
                                              "rgba(208,2,27,1.0)",
                                              "black"),
                    heatmapValueScaling   = "log",
                    valueScaleMin         = 0.0001,
                    valueScaleMax         = 10,
                    showMousePosition     = TRUE,
                    mousePositionColor    = "#999999",
                    labelPosition         = "topLeft",
                    labelColor            = "black",
                    labelBackgroundColor  = "white",
                    labelBackgroundOpacity = 0.5,
                    showTooltip           = TRUE,
                    totalLength           = 2000000000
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
    zoomLocks      = list(locksByViewUid = list0L, locksDict = list0L),
    locationLocks  = list(locksByViewUid = list0L, locksDict = list0L),
    valueScaleLocks = list(locksByViewUid = list0L, locksDict = list0L)
  )
}

create_local_viewconf <- function(session){
  uid <- session$token
  hostname <- session$clientData$url_hostname
  port <- session$clientData$url_port
  protocol <- session$clientData$url_protocol
  localhost <- paste0(protocol, '//', hostname)
  localserver <- paste0(localhost, ':', port, .globals$api_path)
  chromInfoPath <- paste0(localserver, '/chrom-sizes/?id=', uid)
  viewconf <- default_local_viewconf(localhost=localhost, port=port)
  viewconf$views[[1]]$chromInfoPath <- chromInfoPath
  viewconf$views[[1]]$genomePositionSearchBox$chromInfoId <- uid
  viewconf$views[[1]]$genomePositionSearchBox$autocompleteId <-
    sub('.{10}$', 'chromlabel', uid)
  viewconf$views[[1]]$autocompleteSource <-
    paste0(localserver, '/suggest/?d=',
           viewconf$views[[1]]$genomePositionSearchBox$autocompleteId,
           '&')
  viewconf$views[[1]]$tracks$center[[1]]$contents[[1]]$tilesetUid <- uid
  viewconf$views[[1]]$tracks$center[[1]]$contents[[1]]$options$name <- 'localfile'
  len_info <- fetch_cooler_lengthinfo(uid)
  totalLength <- len_info$totalLength
  viewconf$views[[1]]$tracks$center[[1]]$contents[[1]]$options$totalLength <-
    len_info$totalLength
  viewconf$views[[1]]$initialXDomain <- list(0, totalLength)
  viewconf$views[[1]]$initialYDomain <- list(0, totalLength)
  viewconf$views[[1]]$tracks$center[[1]]$contents[[1]]$options$maxWidth <-
    len_info$maxWidth
  viewconf$views[[1]]$tracks$top <- list(
    list(
      chromInfoPath    = chromInfoPath,
      type   = "horizontal-chromosome-labels",
      height = 30L,
      uid = sub('.{10}$', 'chromlabel', uid),
      server = localserver,
      tilesetUid = uid,
      options = list(
        tickPositions      = "even",
        tickFormat         = "si",
        showMousePosition  = TRUE,
        mousePositionColor = "#999999"
      )
    )
  )
  return(viewconf)
}
