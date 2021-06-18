library(shiny)
library(tidyverse)
library(xml2)
library(leaflet)
library(visdat)
library(DT)
library(shinydashboard)
library(rintrojs)

source("/home/rstudio/app/general.R")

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
                      strong("ABOUT"),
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
        "Dataset loader",
        tabName = "summ",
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
    
    fluidRow(
      column(
        width = 12,
        introBox(
          bsButton("patients", 
                   label = "PATIENTS", 
                   icon = icon("user"), 
                   style = "success"),
          bsButton("antimicrobials", 
                   label = "ANTIMICROBIALS", 
                   icon = icon("spinner", class = "spinner-box"), 
                   style = "success"),
          bsButton("diagnostics", 
                   label = "DIAGNOSTICS", 
                   icon = icon("flask", class = "flask-box"), 
                   style = "success"),
          bsButton("outcome", 
                   label = "OUTCOME", 
                   icon = icon("thumbs-o-up"), 
                   style = "success"),
          data.step = 2, data.intro = intro$text[2])
      )
    ),
    
      fluidRow(
        id= "summ",
        box(plotOutput('sex')),
        box(plotOutput('lifestage')),
        box(plotOutput('genus')),
      ),
      
      fluidPage(
        id = 'event',
        DTOutput('table')
      ),
    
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
  
  output$sex <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=sex)) +
    geom_bar()})
  
  output$lifestage <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=lifeStage)) +
      geom_bar()})
  
  output$genus <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=genus)) +
      geom_bar()})

  
}

# Run the application 
shinyApp(ui = ui, server = server)
