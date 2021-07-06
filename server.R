## server.R ##
server <- function(input, output){
  
  # Load the data given the ID of the dataset
  table_reactive = eventReactive(input$run, {

    if(input$ID != ""){
      dataset = RJSONIO::fromJSON(paste0("http://api.gbif.org/v1/dataset/",
                                         input$ID,
                                         "/endpoint"))
      endpoint_url <- dataset[[1]]$url 
      download.file(endpoint_url, destfile="/home/rstudio/app/data/temp.zip", mode="wb")
      unzip ("/home/rstudio/app/data/temp.zip", exdir = "/home/rstudio/app/data/unzip")
    }
    
    else{
      unzip (input$upload$datapath, exdir = "/home/rstudio/app/data/unzip")
    }
      
    event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
    occurrence <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
    meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()
    out <- list(event, occurrence, meta)
    
    #########################
    ### HANDLING METADATA ###
    #########################
    output$gbif_citation <- renderText(meta$eml$additionalMetadata$metadata$gbif$citation[[1]])  
    return(out)
    
  })
  
  ############################
  ### CUSTOM SERVER INPUTS ###
  ############################
  
  # Select a taxonomic group to display
  output$subtaxon <- renderUI({
    choices <- unique(occ()[input$taxon])
    choices <- append(choices, "All", 0)
    selectInput("subT", label = 
                  shiny::HTML("<p><span style='color: white'>Select a taxon:</span></p>"), 
                choices = as.character(unlist(choices)),
                selected = NULL)
  })
  
  # Select years to display
  output$years <- renderUI({
    
    y <- occ() %>% 
      select("modified") %>% 
      mutate(date = as.Date(.$modified)) %>% 
      mutate(years = as.numeric(format(date, format = "%Y")))

    sliderInput("years", 
                label = shiny::HTML("<p><span style='color: white'>Select years to be vizualised</span></p>"), 
                min = min(y$years, isolate(input$years)),
                max = max(y$years, isolate(input$years)),
                value = c(min(y$years, isolate(input$years)), 
                          max(y$years, isolate(input$years))),
                ticks = FALSE,
                step = 1,
                sep = "")
  })
  
  #####################
  # Prepare the files #
  #####################

  event <- reactive({as.data.frame(table_reactive()[1] )%>% 
      mutate(date = as.Date(.$modified)) %>% 
      mutate(years = format(date, format = "%Y"))}) 
  
  event_subset <- eventReactive(input$years, {
    
    df <- event()
    df_years_f1 <- df %>% filter(df["years"] >= input$years[1])
    df_years_f1f2 <- df_years_f1 %>% filter(df_years_f1["years"] <= input$years[2])
    return(df_years_f1f2)
    
  })
  
  

  occ <- reactive({as.data.frame(table_reactive()[2]) %>% 
      mutate(date = as.Date(.$modified)) %>% 
      mutate(years = format(date, format = "%Y"))}) 
  
  occ_subset <- eventReactive(
    {input$subT 
    input$years}, {
    
    if(input$subT == "All"){ 
      df <- occ()
      df_years_f1 <- df %>% filter(df["years"] >= input$years[1])
      df_years_f1f2 <- df_years_f1 %>% filter(df_years_f1["years"] <= input$years[2])
      return(df_years_f1f2)
      }
      
    else{ 
      df_taxon <- occ() %>% filter(occ()[input$taxon] == input$subT)
      df_taxon_years_f1 <- df_taxon %>% filter(df_taxon["years"] >= input$years[1])
      df_taxon_years_f1f2 <- df_taxon_years_f1 %>% filter(df_taxon_years_f1["years"] <= input$years[2])
      return(df_taxon_years_f1f2)
      }
    
  })
  
  
  meta <- reactive({list(table_reactive()[3])})
  
  ######################
  ### SUBMENU TABLES ###
  ######################
  
  output$table_event = renderDataTable(event_subset())
  output$table_occ = renderDataTable(occ_subset())
  
  ###############################
  ### SUBMENU OCCURENCE STATS ###
  ###############################
  
  output$sex <- renderPlotly({
    df <- occ_subset() %>% group_by(sex) %>% summarise(n = n()) 
    p <- plot_interactive(df, "sex", "Sex")
    ggplotly(p) })
  
  output$lifestage <- renderPlotly({
    df <- occ_subset() %>% group_by(lifeStage) %>% summarise(n = n()) 
    p <- plot_interactive(df, "lifeStage", "Life stage")
    ggplotly(p) })
  
  output$observation <- renderPlotly({
    df <- occ_subset() %>% group_by(basisOfRecord) %>% summarise(n = n()) 
    p <- plot_interactive(df, "basisOfRecord", "Basis of Record")
    ggplotly(p) })
  
  output$taxon_plot <- renderPlotly({
    df <- occ_subset() %>% group_by(occ_subset()[input$taxon]) %>% summarise(n = n()) 
    p <- plot_interactive(df, input$taxon, "Taxon")
    ggplotly(p) })
  
  ###########################
  ### SUBMENU EVENT STATS ###
  ###########################
  
  # FACET the sampling protocol
  output$geography_plot <- renderPlotly({
    df <- event() %>% group_by(event()[input$geography]) %>% summarise(n = n()) 
    p <- plot_interactive(df, input$geography, "")
    ggplotly(p) })
  
  
  ################################
  ### SUBMENU OBS THROUGH TIME ###
  ################################
  
  output$months <- renderPlotly({
    df <- df_time(occ_subset(), "months")
    p <- plot_interactive(df, "months", "Months")
    ggplotly(p) 
  })
  
  output$days <- renderPlotly({
    df <- df_time(occ_subset(), "days")
    p <- plot_interactive(df, "days", "Days of the week")
    ggplotly(p) 
  })
  
  ###############
  ### MAP TAB ###
  ###############
  
  points <- reactive({
    
    for_map <- event_subset() %>% 
      dplyr::select(lon = decimalLongitude, lat = decimalLatitude) %>% 
      drop_na() 
    return(for_map)
  
  })
  
  output$map <- renderLeaflet({ 
    
    leaflet(points()) %>%
      addTiles() %>%
      addMarkers(lng= ~lon,
                 lat= ~lat,
                 clusterOptions = markerClusterOptions())
    
    })
  
  ####################
  ### METADATA TAB ###
  ####################
  output$metadata <- eventReactive(input$meta, {
    
    meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()
    
    if(input$meta == "Project"){
      
      #meta()$eml$dataset$project$title[[1]]
      t <- meta$eml$dataset$project$abstract[[1]][[1]]
      #meta$eml$dataset$project$funding[[1]]
    }
    
    if(input$meta == "Methods"){
      t <- meta$eml$dataset$methods$sampling$studyExtent$description$para[[1]]
      #meta()$eml$dataset$methods$sampling$samplingDescription$para[[1]]
      #meta()$eml$dataset$methods$qualityControl$description$para[[1]]
      #meta()$eml$dataset$methods$methodStep$description$para[[1]]
    }
    
    if(input$meta == "Geographical coverage"){
      
      t <- meta()$eml$dataset$coverage$geographicCoverage$geographicDescription[[1]]
      #meta()$eml$dataset$coverage$geographicCoverage$boundingCoordinates
    }

    if(input$meta == "Intellectual copyrights"){
        t <- meta$eml$dataset$intellectualRights[[1]][[2]][[1]][[1]]
    }
    
    return(t)
    
    })
  
  
      
    
}
