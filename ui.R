## ui.R ##
header <- dashboardHeader(title = span(img(src = "ln.svg", height = 35), "DwCviewer"),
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
    menuItem("Upload", tabName = "loaddata", icon = icon('download'),
             fileInput(inputId = "upload",label = "Choose a dataset to upload",accept = ".zip"),
             actionButton(inputId = "run",label = "Upload zip file")),
    
    menuItem("Statistics", tabName = "stats", icon = icon("chart-bar"),
             menuSubItem("Summary statistics",icon = icon("folder-open"), tabName = "other"),
             menuSubItem("Observations through time",icon = icon("stopwatch"), tabName = "time")
             ),
    
    menuItem("Tables", tabName = "tables", icon = icon("th"),
             menuSubItem("Raw occurrence table", tabName = "occ", icon = icon("th")),
             menuSubItem("Raw event table", tabName = "event", icon = icon("th"))
             ),
    
    menuItem("Map", tabName = "map", icon = icon("map-pin")),
    
    menuItem("Metadata", tabName = "meta", icon = icon("align-justify")),
    

    selectInput("taxon","Select a taxonomic level:",
                         choices = c("Class"= "class",
                                     "Order" = "order",
                                     "Family" = "family",
                                     "Genus" = "genus")),
    uiOutput("subtaxon"),
    uiOutput("years")
             
    
  )
)

body <- dashboardBody(
  
  customTheme,
  
  tabItems(
    tabItem(tabName = "loaddata",
            h2("Dashboard tab content")
    ),
    
    tabItem(tabName = "time",
            h2("Observations through time"),
            fluidRow(
              box(plotlyOutput('months'), width = 10),
              box(plotlyOutput('days'), width = 10)
            )
    ),
    
    tabItem(tabName = "other",
            h2("Summary statistics"),
            fluidRow(
              box(plotlyOutput('sex')),
              box(plotlyOutput('lifestage')),
              box(plotlyOutput('taxon_plot')),
              box(plotlyOutput('observation'))
            )
    ),
    tabItem(tabName = "event",
            h2("Raw event table"),
            fluidPage(
              DTOutput('table_event'))
    ),
    
    tabItem(tabName = "occ",
            h2("Raw occurrence table"),
            fluidPage(
              DTOutput('table_occ'))
    ),
    
    tabItem(tabName = "map",
            h2("Geographical distribution of observations"),
            fluidPage(
              uiOutput("slider"),
              leafletOutput("map", width = "90%", height = "700"))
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

