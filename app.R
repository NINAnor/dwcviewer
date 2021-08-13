## app.R ##
source("/home/rstudio/app/appScripts/dependancies.R")
source("/home/rstudio/app/appScripts/global.R")
source("/home/rstudio/app/appScripts/custom_theme.R")
source("/home/rstudio/app/appScripts/ui.R")
source("/home/rstudio/app/appScripts/server.R")

options(shiny.maxRequestSize=30*1024^2)
options(warn = -1)

app <- shinyApp(ui = ui, server = server)
runApp(app, host ="0.0.0.0", port = 8999, launch.browser = FALSE)

# Can test the dataset with:
# 6a948a1c-7e23-4d99-b1c1-ec578d0d3159

