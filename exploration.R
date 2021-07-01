event <- read.csv("/home/rstudio/app/data/unzip/event.txt", sep="\t", encoding = "UTF-8") %>% select(-id)
occ <- read.csv("/home/rstudio/app/data/unzip/occurrence.txt", sep="\t", encoding = "UTF-8") %>% select(-id) 
meta <- read_xml("/home/rstudio/app/data/unzip/eml.xml") %>% as_list()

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

a <- occ %>% 
  mutate(date = as.Date(.$modified)) %>% 
  mutate(years = format(date, format = "%Y"))

a_taxon <- a %>% filter(occ["genus"] == "Lagopus") 

a_taxon_years_f1 <- a_taxon %>% filter(a_taxon["years"] <= 2020)
a_taxon_years_f1f2 <- a_taxon_years_f1 %>% filter(a_taxon_years_f1 >= 2020)
