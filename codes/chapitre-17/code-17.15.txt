# R/tous_les_hopitaux.R : un rapport Word par hôpital
library(here)
source(here("R", "preparation.R"))                     # (1)

# les hôpitaux présents dans les données
hopitaux <- unique(donnees$hopital)                    # (2)

for (h in hopitaux) {                                  # (3)
  quarto::quarto_render(                               # (4)
    here("rapport.qmd"),
    output_format  = "docx",
    output_file    = paste0("rapport_", nom_court(h), ".docx"),
    execute_params = list(hopital = h)       # la case à remplir (5)
  )
}
