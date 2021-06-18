library(shiny)
library(tidyverse)
library(xml2)
library(leaflet)
library(visdat)
library(DT)
library(shinydashboard)

id = c("b49a2978-0e30-4748-a99f-9301d17ae119", 
       "6a948a1c-7e23-4d99-b1c1-ec578d0d3159",
       "c47f13c1-7427-45a0-9f12-237aad351040")

ui <- dashboardPage(
  
  skin = "black",
  title = "DwCview",
  
  # HEADER -----------
  
  dashboardHeader(title = "DwC Viewer",
                  
                  tags$li(
                    a(
                      strong("ABOUT DwCviewer"),
                      height = 40,
                      href = "https://gitlab.com/bencretois/dwcaviewer",
                      title = "",
                      target = "_blank"
                    ),
                    class = "dropdown"
                  )
  ),
  
  # SIDEBAR ----------
  
  dashboardSidebar(
    sidebarMenu(
      menuItem(
        textInput(inputId = "ID", 
                  label = "Choose a dataset ID", ""),
        actionButton(inputId = "run", 
                     label = "Load dataset")),
      
      menuItem("Event table", 
               tabName = "event", 
               icon = icon("th"))
    )
  ),
  
  # BODY ---------
  
  dashboardBody(
    
    tabItems(
      # Second tab content
      tabItem(tabName = "event",
              h2("Displaying the event table"),
              fluidPage(
                DTOutput('table')
              )
      )
    )
  )
)  
  
  
  
  
server <- function(input, output){
  
  # Load the data given the ID of the dataset
  table_reactive = eventReactive(input$run, {
    
    dataset = RJSONIO::fromJSON(paste0("http://api.gbif.org/v1/dataset/",
                                                           input$ID,
                                                           "/endpoint"))
    endpoint_url <- dataset[[1]]$url 
    download.file(endpoint_url, destfile="/home/rstudio/app/data/temp.zip", mode="wb")
    unzip ("/home/rstudio/app/data/temp.zip", exdir = "/home/rstudio/app/data/unzip")
    
    event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
    occurrence <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
    meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()
    
    out <- list(event, occurrence, meta)
    return(out)
    })
  
  output$table = renderDataTable(as.data.frame(table_reactive()[1]))

  
}

# Run the application 
shinyApp(ui = ui, server = server)
