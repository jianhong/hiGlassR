api_tileset_info <- function(uid) {
  ts <- tilesets[[uid]]
  if (is.null(ts)) {
    if(uid %in% names(.globals$useruploaded)){## user uploaded file
      if(.globals$debug>1) {
        message('api_tileset_info: info user uploaded file: ', uid)
      }
      return(fetch_cooler_tileinfo(uid))
    }else{
      return(list(error = "Unknown tileset"))
    }
  }

  tile_size <- 256L
  # max_width must be exactly 2^max_zoom * tile_size
  max_width <- 4194304000

  # Total genome size — sum of all chrom sizes
  # hg19: ~3,095,677,412 bp; use max_width rounded up to next power of 2
  # For synthetic data use max_width directly
  genome_size <- api_chrom_sizes(ts$coordSystem, output = 'max_width')     #ts$coordSystem is assembly id like hg19

  info <- list()
  info[[uid]] <- list(
    name               = ts$name,
    datatype           = ts$datatype,
    coordSystem        = ts$coordSystem,

    # ── Fields QQ() validates ──────────────────────────────
    max_zoom           = ts$max_zoom,
    bins_per_dimension = tile_size,       # same as tile_size for 2D tracks
    max_width          = max_width,

    # min/max position in tile coordinates
    min_pos            = list(0L, 0L),    # list() → JSON array
    max_pos            = list(genome_size, genome_size),

    # ── Chromsizes — must be list of [name, size] pairs ───
    # NOT a named list — HiGlass expects an array of 2-element arrays
    chromsizes         = api_chrom_sizes(ts$coordSystem, output="sizes")
  )

  return(info)
}

# Args:
#   request (django.http.HTTPRequest): The request object
# containing tileset_ids in the 'd' parameter.
# Return:
#   django.http.JsonResponse: A JSON object containing
# the tileset meta-information

fetch_cooler_tileinfo <- function(uid) {
  path <- .globals$useruploaded[[uid]]$datapath
  len_info <- fetch_cooler_lengthinfo(uid)
  normalizations <- cooler_normalizations(path)
  info <- list()
  info[[uid]] <- list(
    name = 'localfile',
    datatype = 'matrix',
    coordSystem = uid,
    coordSystem2 = "",

    resolutions = as.list(len_info$resolutions),
    max_zoom = length(len_info$resolutions)-1, #len_info$maxZoom,
    bins_per_dimension = .globals$TILE_SIZE,
    max_width = len_info$maxWidth,

    min_pos = list(0.0, 0.0),
    max_pos = list(len_info$totalLength, len_info$totalLength),

    transform = list(normalizations),
    mirror_tiles = "false", # all are symmetric matrices

    # ── Chromsizes — must be list of [name, size] pairs ───
    chromsizes = unname(len_info$chromsizes)
  )
  return(info)
}

fetch_cooler_lengthinfo <- function(uid){
  path <- .globals$useruploaded[[uid]]$datapath
  res <- sort(as.integer(cooler_resolutions(path)))
  chromNames <- cooler_chromosomes(path)
  chromLengths <- cooler_chrLen(path)
  chromsizes <- Map(list, chromNames, chromLengths)
  totalLength <- sum(chromLengths)
  #maxRes <- max(res)
  minRes <- min(res)
  perBlock <- minRes * .globals$TILE_SIZE
  ## the max zoom levels need to cover the whole genome when using the best resolution.
  maxZoom <- ceiling(log2(totalLength/perBlock))
  maxWidth <- minRes * .globals$TILE_SIZE * 2^maxZoom
  return(list(
    resolutions = res,
    chromsizes = chromsizes,
    totalLength = totalLength,
    maxWidth = maxWidth,
    maxZoom = maxZoom,
    perBlock = perBlock
  ))
}

