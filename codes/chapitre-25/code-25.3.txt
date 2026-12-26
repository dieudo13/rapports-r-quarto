# R/importer.R : de votre export Excel au fichier du projet
library(tidyverse)
library(here)

# une vraie date Excel, ou un texte comme 25/08/2014 (1)
lire_date <- function(x) {
  if (is.timepoint(x)) return(as_date(x))
  # nombre ou texte : Excel compte les jours depuis fin 1899 (2)
  jours <- suppressWarnings(as.numeric(x))
  coalesce(as_date(jours, origin = "1899-12-30"),
           dmy(as.character(x), quiet = TRUE))
}

readxl::read_excel(here("data", "export.xlsx"),        # (3)
                   guess_max = 1048576) |>
  transmute(                                           # (4)
    # à gauche nos noms, à droite les vôtres
    id_cas     = as.character(`N° de fiche`),          # (5)
    date_debut = lire_date(`Début des signes`),        # (6)
    date_hospitalisation = lire_date(`Date d'admission`),
    date_issue = lire_date(`Date de sortie`),
    # traduire vos codes
    issue = case_when(Sortie == "D" ~ "Décès",         # (7)
                      Sortie == "G" ~ "Guérison",
                      .default = Sortie),              # (8)
    sexe  = case_when(Sexe == "Féminin"  ~ "F",
                      Sexe == "Masculin" ~ "M",
                      .default = Sexe),
    age   = as.numeric(Age),                           # (9)
    # réunir deux écritures du même nom (10)
    hopital = case_when(
      `Formation sanitaire` == "Connaugt" ~ "Connaught Hospital",
      .default = `Formation sanitaire`),
    lon = Longitude, lat = Latitude
  ) |>
  write_csv(here("data", "surveillance.csv"), na = "")  # (11)
