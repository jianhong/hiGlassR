tilesets <- list(
  "synthetic-hic-uuid-0001" = list(
    name     = "Synthetic Hi-C",
    type     = "cooler",
    datatype = "matrix",
    max_zoom = 1L,
    coordSystem = "hg19"
  )
)

# Synthetic tile — returns a 256×256 gradient matrix
# Replace with real cooler/bigwig tile fetching
synthetic_tile <- function(z, x, y = NULL) {
  n <- .globals$TILE_SIZE
  ## example return   {"CQMd6V_cRw6iCI_-Unl3PQ.0.0.0": {"min_value": 0.0, "max_value": 1.2987070083618164, "dense": "...", "size":1,"dtype":"float32"}}
  if (!is.null(y)) {
    # 2D matrix tile (Hi-C)
    mat <- outer(seq_len(n), seq_len(n), function(i, j) {
      exp(-((i - j)^2) / (2 * (n / (z + 1))^2))
    })
    if(.globals$debug>1) {
      message('synthetic_tile dim of mat: ', nrow(mat), ' X ', ncol(mat))
      message('synthetic_tile max: ', max(mat, na.rm = TRUE))
    }
    list(
      dtype  = "float32",
      shape  = list(n, n),
      size = 1,
      min_value = 0.0,
      max_value = 1,
      dense  = encodeing(mat)
    )
  } else {
    # 1D vector tile (bigwig)
    list(
      dense     = sin(seq(0, pi * 2, length.out = n)) * 50 + 50,
      dtype     = "float32",
      min_value = 0,
      max_value = 1
    )
  }
}
