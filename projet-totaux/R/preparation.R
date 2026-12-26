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

# --- 4. Lire puis préparer les totaux -------------------------
# une ligne par semaine et par hôpital : semaine, hopital, cas, deces
donnees <- read_csv(here("data", "surveillance.csv"),
                    show_col_types = FALSE) |>
  # garder les semaines terminées avant la date du rapport
  filter(semaine < debut_en_cours) |>
  # des nombres entiers, sans décimale dans les tableaux
  mutate(cas = as.integer(cas), deces = as.integer(deces))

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
