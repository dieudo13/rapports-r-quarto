# R/controles.R : les contrôles avant tout rendu
library(pointblank)

# --- 1. Contrôler le fichier de totaux ------------------------
controler <- function(d) {
  create_agent(d, label = "Totaux de surveillance",
               lang = "fr") |>
    # les quatre colonnes attendues sont là
    col_exists(c("semaine", "hopital", "cas", "deces")) |>
    # une seule ligne par semaine et par hôpital
    rows_distinct(columns = c("semaine", "hopital")) |>
    # une date plausible, jamais dans le futur, jamais vide
    col_vals_between("semaine", as.Date("2000-01-01"), Sys.Date()) |>
    # des totaux positifs ou nuls ; décès vides acceptés
    col_vals_gte("cas", 0) |>
    col_vals_gte("deces", 0, na_pass = TRUE) |>
    interrogate()
}

# --- 2. Tenir le journal --------------------------------------
journaliser <- function(...) {
  ligne <- paste(format(Sys.time(), "%Y-%m-%d %H:%M"), ...)
  message(ligne)
  write(ligne, here("livraisons", "journal.txt"), append = TRUE)
}

# --- 3. Arrêter si les données sont fausses -------------------
verifier_donnees <- function(date_rapport, d = NULL) {
  # sans autre tableau, lire le fichier du projet
  if (is.null(d)) {
    d <- read_csv(here("data", "surveillance.csv"),
                  show_col_types = FALSE)
  }
  agent <- controler(d)
  # garder le rapport de contrôle, réussi ou non
  export_report(agent, here("livraisons", "controle.html"),
                quiet = TRUE)
  if (!all_passed(agent)) {
    stop("Données non conformes. Lire livraisons/controle.html")
  }

  # décès non remplis : le noter, sans arrêter
  journaliser("Lignes sans nombre de décès :", sum(is.na(d$deces)))

  # semaine vide : les données ne sont sans doute pas arrivées
  reglages <- yaml::read_yaml(here("parametres.yml"))
  periode  <- semaine_couverte(date_rapport,
                               reglages$debut_semaine)
  # la semaine doit commencer le même jour que dans parametres.yml
  dedans <- which(d$semaine == periode$debut)
  if (length(dedans) == 0 &&
      !isTRUE(reglages$accepter_zero)) {
    stop("Aucun cas cette semaine : données à jour ?")
  }

  # hôpitaux connus, mais sans ligne cette semaine : rien reçu
  muets <- setdiff(d$hopital, c(d$hopital[dedans], NA))
  if (length(muets) > 0) {
    journaliser("Aucune ligne cette semaine, à appeler :",
                paste(muets, collapse = ", "))
  }

  # export plus ancien que la fin de la semaine : il est incomplet
  export <- here("data", "export.xlsx")
  if (is.null(reglages$date_simulee) && file.exists(export) &&
      as.Date(file.mtime(export)) <= periode$fin) {
    stop("export.xlsx date d'avant la fin de la semaine : le remplacer")
  }
  invisible(TRUE)
}

# --- 4. Masquer les petits effectifs --------------------------
masquer <- function(x, seuil = 5) {
  if_else(x > 0 & x < seuil, paste("<", seuil), as.character(x))
}
