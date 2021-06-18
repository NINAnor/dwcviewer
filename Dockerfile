# Use the rocker image as a base image
FROM rocker/rstudio:4.0.5

# Install system packages
RUN apt-get update -qq && apt-get -y --no-install-recommends install \
  libxml2-dev \
  libcairo2-dev \
  libsqlite-dev \
  libmariadbd-dev \
  libmariadbclient-dev \
  libpq-dev \
  libssh2-1-dev \
  unixodbc-dev \
  libsasl2-dev \
  && install2.r --error \
    --deps TRUE \
    tidyverse \
    dplyr \
    devtools \
    formatR \
    remotes \
    selectr \
    caTools \
    BiocManager \
    shiny \ 
    xml2 \
    DT \
    shinydashboard \
    rintrojs


# Install the R packages
#RUN R -e "install.packages('tidyverse',dependencies=TRUE, repos='http://cran.rstudio.com/')"
#RUN R -e "install.packages('shiny',dependencies=TRUE, repos='http://cran.rstudio.com/')"
#RUN R -e "install.packages('plotly',dependencies=TRUE, repos='http://cran.rstudio.com/')"
#RUN R -e "install.packages('xml2',dependencies=TRUE, repos='http://cran.rstudio.com/')"
#RUN R -e "install.packages('leaflet',dependencies=TRUE, repos='http://cran.rstudio.com/')"
#RUN R -e "install.packages('DT',dependencies=TRUE, repos='http://cran.rstudio.com/')"
