# R/preparation.R : lire et préparer les données du rapport

# --- 1. Charger les packages, le style et les fonctions -------
library(tidyverse)   # préparer et dessiner les données
library(here)        # retrouver les fichiers du projet
source(here("R", "styles.R"))                          # (1)
source(here("R", "fonctions.R"))

# --- 2. Lire les réglages et les paramètres -------------------
reglages <- yaml::read_yaml(here("parametres.yml"))    # (2)

# hors d'un rendu, dans la console : valeurs par défaut
if (!exists("params")) {                               # (3)
  params <- list(hopital = "Tous les hôpitaux",
                 date_rapport = "")
}

# --- 3. Fixer les dates ---------------------------------------
date_rapport <- date_du_rapport(params$date_rapport,   # (4)
                                reglages$date_simulee)
periode        <- semaine_couverte(date_rapport,       # (5)
                                   reglages$debut_semaine)
debut_en_cours <- periode$limite
derniere_sem   <- periode$debut

# --- 4. Lire puis préparer les données ------------------------
donnees <- read_csv(here("data", "surveillance.csv")) |>  # (6)
  # garder les cas débutés avant la semaine en cours
  filter(date_debut < debut_en_cours) |>
  mutate(
    # effacer les issues survenues après cette date
    issue   = if_else(date_issue < debut_en_cours, issue, NA),
    # traduire "other", puis nommer les hôpitaux manquants
    hopital = if_else(hopital == "other", "Autre", hopital),
    hopital = replace_na(hopital, "Non renseigné"),
    # premier jour de la semaine de début des symptômes
    semaine = floor_date(date_debut, "week",
                         week_start = periode$numero),
    # ranger les âges en six classes
    classe_age = cut(as.numeric(age), c(0, 5, 15, 30, 45, 60, Inf),
                     right = FALSE,
                     labels = c("0-4", "5-14", "15-29",
                                "30-44", "45-59", "60+"))
  )

# --- 5. Garder l'hôpital demandé ------------------------------
if (params$hopital != "Tous les hôpitaux") {           # (7)
  # nom inconnu : s'arrêter avec un message clair
  if (!params$hopital %in% donnees$hopital) {          # (8)
    stop("Hôpital inconnu, ou sans cas avant cette date : ",
         params$hopital)
  }
  donnees <- filter(donnees, hopital == params$hopital)  # (9)
}

# --- 6. Isoler les cas de la semaine décrite ------------------
sem_courante <- filter(donnees, semaine == derniere_sem)
