# R/00_creer_donnees.R : exécuté une seule fois par l'auteur
library(outbreaks); library(tidyverse)                 # (1)

set.seed(2026)   # même tirage, donc même fichier, à chaque exécution (2)

# 1. Traduire la liste linéaire en français
donnees <- ebola_sim_clean$linelist |>
  as_tibble() |>
  transmute(                                           # (3)
    id_cas               = case_id,
    generation,
    date_infection       = date_of_infection,
    date_debut           = date_of_onset,
    date_hospitalisation = date_of_hospitalisation,
    date_issue           = date_of_outcome,
    issue = case_when(outcome == "Death"   ~ "Décès",  # (4)
                      outcome == "Recover" ~ "Guérison"),
    sexe  = toupper(as.character(gender)),             # (5)
    hopital = as.character(hospital),
    lon, lat
  )

# 2. Simuler l'âge : on tire une classe d'âge, puis un âge
classes <- tibble(                                     # (6)
  min  = c(0,  5, 15, 30, 45, 60),
  max  = c(4, 14, 29, 44, 59, 85),
  prob = c(.10, .15, .28, .25, .14, .08)   # répartition plausible
)
k <- sample(nrow(classes), nrow(donnees), replace = TRUE,  # (7)
            prob = classes$prob)

donnees <- donnees |>
  mutate(age = floor(runif(n(), classes$min[k],        # (8)
                           classes$max[k] + 1)),
         .after = sexe)

# 3. Exporter (UTF-8 avec BOM : accents lisibles dans Excel)
write_excel_csv(donnees, "data/surveillance.csv")      # (9)
