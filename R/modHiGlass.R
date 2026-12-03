#' @importFrom shiny NS fileInput fluidRow moduleServer observeEvent parseQueryString reactiveValues column
NS0 <- function(namespace, id, postfix){
  NS(namespace, id=paste0(id, postfix))
}

hiGlassUI <- function(id, postfix=1){
  fluidRow(
    column(
      3,
      # fileInput(NS0(id, 'cvfile', postfix), label = 'config file',
      #          accept=c('.config')),
      fileInput(NS0(id, 'coolfile', postfix), label = 'cool file',
                accept=c('.mcool', '.cool', '.hic'))#,

      # tags$div(#TODO, use javascript to load files from local, no upload anymore
      #   tags$label("Select a local text file:", `for` = "local_file_picker"),
      #   tags$br(),
      #   tags$input(type = "file", id = NS0(id, "local_file_picker", postfix),
      #              accept = "'.txt'"),
      #   tags$hr(),
      #
      #   numericInput(NS0(id, "bytes_to_read", postfix),
      #                "Number of bytes to extract:", value = 50, min = 1),
      #   actionButton(NS0(id, "read_btn", postfix),
      #                "Read Snippet", class = "btn-primary"),
      #   h4("Results from Shiny (R):"),
      #   verbatimTextOutput(NS0(id, "shiny_output", postfix)),
      #   tags$script(HTML(paste0("
      #       let selectedFile = null;
      #
      #       document.getElementById('", NS0(id, "local_file_picker", postfix),
      #       "').addEventListener('change', function(event) {
      #         selectedFile = event.target.files[0];
      #       });
      #
      #       // Listen for the custom action button click event from Shiny
      #       $(document).on('click', '#", NS0(id, "read_btn", postfix), "', function() {
      #         if (!selectedFile) {
      #           alert('Please select a file first!');
      #           return;
      #         }
      #
      #         // Fetch the requested byte size directly from Shiny's numeric input
      #         const bytesToRead = $('#", NS0(id, "bytes_to_read", postfix), "').val() || 500;
      #
      #         // 1. Slice the file locally from byte 0 to the desired limit
      #         const blobSlice = selectedFile.slice(0, bytesToRead);
      #
      #         // 2. Read only that slice into memory
      #         const reader = new FileReader();
      #
      #         reader.onload = function(event) {
      #           const textChunk = event.target.result;
      #
      #           // 3. Send ONLY this small piece of data back to R
      #           Shiny.setInputValue('", NS0(id, "js_file_chunk", postfix), "', textChunk, {priority: 'event'});
      #         };
      #
      #         // Read the slice as text (or use readAsArrayBuffer for binary files)
      #         reader.readAsText(blobSlice);
      #       });
      #       ")))
      # )
    ),
    column(
      9,
      coolViewerOutput(NS0(id, 'coolViewer', postfix), width = '100%', height='90vh')
    )
  )
}


hiGlassServer <- function(id, postfix=1, viewconf, ...) {
  moduleServer(id, function(input, output, session) {
    ## create the viewconf
    local <- reactiveValues(viewconf=viewconf)
    output[[paste0("coolViewer", postfix)]] <-
      rendercoolViewer(coolViewer(viewconf=local$viewconf))

    # observeEvent(input[[paste0("cvfile", postfix)]], {
    #   print(input[[paste0("cvfile", postfix)]])
    #   ## update the viewconf
    # })

    observeEvent(input[[paste0('coolfile', postfix)]], {
      .globals$useruploaded[[session$token]] <- input[[paste0("coolfile", postfix)]]
      local$viewconf <- create_local_viewconf(session=session)
    })
    # output[[paste0("shiny_output", postfix)]] <- renderPrint({
    #   req(input[[paste0("js_file_chunk", postfix)]])
    #   input[[paste0("js_file_chunk", postfix)]]
    # })

  })
}
