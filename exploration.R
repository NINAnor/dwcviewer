library(tidyverse)

########################
# Get some of the data #
########################

BASE=file.path(getwd(), "/app/")

# ptarmigan survey
event <- read.csv(file.path(BASE, "/data/event.txt"), sep="\t", encoding = "UTF-8")
occurrence <- read.csv(file.path(BASE, "/data/occurrence.txt"), sep="\t", encoding = "UTF-8")

# insect data
occurrence_insects <- read.csv(file.path(BASE, "other_data/occurrence_insects.txt"), sep="\t", encoding = "UTF-8")

# beetles data
occurrence_beetles <- read.csv("/home/rstudio/app/other_data/occurrence_waterbeetles.txt", sep="\t", encoding = "UTF-8")

##########################################################
# Pre-defined the dataset so we can map the similarities #
##########################################################
cols_events <- c("id", "type","modified","ownerInstitutionCode","dynamicProperties", "eventID","parentEventID","samplingProtocol","sampleSizeValue","sampleSizeUnit",               
"eventDate", "eventTime","eventRemarks","locationID","country","countryCode","stateProvince","municipality","locality","verbatimLocality",             
"locationRemarks","decimalLatitude","decimalLongitude","geodeticDatum","coordinateUncertaintyInMeters","footprintWKT","footprintSRS")  

class_cols_events <- c("character","character","character","character","character","character","character","character","integer","character",
                       "character","character","character","character","character","character","character","character","character","character","character","numeric",
                       "numeric","character","integer","character","character") # Get the class with sapply(event, class) 

cols_occurrence <- c("id", "modified", "basisOfRecord","occurrenceID","individualCount", "sex","lifeStage", "eventID", "taxonID",        
    "scientificName", "kingdom","phylum",  "class","order", "family", "genus", "specificEpithet")

class_cols_occurrence <- c("character", "character", "character", "character", "integer", "character", "character", "character", "character", "character",
"character", "character", "character", "character", "character", "character", "character")

# Initiate the DF 
df_events <- data.frame(matrix(nrow = 0, ncol = length(cols_events)))
colnames(df_events) <- cols_events

for (i in 1:length(colnames(df_events))){
  class(df_events[,i]) <- class_cols_events[i]
}


BASE="/home/rstudio/app/data/"
event <- read.csv(file.path(BASE, "event.txt"), sep="\t", encoding = "UTF-8")
a <- initiate_event_df() 
a <- a %>% select("id", "type")
b <- full_join(a, event) %>% select(c(colnames(a)))



meta <- read_xml("/home/rstudio/app/data/eml.xml")
meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates[[1]]


file.