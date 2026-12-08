library(dplyr)
library(ggplot2)
library(scales)
library(readr)
library(tidyr)
library(stringr)
library(forcats)
library(knitr)

evs <- read.csv("evs.csv")
evs_year <- evs |>
  filter(Model.Year >= 2011 & Model.Year <= 2026)

vehicle_by_year <- ggplot(
  evs_year,
  aes(
    x = factor(Model.Year),
    fill = Electric.Vehicle.Type
  )
) +
  geom_bar(position = "stack", width = 0.78) +
  scale_fill_manual(
    name = "EV Category",
    labels = c(
      "Battery Electric Vehicle (BEV)" = "BEV",
      "Plug-in Hybrid Electric Vehicle (PHEV)" = "PHEV"
    ),
    values = c(
      "Battery Electric Vehicle (BEV)" = "#1f77b4",
      "Plug-in Hybrid Electric Vehicle (PHEV)" = "red"
    )
  ) +
  scale_color_manual(
    name = "EV Category",
    labels = c(
      "Battery Electric Vehicle (BEV)" = "BEV",
      "Plug-in Hybrid Electric Vehicle (PHEV)" = "PHEV"
    ),
    values = c(
      "Battery Electric Vehicle (BEV)" = "#1f77b4",
      "Plug-in Hybrid Electric Vehicle (PHEV)" = "red"
    )
  ) +
  theme_minimal() +
  labs(
    title = "Registered EVs by model year",
    x = "Model year",
    y = "Vehicles"
  ) +
  theme_classic() +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5, size = 14),
    axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1)
  )

ggsave("output/vehicle_by_year.png", vehicle_by_year)
