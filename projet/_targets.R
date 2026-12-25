# _targets.R : la recette, avec ses ingrédients
library(targets)                                       # (1)
library(tarchetypes)

# les ingrédients communs aux trois documents
communs <- c("data/surveillance.csv", "parametres.yml",  # (2)
             "R/preparation.R", "R/indicateurs.R",
             "R/fonctions.R", "R/styles.R", "_quarto.yml")

list(                                                  # (3)
  tar_quarto(rapport, "rapport.qmd",                   # (4)
             extra_files = c(communs, "_methode.qmd",  # (5)
                             "references.bib", "vancouver.csl",
                             "modele.docx", "logo.png")),
  tar_quarto(presentation, "presentation.qmd",         # (6)
             extra_files = c(communs, "modele.pptx")),
  tar_quarto(tableau_de_bord, "tableau_de_bord.qmd",
             extra_files = c(communs, "data/freetown.geojson"))
)
