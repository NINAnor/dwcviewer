event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
occurrence <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()

meta["eml"]["dataset"]


