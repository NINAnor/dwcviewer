# Use the rocker image as a base image
FROM rocker/rstudio:4.0.5

# Install system packages
RUN \
    apt-get update && \
    apt-get install -qq libxml2


# Install the R packages
RUN R -e "install.packages('tidyverse',dependencies=TRUE, repos='http://cran.rstudio.com/')"
RUN R -e "install.packages('shiny',dependencies=TRUE, repos='http://cran.rstudio.com/')"
RUN R -e "install.packages('plotly',dependencies=TRUE, repos='http://cran.rstudio.com/')"
RUN R -e "install.packages('xml2',dependencies=TRUE, repos='http://cran.rstudio.com/')"
RUN R -e "install.packages('leaflet',dependencies=TRUE, repos='http://cran.rstudio.com/')"
RUN R -e "install.packages('DT',dependencies=TRUE, repos='http://cran.rstudio.com/')"
