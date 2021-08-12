## app.R ##
source("/home/rstudio/app/dependancies.R")
source("/home/rstudio/app/global.R")
source("/home/rstudio/app/custom_theme.R")
source("/home/rstudio/app/ui.R")
source("/home/rstudio/app/server.R")

# Run the application 
options(shiny.maxRequestSize=30*1024^2)
options(warn = -1)
shinyApp(ui = ui, server = server)

# 6a948a1c-7e23-4d99-b1c1-ec578d0d3159

