library(tidyverse)

########################
# Get some of the data #
########################

BASE="/home/rstudio/app/"

# ptarmigan survey
event <- read.csv(file.path(BASE, "/data/event.txt"), sep="\t", encoding = "UTF-8")
occurrence <- read.csv(file.path(BASE, "/data/occurrence.txt"), sep="\t", encoding = "UTF-8")

# beetles data
occurrence_beetles <- read.csv("/home/rstudio/app/other_data/occurrence_waterbeetles.txt", sep="\t", encoding = "UTF-8")



meta <- read_xml("/home/rstudio/app/data/eml.xml")
meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates[[1]]

# insect data
occurrence_insects <- read.csv(file.path(BASE, "other_data/occurrence_insects.txt"), sep="\t", encoding = "UTF-8")
occurrence_lepi <- read.csv(file.path(BASE, "other_data/occurrence_lepi.txt"), sep="\t", encoding = "UTF-8")
# In sliderInput(): `min`, `max`, and `value` cannot be NULL, NA, or empty.

occurrence_lepi <- occurrence_lepi %>% drop_na(eventDate)
