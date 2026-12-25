# R/rejouer.R : huit lundis de suite, comme en vrai
source(here::here("R", "lancer.R"))
lundis <- seq(as.Date("2014-08-04"), by = "week",
              length.out = 8)
walk(lundis, lancer)
