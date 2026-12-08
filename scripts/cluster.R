library(dplyr)
library(ggplot2)
library(scales)
library(readr)
library(tidyr)
library(stringr)
library(forcats)
library(knitr)

evs <- read.csv("evs.csv")

evs_cluster <- evs |> mutate(BEV  = as.integer(str_detect(Electric.Vehicle.Type, "BEV")),
                             name = str_c(str_to_title(Make), " ", str_to_title(Model)))


known <- evs_cluster %>% filter(Electric.Range > 0)

models <- evs_cluster %>%
  group_by(name) %>%
  summarize(n = n(), year = mean(Model.Year), bev = mean(BEV)) %>%
  left_join(known %>% group_by(name) %>% summarize(range = mean(Electric.Range), n_rng = n()),
            by = "name") %>%
  filter(n >= 200, n_rng >= 50) %>%     
  mutate(log_n = log10(n))

feats <- c("year", "range", "bev", "log_n")
X <- scale(models[, feats])

set.seed(0)
km <- kmeans(X, centers = 4, nstart = 100)
models$cluster <- km$cluster

prof <- models %>% group_by(cluster) %>%
  summarize(vehicles = sum(n), year = mean(year), bev = mean(bev))

older_c <- prof$cluster[which.min(prof$year)]                       
rest    <- prof %>% filter(cluster != older_c)
phev_c  <- rest$cluster[which.min(rest$bev)]                        
bevs    <- rest %>% filter(cluster != phev_c)
high_c  <- bevs$cluster[which.max(bevs$vehicles)]                  
low_c   <- bevs$cluster[which.min(bevs$vehicles)]                

cl_names <- c("High-volume BEVs (Tesla, Leaf, Bolt)",
              "Lower-volume BEVs (Kona, Polestar 2, Taycan)",
              "PHEVs (Toyota, Jeep, BMW, Volvo)",
              "Older / early EVs (Volt, i3, Prius)")
lookup <- setNames(cl_names, c(high_c, low_c, phev_c, older_c))
models$cl <- factor(lookup[as.character(models$cluster)], levels = cl_names)

pc <- prcomp(X)
if (pc$rotation["bev", 1] < 0) pc$x[, 1] <- -pc$x[, 1]   # PCA sign is arbitrary; BEV-heavy on the right
ve <- summary(pc)$importance[2, 1:2]

pts <- as_tibble(pc$x[, 1:2]) %>% mutate(cl = models$cl)

p <- ggplot(pts, aes(PC1, PC2, color = cl)) +
  geom_point(size = 2.2, alpha = 0.9) +
  labs(title = "EV model clusters in PCA space",
       x = sprintf("PC1 (%.0f%%)", ve[1] * 100),
       y = sprintf("PC2 (%.0f%%)", ve[2] * 100),
       color = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(hjust = 0.5),
        legend.position = "right")

ggsave("output/cluster.png", p)