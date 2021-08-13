# Use the rocker image as a base image
FROM rocker/geospatial

RUN apt-get update -qq && \
    apt-get install -qq libxt-dev r-cran-cairo

RUN install2.r --error \
    --deps TRUE \
    shiny \ 
    shinydashboard \
    shinyBS \
    xml2 \
    DT \
    leaflet \
    rintrojs \
    plotly \
    dashboardthemes
    
RUN R -e "devtools::install_github('hadley/emo')"
    
COPY . ./home/rstudio/app/

CMD Rscript ./home/rstudio/app/app.R



