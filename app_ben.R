## app.R ##

library(shiny)
library(tidyverse)
library(xml2)
library(leaflet)
library(DT)
library(shinydashboard)
library(rintrojs)
library(shinyBS)

source("/home/rstudio/app/general.R")

# Run the application 
options(shiny.maxRequestSize=30*1024^2)
shinyApp(ui = ui, server = server)
