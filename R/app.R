#' @importFrom shiny runApp fluidPage titlePanel
hiGlassApp <- function(maxRequestSize = 1*1024^3,
                       ...){
  options(shiny.maxRequestSize = maxRequestSize)
  ## create viewconfig file
  viewconf <- default_viewconf()
  ui <- fluidPage(
      titlePanel("Hello HiGlass!"),
          hiGlassUI('higlass')
      )

  server <- function(input, output, session) {
    hiGlassServer('higlass', viewconf=viewconf)
  }
  runApp(make_app(ui = ui, server = server, ...))
}
