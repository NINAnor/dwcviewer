## ui.R ##
header <- dashboardHeader(title = "DwC Viewer",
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
)

sidebar <- dashboardSidebar(
  sidebarMenu(
    menuItem("Upload", tabName = "loaddata",
             fileInput(inputId = "upload",label = "Choose a dataset to upload",accept = ".zip"),
             actionButton(inputId = "run",label = "Upload zip file")),
    
    menuItem("Statistics", tabName = "stats", icon = icon("chart-bar"),
             menuSubItem("Summary statistics",icon = icon("folder-open"), tabName = "other"),
             menuSubItem("Observations through time",icon = icon("stopwatch"), tabName = "time")
             ),
    
    menuItem("Raw event table", tabName = "event", icon = icon("th")),
    
    menuItem("Raw occurrence table", tabName = "occ", icon = icon("th")),
    
    menuItem("Map", tabName = "map", icon = icon("map-pin")),
    
    menuItem("Metadata", tabName = "meta", icon = icon("align-justify"))
    
  )
)

body <- dashboardBody(
  
  customTheme,
  
  tabItems(
    tabItem(tabName = "loaddata",
            h2("Dashboard tab content")
    ),
    
    tabItem(tabName = "time",
            h2("Display some stats"),
            fluidRow(
              box(plotlyOutput('months'), width = 10),
              box(plotlyOutput('days'), width = 10)
            )
    ),
    
    tabItem(tabName = "other",
            h2("Display some stats"),
            fluidRow(
              box(
                selectInput("taxon","Select a taxonomic level:",
                              choices = c("Class"= "class",
                                          "Order" = "order",
                                          "Family" = "family",
                                          "Genus" = "genus")),
                uiOutput("subtaxon"),
                uiOutput("years")
                ),
                              
              box(plotlyOutput('sex')),
              box(plotlyOutput('lifestage')),
              box(plotlyOutput('taxon_plot'))
            )
    ),
    tabItem(tabName = "event",
            h2("Event table"),
            fluidPage(
              DTOutput('table_event'))
    ),
    
    tabItem(tabName = "occ",
            h2("Event table"),
            fluidPage(
              DTOutput('table_occ'))
    ),
    
    tabItem(tabName = "map",
            h2("Map"),
            fluidPage(
              uiOutput("slider"),
              leafletOutput("map", width = "75%", height = "500"))
    ),
    
    tabItem(tabName = "meta",
            h2("Metadata"),
            fluidPage(
              h4("DOI"),
              uiOutput("DOI1"), 
              br(), 
              h4("Citation"),
              uiOutput("gbif_citation")
            )
    )
  )
)

# Put them together into a dashboardPage
ui = dashboardPage(
  title = "DwCview",
  header,
  sidebar,
  body
)

