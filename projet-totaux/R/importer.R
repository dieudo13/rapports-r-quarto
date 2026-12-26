# R/importer.R : de vos totaux Excel au fichier du projet
library(tidyverse)
library(here)

# une vraie date Excel, un nombre de jours, ou un texte 25/08/2014
lire_date <- function(x) {
  if (is.timepoint(x)) return(as_date(x))
  jours <- suppressWarnings(as.numeric(x))
  coalesce(as_date(jours, origin = "1899-12-30"),
           dmy(as.character(x), quiet = TRUE))
}

readxl::read_excel(here("data", "export.xlsx"),
                   guess_max = 1048576) |>
  transmute(
    # à gauche nos noms, à droite les vôtres
    semaine = lire_date(`Semaine du`),   # premier jour de la semaine
    hopital = `Formation sanitaire`,
    cas     = as.integer(Cas),
    deces   = as.integer(Décès)
  ) |>
  write_csv(here("data", "surveillance.csv"), na = "")
