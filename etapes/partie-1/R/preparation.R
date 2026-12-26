# R/preparation.R : lire et préparer les données du rapport

# --- 1. Charger les packages ----------------------------------
library(tidyverse)   # préparer et dessiner les données (1)
library(here)        # retrouver les fichiers du projet

# --- 2. Fixer les dates ---------------------------------------
date_rapport <- as.Date("2014-09-01")   # le jour du rapport (2)

# lundi de la semaine en cours, puis lundi de la semaine décrite
debut_en_cours <- floor_date(date_rapport, "week", week_start = 1)  # (3)
derniere_sem   <- debut_en_cours - 7

# --- 3. Lire puis préparer les données ------------------------
donnees <- read_csv(here("data", "surveillance.csv")) |>  # (4)
  # garder les cas débutés avant la semaine en cours
  filter(date_debut < debut_en_cours) |>               # (5)
  mutate(
    # effacer les issues survenues après cette date
    issue   = if_else(date_issue < debut_en_cours, issue, NA),  # (6)
    # traduire "other", puis nommer les hôpitaux manquants
    hopital = if_else(hopital == "other", "Autre", hopital),  # (7)
    hopital = replace_na(hopital, "Non renseigné"),
    # lundi de la semaine de début des symptômes
    semaine = floor_date(date_debut, "week", week_start = 1),  # (8)
    # ranger les âges en six classes
    classe_age = cut(age, c(0, 5, 15, 30, 45, 60, Inf),  # (9)
                     right = FALSE,
                     labels = c("0-4", "5-14", "15-29",
                                "30-44", "45-59", "60+"))
  )

# --- 4. Isoler les cas de la semaine décrite ------------------
sem_courante <- filter(donnees, semaine == derniere_sem)  # (10)

# --- 5. Charger le style de publication -----------------------
source(here("R", "styles.R"))
