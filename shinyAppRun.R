source("/home/rstudio/app/dependancies.R")
source("/home/rstudio/app/global.R")
source("/home/rstudio/app/custom_theme.R")
source("/home/rstudio/app/ui.R")
source("/home/rstudio/app/server.R")

options(shiny.maxRequestSize=30*1024^2)
options(warn = -1)

shiny::runApp('App')