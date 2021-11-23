
####################
# PLOT INTERACTIVE #
####################

plot_interactive <- function(df, xcol, x_lab){
  
  p <- ggplot(data=df, aes_string(x = xcol, y = "n")) + 
    geom_col(data = df, fill='darkgrey') +
    geom_col(data = df[which.max(df[["n"]]),], fill = '#FFA500') +
    theme_classic() +
    theme(axis.text.x = element_text(angle = 45, vjust = 0.5, hjust=1)) +
    xlab(x_lab) +
    ylab("Number of occurrences")
}

#####################
# PLOT MISSING DATA #
#####################

plot_missing_data <- function(df, y_lab){
  
  na_cols <- data.frame(n_na = sapply(df, function(x) sum(is.na(x)))) %>% 
    mutate(names = rownames(.)) %>% 
    mutate(prop = n_na / nrow(df)) %>% 
    mutate(max = 1)
  
  p <- ggplot(na_cols, aes(x = names)) +
    geom_bar(stat = "identity", aes(y=max), fill="#FBEAEB") +
    geom_bar(stat = "identity", aes(y=prop), fill="#2F3C7E") +
    coord_flip() +
    xlab(" ") + 
    ylab(y_lab) + 
    theme_classic()
  return(p)
}

####################
# PREPARE THE DATA #
####################

df_time <- function(data, var){
  
  df <- data.frame(date = as.Date(data$date)) %>% 
  mutate(value = 1) %>%
  complete(date = seq.Date(from=min(date), to=max(date), by="month", fill = list(value=0))) %>% 
  complete(date = seq.Date(from=min(date), to=max(date), by="day", fill = list(value=0))) %>% 
  mutate(years = as.numeric(format(date, format = "%Y"))) %>% 
  mutate(days= weekdays(date)) %>% 
  mutate(months = months(date))

  if( var == "days" ){
  
  to_plot <- df %>% group_by(days) %>% summarise(n = sum(value, na.rm = TRUE)) 
  to_plot[to_plot== 0] <- NA
  to_plot$days <- factor(to_plot$days, 
                         levels= c("Sunday", "Monday", 
                                   "Tuesday", "Wednesday", 
                                   "Thursday", "Friday", "Saturday"))
  
  }

  if( var == "months"){
    
    to_plot <- df %>% group_by(months) %>% summarise(n = sum(value, na.rm = TRUE)) 
    to_plot[to_plot== 0] <- NA
    to_plot$months <- factor(to_plot$months, levels = month.name)
    
  }
  
  return(to_plot)
}

########################
# Initiate an event DF #
########################

initiate_event_df <- function(){
  
  cols_events <- c("id", "type","modified","ownerInstitutionCode","dynamicProperties", "eventID","parentEventID","samplingProtocol","sampleSizeValue","sampleSizeUnit",               
                   "eventDate", "eventTime","eventRemarks","locationID","country","countryCode","stateProvince","municipality","locality","verbatimLocality",             
                   "locationRemarks","decimalLatitude","decimalLongitude","geodeticDatum","coordinateUncertaintyInMeters","footprintWKT","footprintSRS")  
  
  class_cols_events <- c("character","character","character","character","character","character","character","character","integer","character",
                         "character","character","character","character","character","character","character","character","character","character","character","numeric",
                         "numeric","character","integer","character","character") # Get the class with sapply(event, class) 
  
  # Initiate the DF 
  df_events <- data.frame(matrix(nrow = 0, ncol = length(cols_events)))
  colnames(df_events) <- cols_events
  
  for (i in 1:length(colnames(df_events))){
    class(df_events[,i]) <- class_cols_events[i]
  }
  
  return(df_events)
}

#############################
# Initiate an occurrence DF #
#############################

initiate_occ_df <- function(){
  
  cols_occurrence <- c("id", "modified", "basisOfRecord","occurrenceID","individualCount", "sex","lifeStage", "eventID", "taxonID",        
                       "scientificName", "kingdom","phylum",  "class","order", "family", "genus", "specificEpithet")
  
  class_cols_occurrence <- c("character", "character", "character", "character", "integer", "character", "character", "character", "character", "character",
                             "character", "character", "character", "character", "character", "character", "character")
  
  # Initiate the DF 
  df_occurrence <- data.frame(matrix(nrow = 0, ncol = length(cols_occurrence)))
  colnames(df_occurrence) <- cols_occurrence
  
  for (i in 1:length(colnames(df_occurrence))){
    class(df_occurrence[,i]) <- class_cols_occurrence[i]
  }
  
  return(df_occurrence)
}

