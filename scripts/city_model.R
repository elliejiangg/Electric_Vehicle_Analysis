library(dplyr)
library(ggplot2)
library(scales)
library(readr)
library(tidyr)
library(stringr)
library(forcats)
library(knitr)

evs <- read.csv("evs.csv")

evs_city <- evs |> mutate(
  name = str_c(str_to_title(Make), " ", str_to_title(Model)))

top_cities <- evs_city |> count(City, sort = TRUE) |> slice_head(n = 12) |> pull(City)
top_models <- evs_city |> count(name, sort = TRUE) |> slice_head(n = 10) |> pull(name)

top6_cities_models <- evs_city |>
  filter(City %in% top_cities[1:6], !is.na(name)) |>
  count(City, name) |>
  group_by(City) |>
  slice_max(n, n = 5, with_ties = FALSE) |>
  ungroup()

city_model <- ggplot(top6_cities_models, aes(x = n, y = reorder(name, n))) +
  geom_col(fill = "#1f77b4") +
  facet_wrap(~ City, scales = "free") +
  labs(
    title = "Top 5 EV Models in Each of the 6 Largest Cities",
    x = "Registered Vehicles",
    y = NULL
  ) +
  theme_minimal()+
  theme(axis.text.x = element_text(angle=45, hjust = 1, vjust = 1)) 
ggsave("output/city_model.png", city_model)