## ui.R ##
# span(img(src = "ln.svg", height = 35),
# HEADER -----------------------------------------------------------------------------------------
header <- shinydashboard::dashboardHeader(title = "DwCviewer",
                          tags$li(
                            a(
                              strong("Gitlab repo"),
                              height = 40,
                              href = "https://gitlab.com/bencretois/dwcaviewer",
                              title = "",
                              target = "_blank"
                            ),
                            class = "dropdown"
                          )
)


# SIDEBAR -----------------------------------------------------------------------------------------
sidebar <- shinydashboard::dashboardSidebar(
  sidebarMenu(
    menuItem("Upload", tabName = "loaddata", icon = icon('download'),
                fileInput(inputId = "upload",
                           label = shiny::HTML("<p><span style='color: white'>Choose a dataset to upload</span></p>"),
                           accept = ".zip"),
                textInput(inputId = "ID", 
                                      label = shiny::HTML("<p><span style='color: white'>Or choose a dataset ID</span></p>", "")),
                actionButton(inputId = "run",
                                        label = "Load dataset")
             ),
    
    menuItem("Statistics", tabName = "stats", icon = icon("chart-bar"),
             menuSubItem("Event statistics",icon = icon("folder-open"), tabName = "event_stats"),
             menuSubItem("Occurrence statistics",icon = icon("folder-open"), tabName = "occ_stats"),
             menuSubItem("Number of events through time",icon = icon("stopwatch"), tabName = "time"),
             menuSubItem("Exploring missing data", icon = icon("question-circle"), tabName = "missing")
             ),
    
    menuItem("Tables", tabName = "tables", icon = icon("th"),
             menuSubItem("Occurrence table", tabName = "occ", icon = icon("th")),
             menuSubItem("Event table", tabName = "event", icon = icon("th"))
             ),
    
    menuItem("Map of events", tabName = "map", icon = icon("map-pin")),
    
    menuItem("Metadata", tabName = "meta", icon = icon("align-justify")),
    

    selectInput("taxon",label= shiny::HTML("<p><span style='color: white'>Select a taxonomic level:</span></p>"),
                         choices = c("Class"= "class",
                                     "Order" = "order",
                                     "Family" = "family",
                                     "Genus" = "genus",
                                     "Species" = "scientificName")),
    uiOutput("subtaxon"),
    uiOutput("years")
  ),
  hr(),
  "App made with", emo::ji("heart"), "by the Living Norway team."
)

# BODY ------------------------------------------------------------------------------------------------
body <- shinydashboard::dashboardBody(
  
  customTheme,
  
  tabItems(
    tabItem(tabName = "loaddata",
            h2("Dashboard tab content")
    ),
    
    tabItem(tabName = "time",
            fluidRow(
              box(plotlyOutput('months'), width = 10),
              box(plotlyOutput('days'), width = 10)
            )
    ),
    
    tabItem(tabName = "event_stats",
            fluidRow(
              box(plotlyOutput("geography_plot"),
                  uiOutput("geography")),
              box(plotlyOutput("uncertainty")),
              box(plotlyOutput("sampling"), width = 12)
            )
            
    ),
    
    tabItem(tabName = "occ_stats",
            fluidRow(
              box(plotlyOutput('sex')),
              box(plotlyOutput('lifestage')),
              box(plotlyOutput('taxon_plot')),
              box(plotlyOutput('observation'))
            )
    ),
    
    tabItem(tabName = "missing",
            h2("Missing data in the dataset:"),
            fluidRow(
              box(plotlyOutput('missingEvent'), width = 10),
              box(plotlyOutput('missingOcc'), width = 10)
                )
            ),
    
    tabItem(tabName = "event",
            fluidRow(
              box(uiOutput("eventCheckbox"), width = 3),
              box(DTOutput('table_event'), width = 9))
    ),
    
    tabItem(tabName = "occ",
            fluidRow(
              box(uiOutput("occCheckbox"), width = 3),
              box(DTOutput('table_occ'), width = 9))
    ),
    
    tabItem(tabName = "map",
            fluidPage(
              uiOutput("slider"),
              leafletOutput("map", width = "90%", height = "700"))
    ),
    
    tabItem(tabName = "meta",
            h3("What would you like to know about this dataset?"),
            fluidPage(
              selectInput("firstselection", 
                          label="Choose an information about the dataset: ",
                          choices = c("Project", "Methods", "Geographical coverage", "Intellectual copyrights")),
              uiOutput("secondselection"),
              textOutput("metadata"),
              tags$head(tags$style("#metadata{color: black;
                                 font-size: 20px;
                                 font-style: normal;
                                 }"))
            ),
            br(),
            br(),
            hr(),
            h3("How to cite this dataset: "),
            textOutput("gbif_citation"),
            br(),
            h3("Contact person:"),
            textOutput("contactInfo"),
            textOutput("contact"),
            br(),
            textOutput("institution"),
            textOutput("address")
        ) 
    )
)

# Put them together into a dashboardPage
ui = shinydashboard::dashboardPage(
  title = "DwCview",
  header,
  sidebar,
  body
)

