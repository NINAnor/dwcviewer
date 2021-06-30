## server.R ##
server <- function(input, output){
  
  # Load the data given the ID of the dataset
  table_reactive = eventReactive(input$run, {
    
    unzip (input$upload$datapath, exdir = "/home/rstudio/app/data/unzip")
    event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
    occurrence <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
    meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()
    out <- list(event, occurrence, meta)
    return(out)
  })
  
  # Select a taxonomic group to display
  output$subtaxon <- renderUI({
    choices <- unique(occ()[input$taxon])
    choices <- append(choices, "All", 0)
    selectInput("subT", "Subset:", 
                choices = as.character(unlist(choices)),
                selected = NULL)
  })
  
    # Slider for number of points to be plotted
  output$years <- renderUI({
    
    y <- occ() %>% 
      select("modified") %>% 
      mutate(date = as.Date(.$modified)) %>% 
      mutate(years = as.numeric(format(date, format = "%Y")))
    
    sliderInput("years", 
                label = "Select years to be vizualised", 
                min = min(y$years, isolate(input$years)),
                max = max(y$years, isolate(input$years)),
                value = c(min(y$years, isolate(input$years)), 
                          max(y$years, isolate(input$years))), # max(nrow(event()), isolate(input$myslider)), 50,
                ticks = FALSE,
                step = 1,
                sep = "")
  })
  
  #####################
  # Prepare the files #
  #####################
  
  event <- reactive({as.data.frame(table_reactive()[1])})
  
  occ <- reactive({
    
    df <- as.data.frame(table_reactive()[2])
    
    print(input$subT)
    
    if(is.null(input$subT) == TRUE){
      df <- df
    }
    
    
    else{
      df <- df#df <- df %>% filter(df[input$taxon] == input$subT)
    }
    return(df)
  }) 
  
  
  meta <- reactive({list(table_reactive()[3])})
  
  ### Plot the raw tables ###
  output$table_event = renderDataTable(event())
  output$table_occ = renderDataTable(occ())
  
  
  ### SUBMENU STAT ###
  output$sex <- renderPlotly({
    df <- occ() %>% group_by(sex) %>% summarise(n = n()) 
    p <- plot_interactive(df, "sex", "Sex")
    ggplotly(p) })
  
  output$lifestage <- renderPlotly({
    df <- occ() %>% group_by(lifeStage) %>% summarise(n = n()) 
    p <- plot_interactive(df, "lifeStage", "Life stage")
    ggplotly(p) })
  
  output$taxon_plot <- renderPlotly({
    df <- occ() %>% group_by(occ()[input$taxon]) %>% summarise(n = n()) 
    p <- ggplot(data=df, aes_string(x = input$taxon, y = "n")) + 
      geom_col(data = df, fill='darkgrey') +
      geom_col(data = df[which.max(df[["n"]]),], fill = '#FFA500') +
      theme_classic() +
      theme(axis.text.x = element_text(angle = 45, vjust = 0.5, hjust=1)) +
      xlab(" ")
    ggplotly(p) })
  
  # Plot date of occurrence
  output$months <- renderPlotly({
    df <- df_time(occ(), "months")
    p <- plot_interactive(df, "months", "Months")
    ggplotly(p) 
  })
  
  output$days <- renderPlotly({
    df <- df_time(occ(), "days")
    p <- plot_interactive(df, "days", "Days of the week")
    ggplotly(p) 
  })
  
  ### MAP TAB ###
  
  # Slider for number of points to be plotted
  output$slider <- renderUI({
    sliderInput("myslider", "Slider text", 1,
                max(nrow(event()), isolate(input$myslider)), 50,
                ticks = FALSE,
                step = 10)
  })
  
  points <- reactive({
    
    for_map <- event() %>% 
      dplyr::select(lon = decimalLongitude, lat = decimalLatitude) %>% 
      drop_na() %>% 
      slice(1:input$myslider)
    
    return(for_map)
  
  })
  
  # Plot the map
  output$map <- renderLeaflet({ 
    
    leaflet(points()) %>%
      addProviderTiles(providers$Esri.NatGeoWorldMap,
                       options = providerTileOptions(noWrap = TRUE)) %>%
      addMarkers(lng= ~lon,
                 lat= ~lat)
    
    })
  
  ### METADATA TAB ###
  output$DOI1 <- renderUI({
    attr(meta()$eml$additionalMetadata$metadata$gbif$citation,"identifier")
    })
  
  output$gbif_citation <- renderUI({
    meta()$eml$additionalMetadata$metadata$gbif$citation[[1]]
    })        
    
}
