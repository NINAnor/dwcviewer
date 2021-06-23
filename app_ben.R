library(shiny)
library(tidyverse)
library(xml2)
library(leaflet)
library(visdat)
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
        tabName = "summ",
        fileInput(inputId = "ID", 
                  label = "Choose a dataset ID", 
                  accept = ".zip"),
        actionButton(inputId = "run", 
                     label = "Upload zip file")),
      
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
                   label = "SUMMARY", 
                   icon = icon("chart-bar"), 
                   style = "success"),
          bsButton("antimicrobials", 
                   label = "EVENT", 
                   icon = icon("table", class = "spinner-box"), 
                   style = "success"),
          bsButton("diagnostics", 
                   label = "OCCURRENCE", 
                   icon = icon("table", class = "flask-box"), 
                   style = "success"),
          bsButton("outcome", 
                   label = "MAP", 
                   icon = icon("map-marker-alt"), 
                   style = "success"))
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
    
    #dataset = RJSONIO::fromJSON(paste0("http://api.gbif.org/v1/dataset/",
    #                                                       input$ID,
    #                                                       "/endpoint"))
    #endpoint_url <- dataset[[1]]$url 
    #download.file(endpoint_url, destfile="/home/rstudio/app/data/temp.zip", mode="wb")
    #unzip ("/home/rstudio/app/data/temp.zip", exdir = "/home/rstudio/app/data/unzip")
    unzip(input$upload$datapath, list = TRUE)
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
  
  
  output$table <- renderUI({
    div(
      style = "position: relative",
      tabBox(
        id = "box_pat2",
        width = NULL,
        height = 400,
        tabPanel(
          title = "Subspecialties - table",
          htmlOutput("patients_total"),
          withSpinner(
            DT::dataTableOutput("table_pat_all"),
            type = 4,
            color = "#d33724",
            size = 0.7
          )
        ),
        tabPanel(
          title = "Patient age",
          div(
            style = "position: absolute; left: 0.5em; bottom: 0.5em;",
            dropdown(
              radioGroupButtons(
                inputId = "box_pat1.1",
                label = "Select group", 
                choiceNames = c("All", "Gender"),
                choiceValues = c("all", "gender"), 
                selected = "all", 
                direction = "vertical"
              ),
              size = "xs",
              icon = icon("gear", class = "opt"), 
              up = TRUE
            )
          ),
          div(
            style = "position: absolute; left: 4em; bottom: 0.5em;",
            dropdown(
              downloadButton(outputId = "down_age_select", label = "Download plot"),
              size = "xs",
              icon = icon("download", class = "opt"), 
              up = TRUE
            )
          ),
          withSpinner(
            plotOutput("plot_age_select", height = 300),
            type = 4,
            color = "#d33724",
            size = 0.7
          )
        )
      )
    )
  })

  
}

# Run the application 
shinyApp(ui = ui, server = server)
?renderPlot
