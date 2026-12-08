library(dplyr)
library(ggplot2)
library(scales)
library(readr)
library(tidyr)
library(stringr)
library(forcats)
library(knitr)

evs <- read.csv("evs.csv")

N<- 15 #only top 15

#filter
evs_known <- evs |>
  filter(Electric.Range !=0)

eligible <- evs_known |> count(Make) |> filter(n>=300) |> pull(Make)

make_stats <- evs %>%
  filter(Make %in% eligible) %>%
  group_by(Make) %>% summarize(n = n()) %>%
  left_join(evs_known %>% group_by(Make) %>% summarize(avg_range = mean(Electric.Range)),
            by = "Make") %>%
  mutate(make = ifelse(Make == "BMW", "BMW", str_to_title(Make)))

by_popularity <- make_stats %>% arrange(desc(n)) %>% mutate(rank = row_number()) %>%
  filter(rank <= N) %>%
  transmute(make, side = "popularity", rank, label = sprintf("%s (%s)", make, comma(n)))

by_range <- make_stats %>% arrange(desc(avg_range)) %>% mutate(rank = row_number()) %>%
  filter(rank <= N) %>%
  transmute(make, side = "range", rank, label = sprintf("%s (%.0f mi)", make, avg_range))
ranked <- bind_rows(by_popularity, by_range)

make_order <- ranked %>% group_by(make) %>% summarize(mr = mean(rank)) %>%
  arrange(mr) %>% `[[`("make")
ranked$make <- factor(ranked$make, make_order)


side_to_x <- function(s){
  x <- c("range" = 1, "popularity" = -1)
  x[s]
}

# Connect the same make on each side; missing from one side -> rank N + 1
pop <- ranked %>% filter(side == "popularity") %>% select(make, pop_rank = rank)
rng <- ranked %>% filter(side == "range")      %>% select(make, range_rank = rank)
line_data <- rbind(pop %>% left_join(rng, by = "make"),
                   pop %>% right_join(rng, by = "make")) %>%
  distinct() %>%
  mutate(pop_rank   = replace_na(pop_rank,   N + 1),
         range_rank = replace_na(range_rank, N + 1))

rank_range_plot <- ggplot(ranked) +
  geom_rect(aes(xmin = side_to_x(side) - 0.5,
                xmax = side_to_x(side) + 0.5,
                ymin = rank - 0.45,
                ymax = rank + 0.45,
                fill = make),
            show.legend = FALSE) +
  geom_text(aes(x = side_to_x(side),
                y = rank,
                label = label)) +
  geom_segment(data = line_data, aes(x = -0.5, xend = 0.5,
                                     y = pop_rank,
                                     yend = range_rank,
                                     color = make),
               show.legend = FALSE) +
  ylim(0, N + 1) +
  scale_y_reverse(breaks = 1:N) +
  scale_x_continuous(breaks = c(-1, 1),
                     labels = c("Number registered", "Average electric range")) +
  labs(x = "Measure", y = "Rank",
       title = "Are popular EV makes also the longest-range makes?") +
  theme_classic()

ggsave("output/pop_vs_range.png", rank_range_plot)