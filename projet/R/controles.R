# R/controles.R : les contrôles avant tout rendu
library(pointblank)

# --- 1. Contrôler le fichier de données -----------------------
controler <- function(d) {
  create_agent(d, label = "Données de surveillance",   # (1)
               lang = "fr") |>
    # les colonnes attendues sont là
    col_exists(c("id_cas", "date_debut",               # (2)
                 "date_hospitalisation", "date_issue",
                 "issue", "age", "sexe", "hopital",
                 "lon", "lat")) |>
    # aucun malade compté deux fois
    rows_distinct(columns = "id_cas") |>               # (3)
    # une date de début plausible, jamais dans le futur
    col_vals_between("date_debut", as.Date("2000-01-01"),  # (4)
                     Sys.Date(), na_pass = TRUE) |>
    # âges possibles, cases vides acceptées
    col_vals_between("age", 0, 110, na_pass = TRUE) |>  # (5)
    # deux codes pour le sexe, ou une case vide
    col_vals_in_set("sexe", c("F", "M", NA)) |>        # (6)
    # deux issues possibles, ou une case vide
    col_vals_in_set("issue",                           # (7)
                    c("Décès", "Guérison", NA)) |>
    interrogate()                                      # (8)
}

# --- 2. Tenir le journal --------------------------------------
journaliser <- function(...) {                         # (1)
  ligne <- paste(format(Sys.time(), "%Y-%m-%d %H:%M"), ...)  # (2)
  message(ligne)                                       # (3)
  write(ligne, here("livraisons", "journal.txt"), append = TRUE)  # (4)
}

# --- 3. Arrêter si les données sont fausses -------------------
verifier_donnees <- function(date_rapport, d = NULL) {
  # sans autre tableau, lire le fichier du projet (1)
  if (is.null(d)) {
    d <- read_csv(here("data", "surveillance.csv"),
                  show_col_types = FALSE)
  }
  agent <- controler(d)                                # (2)
  # garder le rapport de contrôle, réussi ou non (3)
  export_report(agent, here("livraisons", "controle.html"),
                quiet = TRUE)
  if (!all_passed(agent)) {                            # (4)
    stop("Données non conformes. Lire livraisons/controle.html")
  }

  # anomalies à corriger plus tard : noter, sans arrêter (5)
  journaliser("Sans date de début :", sum(is.na(d$date_debut)),
              "- sans sexe :", sum(is.na(d$sexe)),
              "- hospitalisés avant les symptômes :",
              sum(d$date_hospitalisation < d$date_debut,
                  na.rm = TRUE))

  # plus de 5 % de dates vides : l'import a sans doute échoué (6)
  if (mean(is.na(d$date_debut)) > 0.05) {
    stop("Trop de cas sans date de début : vérifier l'import")
  }

  # semaine vide : les données ne sont sans doute pas arrivées (7)
  reglages <- yaml::read_yaml(here("parametres.yml"))
  periode  <- semaine_couverte(date_rapport,
                               reglages$debut_semaine)
  dedans <- which(between(d$date_debut, periode$debut,  # (8)
                          periode$fin))
  if (length(dedans) == 0 &&
      !isTRUE(reglages$accepter_zero)) {               # (9)
    stop("Aucun cas cette semaine : données à jour ?")
  }

  # hôpitaux connus, mais sans aucun cas cette semaine (10)
  muets <- setdiff(d$hopital, c(d$hopital[dedans], NA))
  if (length(muets) > 0) {
    journaliser("Sans cas cette semaine, à vérifier :",
                paste(muets, collapse = ", "))
  }

  # export plus ancien que la fin de la semaine : il est incomplet (11)
  export <- here("data", "export.xlsx")
  if (is.null(reglages$date_simulee) && file.exists(export) &&
      as.Date(file.mtime(export)) <= periode$fin) {
    stop("export.xlsx date d'avant la fin de la semaine : le remplacer")
  }
  invisible(TRUE)                                      # (12)
}

# --- 4. Masquer les petits effectifs --------------------------
masquer <- function(x, seuil = 5) {
  if_else(x > 0 & x < seuil, paste("<", seuil), as.character(x))
}
