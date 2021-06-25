library(shiny)
library(tidyverse)
library(xml2)
library(leaflet)
library(DT)
library(shinydashboard)
library(rintrojs)
library(shinyBS)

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
        tabName = "Upload",
        fileInput(inputId = "upload", 
                  label = "Choose a dataset to upload", 
                  accept = ".zip"),
        actionButton(inputId = "run", 
                     label = "Upload zip file")),
      
      menuItem(
        "Event table", 
        tabName = "event", 
        icon = icon("th"))
    )
  ),
  
  # BODY ---------
  
  dashboardBody(
    
    tabItems(
      tabName="Upload",
      fluidRow(
        box(plotOutput('sex')),
        box(plotOutput('lifestage')),
        box(plotOutput('genus')),
        ),
    ),
    
    tabItem(
      tabName="event",
      fluidPage(
        DTOutput('table')
      ),
    )
      
  )
)  
  
  
  
  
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
  
  output$table = renderDataTable(as.data.frame(table_reactive()[1]))
  
  output$sex <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=sex)) +
    geom_bar()})
  
  output$lifestage <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=lifeStage)) +
      geom_bar()})
  
  output$genus <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=genus)) +
      geom_bar()})
  
  # use action buttons as tab selectors
  update_all <- function(x) {
    updateSelectInput(session, "tab",
                      choices = c("", "Patients", "Antimicrobial consumption", "Diagnostics", "Outcome"),
                      label = "",
                      selected = x
    )
  }
  
  
  # DYNAMIC RENDER RULES ----------------------------------------------------
  
  observeEvent("", {
    show("patients_panel")
    hide("antimicrobials_panel")
    hide("diagnostics_panel")
    hide("outcome_panel")
  }, once = TRUE)
  
  observeEvent(input$patients, {
    show("patients_panel")
    hide("diagnostics_panel")
    hide("antimicrobials_panel")
    hide("outcome_panel")
  })
  
  

  
}

# Run the application 
options(shiny.maxRequestSize=30*1024^2)
shinyApp(ui = ui, server = server)

