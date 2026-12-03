api_chrom_sizes <- function(assembly, output=c('response', 'max_width', 'sizes')) {
  output <- match.arg(output)
  sizes <- switch(assembly,
                  hg19 = list(
                    list("chr1",  249250621L), list("chr2",  243199373L),
                    list("chr3",  198022430L), list("chr4",  191154276L),
                    list("chr5",  180915260L), list("chr6",  171115067L),
                    list("chr7",  159138663L), list("chr8",  146364022L),
                    list("chr9",  141213431L), list("chr10", 135534747L),
                    list("chr11", 135006516L), list("chr12", 133851895L),
                    list("chr13", 115169878L), list("chr14", 107349540L),
                    list("chr15", 102531392L), list("chr16",  90354753L),
                    list("chr17",  81195210L), list("chr18",  78077248L),
                    list("chr19",  59128983L), list("chr20",  63025520L),
                    list("chr21",  48129895L), list("chr22",  51304566L),
                    list("chrX",  155270560L), list("chrY",   59373566L),
                    list("chrM",      16571L)
                  ),
                  list()
  )
  if(!length(sizes)){
    ## load from cooler file
    len_info <- fetch_cooler_lengthinfo(assembly)
    sizes <- len_info$chromsizes
  }
  switch (output,
          'response' = {
            cors <- list(
              "Content-Type"                 = "text/html; charset=utf-8",
              "Access-Control-Allow-Origin"  = "*",
              "Access-Control-Allow-Methods" = "GET, OPTIONS"
            )
            sizes <- do.call(rbind, sizes)
            sizes <- paste(sizes[, 1], sizes[, 2], sep='\t')
            sizes <- paste0(paste(sizes, collapse = '\n'), '\n')
            return(list(status = 200L, headers = cors, body = sizes))
          },
          'max_width' = return(sum(vapply(sizes, function(.ele) .ele[[2]], numeric(1L)))),
          'sizes' = return(sizes),
          return(list(chromsizes = sizes))
  )
}
