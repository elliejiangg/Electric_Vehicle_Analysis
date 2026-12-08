library(dplyr)
library(ggplot2)
library(scales)
library(readr)
library(tidyr)
library(stringr)
library(forcats)
library(knitr)

evs <- read.csv("evs.csv") |>
  na.omit()


evs_sum <- evs|>
  select(City, Model.Year, Make, Model, Electric.Vehicle.Type, Electric.Range)

glimpse <- head(evs_sum,10) 

write.csv(glimpse, "output/glimpse.csv", row.names = FALSE)
