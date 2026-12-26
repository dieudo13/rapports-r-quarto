# R/produire_tout.R : tous les documents d'une semaine
library(tidyverse)
library(here)
source(here("R", "fonctions.R"))

# --- 1. Charger les données et les indicateurs d'une date -----
charger <- function(date_rapport) {                    # (1)
  params <- list(hopital = "Tous les hôpitaux",        # (2)
                 date_rapport = format(date_rapport))
  # local = TRUE : les objets restent dans cette fonction (3)
  source(here("R", "preparation.R"), local = TRUE)
  source(here("R", "indicateurs.R"), local = TRUE)
  # renvoyer tous les objets, dans une liste (4)
  as.list(environment())
}

# --- 2. Écrire la liste des documents à produire --------------
lister_documents <- function(hopitaux) {               # (1)
  # chaque hôpital, avec chaque document
  par_hopital <- expand_grid(                          # (2)
    hopital = c("Tous les hôpitaux", hopitaux),        # (3)
    tribble(~source,            ~format, ~extension,   # (4)
            "rapport.qmd",      "html",  "html",
            "rapport.qmd",      "docx",  "docx",
            "presentation.qmd", "pptx",  "pptx")
  )
  # un seul tableau de bord, pour tous les hôpitaux (5)
  add_row(par_hopital,
          hopital = "Tous les hôpitaux",
          source = "tableau_de_bord.qmd",
          format = "dashboard", extension = "html")
}

# --- 3. Produire un document et le ranger ---------------------
rendre <- function(source, format, extension, hopital,  # (1)
                   date_rapport, dossier) {
  # exemple : rapport_military_hospital.docx (2)
  nom <- paste0(tools::file_path_sans_ext(source), "_",
                nom_court(hopital), ".", extension)
  message("Rendu : ", nom)                             # (3)
  quarto::quarto_render(                               # (4)
    here(source), output_format = format, output_file = nom,
    execute_params = list(hopital = hopital,           # (5)
                          date_rapport = format(date_rapport)),
    quiet = TRUE)
  # Quarto écrit dans _sorties : déplacer vers le dossier daté (6)
  range <- file.rename(here("_sorties", nom), file.path(dossier, nom))
  # déplacement refusé : le dire, au lieu de continuer (7)
  if (!range) stop("Fichier non rangé, peut-être ouvert : ", nom)
  nom
}

# --- 4. Tout produire, même si un document échoue -------------
produire_tout <- function(date_rapport) {
  dossier <- here("livraisons", format(date_rapport))  # (1)
  dir.create(dossier, recursive = TRUE, showWarnings = FALSE)

  hopitaux  <- sort(unique(charger(date_rapport)$donnees$hopital))  # (2)
  # deux noms trop proches donneraient un seul fichier (3)
  if (anyDuplicated(nom_court(hopitaux))) {
    stop("Deux hôpitaux ont le même nom de fichier")
  }
  documents <- lister_documents(hopitaux)              # (4)

  # safely() note l'erreur au lieu de tout arrêter (5)
  essais <- pmap(documents, safely(rendre),
                 date_rapport = date_rapport, dossier = dossier)

  # le bilan : une ligne par document
  bilan <- documents |>
    mutate(
      reussi = map_lgl(essais, \(e) is.null(e$error)),  # (6)
      # la cause de chaque échec, ou une case vide (7)
      erreur = map_chr(essais, \(e)
        if (is.null(e$error)) "" else conditionMessage(e$error)))
  write_csv(bilan, file.path(dossier, "bilan.csv"))    # (8)
  message(sum(bilan$reussi), " documents produits, ",  # (9)
          sum(!bilan$reussi), " échec(s)")
  bilan
}
