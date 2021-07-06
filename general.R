# FLUID DESIGN FUNCTION ---------------------------------------------------

plot_interactive <- function(df, xcol, x_lab){
  
  p <- ggplot(data=df, aes_string(x = xcol, y = "n")) + 
    geom_col(data = df, fill='darkgrey') +
    geom_col(data = df[which.max(df[["n"]]),], fill = '#FFA500') +
    theme_classic() +
    theme(axis.text.x = element_text(angle = 45, vjust = 0.5, hjust=1)) +
    xlab(x_lab) +
    ylab("Number of occurrences")
  
}

####################
# PREPARE THE DATA #
####################

df_time <- function(data, var){
  
  df <- data.frame(date = as.Date(data$modified)) %>% 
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




