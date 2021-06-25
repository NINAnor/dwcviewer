## server.R ##

server <- function(input, output){
  
  # Load the data given the ID of the dataset
  table_reactive = eventReactive(input$run, {
    
    unzip (input$upload$datapath, exdir = "/home/rstudio/app/data/unzip")
    event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
    occurrence <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
    meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()
    
    out <- list(event, occurrence, meta)
    return(out)
  })
  
  output$table = renderDataTable(as.data.frame(table_reactive()[1]))
  
  output$sex <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=sex)) +
      geom_bar()})
  
  output$lifestage <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=lifeStage)) +
      geom_bar()})
  
  output$genus <- renderPlot({ggplot(data=as.data.frame(table_reactive()[2]), aes(x=genus)) +
      geom_bar()})
  
}