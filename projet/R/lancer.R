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
    verifier_donnees(date_rapport)                     # (5)
    bilan <- produire_tout(date_rapport)
    if (!all(bilan$reussi)) stop("Des documents manquent.")  # (6)
    diffuser(date_rapport, reglages)
    journaliser("Terminé :", nrow(bilan), "documents")
    TRUE                                               # (7)
  }, error = function(e) {                             # (8)
    # une étape a échoué : le noter, puis prévenir
    journaliser("ÉCHEC :", conditionMessage(e))
    # si le courriel échoue aussi, ne pas tout arrêter (9)
    try(prevenir(conditionMessage(e), reglages))
    FALSE
  })
}
