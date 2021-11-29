library(tidyverse)

########################
# Get some of the data #
########################

BASE="/home/rstudio/app/"

# ptarmigan survey
event <- read.csv(file.path(BASE, "/data/event.txt"), sep="\t", encoding = "UTF-8")
occurrence_tetra <- read.csv(file.path(BASE, "other_data/occurrence_tetra.txt"), sep="\t", encoding = "UTF-8")
event_tetra <- read.csv(file.path(BASE, "other_data/event_tetra.txt"), sep="\t", encoding = "UTF-8")

# beetles data
occurrence_beetles <- read.csv("/home/rstudio/app/other_data/occurrence_waterbeetles.txt", sep="\t", encoding = "UTF-8")



meta <- read_xml("/home/rstudio/app/data/eml.xml")
meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates[[1]]

# insect data
occurrence_insects <- read.csv(file.path(BASE, "other_data/occurrence_insects.txt"), sep="\t", encoding = "UTF-8")
occurrence_lepi <- read.csv(file.path(BASE, "other_data/occurrence_lepi.txt"), sep="\t", encoding = "UTF-8")
# In sliderInput(): `min`, `max`, and `value` cannot be NULL, NA, or empty.

occurrence_lepi <- occurrence_lepi %>% drop_na(eventDate)



####################################
# Sarab #
install.packages("tmap")

library(tmap)
library(sf)
library(tmaptools)
library(rosm)
library(osmdata)

data <- st_read("/home/rstudio/app/sarab_map.shp")

osm_no <- read_osm(data, ext=1.1)

tmap_mode("view")

tm_shape(data) + 
  tm_dots(col = "lnd_typ", 
          size=0.1, 
          palette=c("yellow", "green", 'grey'),
          labels = c("Forest (insect monitoring)", "Early detection project", "Semi-natural (insect monitoring)" ),
          title = "Type",
          border.lwd = 3,
          border.col="blue") +
tm_shape(offline) +
  tm_dots(col = "Online.",
          size=0.1,
          border.col="red",
          alpha=0,
          border.lwd = 5,
          title = "Status", labels = c("Offline", "Online"))

?tm_dots

offline$Online.[1] <- "Y"

+
tm_shape(offline) + 
  tm_symbols(col = "lnd_typ", 
          size=0.1, 
          palette = 'viridis',
          labels = c("Forest (insect monitoring)", "Early detection project", "Semi-natural (insect monitoring)" ),
          #title = "Type",
          shape = 10)
?tm_dots


unique(occurrence_beetles$stateProvince)
unique(occurrence_beetles$country)
unique(occurrence_beetles$municipality)
unique(occurrence_beetles$locality)


geo_cols <- c("country", "stateProvince", "municipality", "locality")
choice <- geo_cols[geo_cols %in% colnames(occurrence_beetles)]


