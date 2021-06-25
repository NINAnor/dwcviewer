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
    
    menuItem("stats", tabName = "stats", icon = icon("th")),
    
    menuItem("Event table", tabName = "event", icon = icon("th"))
  )
)

body <- dashboardBody(
  tabItems(
    tabItem(tabName = "loaddata",
            h2("Dashboard tab content")
    ),
    
    tabItem(tabName = "stats",
            h2("Display some stats"),
            fluidRow(
              box(plotOutput('sex')),
              box(plotOutput('lifestage')),
              box(plotOutput('genus'))
            )
    ),
    tabItem(tabName = "event",
            h2("Event table"),
            fluidPage(
              DTOutput('table'))
    )
  )
)

# Put them together into a dashboardPage
ui = dashboardPage(
  skin = "black",
  title = "DwCview",
  header,
  sidebar,
  body
)

