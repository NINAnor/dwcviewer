#event <- read.csv("/home/rstudio/app/exple/data1/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)

event_data <- fread("/home/rstudio/app/exple/data1/event.txt", sep="\t", encoding = "UTF-8", 
                    colClasses = unlist(lapply(occ_df, class)))

meta <- read_xml("/home/rstudio/app/exple/data1/eml.xml") %>% as_list()

event_df <- initiate_event_df()
occ_df <- initiate_occ_df()


occurrence_data <- fread("/home/rstudio/app/exple/occ2/occurrence.txt", sep="\t", encoding = "UTF-8", 
                         colClasses = unlist(lapply(occ_df, class))) %>% 
  mutate(eventDate = as.character(ymd(paste(year, month, day, sep = "/")))) %>% 
  mutate(eventID = occurrenceID)

### Create the event table ###
event <- full_join(event_df, occurrence_data) %>% select(c(colnames(event_df)))
# reformat the date
event$date = as.Date(event$eventDate)
event$years = as.numeric(format(event$date, format = "%Y"))
evDate <- event %>% select(eventDate, eventID)

### Create the occurrence table ###
occurrence <- full_join(occ_df, occurrence_data) %>% select(c(colnames(occ_df))) %>% 
  full_join(., evDate, by="eventID") %>% 
  drop_na(occurrenceID)
occurrence$eventDate = as.Date(occurrence$eventDate)
occurrence$years = format(occurrence$eventDate, format = "%Y")



meta["eml"]["dataset"]

input = "order"
df <- occ %>% group_by(occ[input]) %>% summarise(n = n()) 
ggplot(data=df, aes_string(x = input, y = "n")) + 
  geom_col(data = df, fill='darkgrey') +
  geom_col(data = df[which.max(df[["n"]]),], fill = '#FFA500') +
  theme_classic() +
  theme(axis.text.x = element_text(angle = 45, vjust = 0.5, hjust=1)) +
  xlab(" ")


choices <- unique(occ$genus)
append(choices, "All", 0)
?scale_fill_manual
a <- occ %>% 
  mutate(date = as.Date(.$modified)) %>% 
  mutate(years = format(date, format = "%Y"))

a_taxon <- a %>% filter(occ["genus"] == "Lagopus") 

a_taxon_years_f1 <- a_taxon %>% filter(a_taxon["years"] <= 2020)
a_taxon_years_f1f2 <- a_taxon_years_f1 %>% filter(a_taxon_years_f1 >= 2020)



meta["eml"]$additionalMetadata$metadata$gbif$citation[[1]]

df <- data.frame(matrix(unlist(meta), nrow=length(meta), byrow=TRUE))
d <- lapply(meta, as.data.frame)


attr(meta$eml$additionalMetadata$metadata$gbif$citation,"identifier")

meta$eml$additionalMetadata$metadata$gbif$citation[[1]]

################################
# Do a thematic metadata TAB
##############################

meta$eml$additionalMetadata$metadata

# Contact person
name <- meta$eml$dataset$creator$individualName$givenName[[1]]
surname <- meta$eml$dataset$creator$individualName$surName[[1]]
position <- meta$eml$dataset$creator$positionName[[1]]
mail <- meta$eml$dataset$creator$electronicMailAddress[[1]]
phone <- meta$eml$dataset$creator$phone

institution <- meta$eml$dataset$creator$organizationName[[1]]
adress <- meta$eml$dataset$creator$address$deliveryPoint[[1]]
city <- meta$eml$dataset$creator$address$city[[1]]
postalCode<- meta$eml$dataset$creator$address$postalCode[[1]]
country <- meta$eml$dataset$creator$address$country[[1]]


cinfo <- print(paste0(name, surname, '\n', position, '\n', mail, '\n', phone,
             '\n', institution, '\n', adress, '\n', city, '\n', postalCode, " ", country))
cat(cinfo)
strsplit(cinfo, "\n")[[1]]



meta$eml$dataset$title[[1]]

meta$eml$dataset$project$abstract[[1]][[1]]
meta$eml$dataset$project$funding

meta$eml$dataset$intellectualRights[[1]][[2]][[1]][[1]]

meta$eml$dataset$methods$sampling$studyExtent$description$para[[1]]
meta$eml$dataset$methods$sampling$samplingDescription$para[[1]]
meta$eml$dataset$methods$qualityControl$description$para[[1]]
meta$eml$dataset$methods$methodStep$description$para[[1]]

meta$eml$dataset$coverage$geographicCoverage$geographicDescription[[1]]
meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates

meta$eml$dataset$project$title[[1]]
meta$eml$dataset$project$abstract$para[[1]]
meta$eml$dataset$project$funding$para[[1]]

## Add
meta$eml$additionalMetadata$metadata$gbif$citation



evData <- event %>% select(eventDate, eventID)

a <- full_join(occ, evData, by="eventID") %>% 
  drop_na(occurrenceID) %>% 
  mutate(date = as.Date(eventDate)) %>% 
  mutate(years = format(date, format = "%Y"))



df <- data.frame(date = as.Date(event$eventDate)) %>% 
  mutate(value = 1) %>%
  complete(date = seq.Date(from=min(date), to=max(date), by="month", fill = list(value=0))) %>% 
  complete(date = seq.Date(from=min(date), to=max(date), by="day", fill = list(value=0))) %>% 
  mutate(years = as.numeric(format(date, format = "%Y"))) %>% 
  mutate(days= weekdays(date)) %>% 
  mutate(months = months(date))



##############################
# proportion of missing data #
##############################

col_events <- occ %>% select(basisOfRecord, individualCount, sex, lifeStage, kingdom, phylum, classs, order, family, genus)


na_cols <- data.frame(n_na = sapply(col_events, function(x) sum(is.na(x)))) %>% 
  mutate(names = rownames(.)) %>% 
  mutate(prop = n_na / nrow(col_events)) %>% 
  mutate(max = 1)

ggplot(na_cols, aes())


ggplot(na_cols, aes(x = names)) +
  geom_bar(stat = "identity", aes(y=max), fill="#FBEAEB") +
  geom_bar(stat = "identity", aes(y=prop), fill="#2F3C7E") +
  coord_flip() +
  xlab(" ") + 
  ylab(" Proportion of missing values for the event table") + 
  theme_classic()
  
######
library(viridis)
event %>% 
  select(samplingProtocol, sampleSizeValue, sampleSizeUnit) %>% 
  drop_na() %>% 
  ggplot(aes(x = sampleSizeValue, fill=samplingProtocol)) +
  geom_density() +
  xlab("Sample size value") +
  ylab("Propotion") +
  theme_classic() + 
  facet_grid(.~samplingProtocol) +
  scale_fill_viridis(option="D", discrete=TRUE) + 
  theme(legend.position = "none")


#########################
# To parse the metadata #
#########################

test_data <- "/home/rstudio/app/other_data/eml_lepi.xml"

# Works fine
meta <- xml2::read_xml(test_data) %>% as_list()
meta$eml

w <- sprintf("West: %s", meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates$westBoundingCoordinate)
e <- sprintf("East: %s", meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates$eastBoundingCoordinate)
n <- sprintf("North: %s", meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates$northBoundingCoordinate)
s <- sprintf("South: %s", meta$eml$dataset$coverage$geographicCoverage$boundingCoordinates$southBoundingCoordinate)
print(paste(n, w, s, e))
  
