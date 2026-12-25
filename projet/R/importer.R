# R/importer.R : de votre export Excel au fichier du projet
library(tidyverse)
library(here)

# une vraie date Excel, ou un texte comme 25/08/2014 (1)
lire_date <- function(x) {
  if (is.character(x)) dmy(x) else as_date(x)
}

readxl::read_excel(here("data", "export.xlsx")) |>     # (2)
  transmute(                                           # (3)
    # à gauche nos noms, à droite les vôtres
    id_cas     = as.character(`N° de fiche`),          # (4)
    date_debut = lire_date(`Début des signes`),        # (5)
    date_hospitalisation = lire_date(`Date d'admission`),
    date_issue = lire_date(`Date de sortie`),
    # traduire vos codes
    issue = case_when(Sortie == "D" ~ "Décès",         # (6)
                      Sortie == "G" ~ "Guérison"),
    sexe  = case_when(Sexe == "Féminin"  ~ "F",
                      Sexe == "Masculin" ~ "M"),
    age   = as.numeric(Age),                           # (7)
    # réunir deux écritures du même nom (8)
    hopital = case_when(
      `Formation sanitaire` == "Connaugt" ~ "Connaught Hospital",
      .default = `Formation sanitaire`),
    lon = Longitude, lat = Latitude
  ) |>
  write_csv(here("data", "surveillance.csv"), na = "")  # (9)
