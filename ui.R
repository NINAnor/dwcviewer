ui <- fluidPage(
  
  # Application title
  titlePanel("Darwin Core Archive Viewer"),
  
  sidebarLayout(
    
    sidebarPanel(
      textInput("ID", "Choose a dataset ID", ""),
      actionButton("run", "Load dataset"),
    ),
    
    mainPanel(
      DTOutput('table')
    )
  )
)