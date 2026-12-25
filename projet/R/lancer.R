# R/lancer.R : le système complet, du contrôle à l'envoi
library(here)
source(here("R", "produire_tout.R"))                   # (1)
source(here("R", "controles.R"))
source(here("R", "diffuser.R"))
dir.create(here("livraisons"), showWarnings = FALSE)   # (2)
reglages <- yaml::read_yaml(here("parametres.yml"))

lancer <- function(date_rapport) {
  journaliser("Début :", format(date_rapport))         # (3)
  tryCatch({                                           # (4)
    # votre export, s'il existe, est traduit d'abord (5)
    if (file.exists(here("data", "export.xlsx")))
      source(here("R", "importer.R"))
    verifier_donnees(date_rapport)                     # (6)
    bilan <- produire_tout(date_rapport)
    if (!all(bilan$reussi)) stop("Des documents manquent.")  # (7)
    diffuser(date_rapport, reglages)
    journaliser("Terminé :", nrow(bilan), "documents")
    TRUE                                               # (8)
  }, error = function(e) {                             # (9)
    # une étape a échoué : le noter, puis prévenir
    journaliser("ÉCHEC :", conditionMessage(e))
    # si le courriel échoue aussi, ne pas tout arrêter (10)
    try(prevenir(conditionMessage(e), reglages))
    FALSE
  })
}
