api_tiles <- function(tile_ids) {
  tiles <- lapply(tile_ids, function(tid) {
    parts <- strsplit(tid, "\\.")[[1]]
    uid   <- parts[1]
    z     <- as.integer(parts[2])
    x     <- as.integer(parts[3])
    y     <- if (length(parts) >= 4) as.integer(parts[4]) else NULL

    ts <- tilesets[[uid]]
    if (is.null(ts)){
      if(.globals$debug>1) {
        message("api_tiles uid: ", uid)
        # print(names(.globals$useruploaded))
      }
      if(uid %in% names(.globals$useruploaded)){## user uploaded file
        if(.globals$debug>1) {
          message('api_tiles uid user uploaded file:', uid)
        }
        return(fetch_cooler_tile(.globals$useruploaded[[uid]]$datapath, z, x, y))
      }else{
        return(list(error = "Unknown tileset"))
      }
    }

    synthetic_tile(z, x, y)
  })
  names(tiles) <- tile_ids

  return(tiles)
}


#' @importFrom base64enc base64encode
encodeing <- function(m){
  m_float32 <- matrix(as.single(m), nrow = nrow(m))
  raw_data <- writeBin(as.vector(m_float32), raw(), size = 4)
  base64encode(raw_data)
}

# .mcool via rhdf5
fetch_cooler_tile <- function(path, z, x, y) {
  if(.globals$debug>1) message("fetch_cooler_tile path: ", path)
  # pick resolution for zoom level
  # the z=0 is the maxRes
  # the z=maxZoom is the minRes
  res <- cooler_resolutions(path)# res is characters from maximal to lowest
  chromLengths <- cooler_chrLen(path)
  totalLength <- sum(chromLengths)
  maxRes <- max(as.integer(res))
  minRes <- min(as.integer(res))
  perBlock <- minRes * .globals$TILE_SIZE
  # maxZoom <- ceiling(log2(totalLength/perBlock))
  # k <- maxZoom - z
  # zoomLevel <- 2^k*minRes
  # res_z <- res[which.min(abs(as.integer(res)/zoomLevel - 1))[1]]
  res_z <- res[z+1]
  tileSize <- .globals$TILE_SIZE
  # read bins and pixels at this resolution...
  if(.globals$debug>1) {
    message('fetch_cooler_tile zoom=', z, ', selected res=',
            res_z, ', x=', x, ', y=', y)
  }
  if(x<y){
    mat <- t(cooler_pixels(coolfile=path, resolution=res_z,
                         bin1_start=x*tileSize, bin2_start=y*tileSize,
                         wid1=tileSize, wid2=tileSize,
                         normalization='balanced'))
  }else{
    mat <- cooler_pixels(coolfile=path, resolution=res_z,
                         bin1_start=y*tileSize, bin2_start=x*tileSize,
                         wid1=tileSize, wid2=tileSize,
                         normalization='balanced')
  }

  mat[is.na(mat)] <- 0
  if(.globals$debug>1) {
    message('fetch_cooler_tile res: ', res_z)
    message('fetch_cooler_tile dim of mat: ', nrow(mat), ' X ', ncol(mat))
    message('fetch_cooler_tile max: ', max(mat, na.rm = TRUE))
    message('fetch_cooler_tile min: ', min(mat, na.rm = TRUE))
    # if(.globals$debug>2){
    #   print(mat[c(1:2), c(1:2, 254:256)])
    # }
  }

  list(
    dtype  = "float32",
    shape  = list(tileSize, tileSize),
    size = 0.8, #as.integer(res_z),
    min_value = 0.0,
    max_value = max(mat, na.rm = TRUE),
    dense  = encodeing(mat),
    tilePos = list(x,y)
  )
}

# .bw via rtracklayer
#' @importFrom GenomicRanges GRanges
#' @importFrom IRanges IRanges
#' @importFrom rtracklayer import
fetch_bigwig_tile <- function(path, z, x) {
  tile_width <- 2^(32 - z)
  start <- x * tile_width; end <- start + tile_width
  gr  <- GRanges("chr1", IRanges(start, end))
  bw  <- import(path, which = gr, as = "NumericList")
  list(dense = as.numeric(bw[[1]]), dtype = "float32")
}
