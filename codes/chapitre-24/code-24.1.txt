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
    # une date d'entraînement ne part jamais à l'équipe (5)
    if (isTRUE(reglages$envoi_reel) && !is.null(reglages$date_simulee))
      stop("Effacer date_simulee avant un envoi réel")
    # votre export, s'il existe, est traduit d'abord (6)
    if (file.exists(here("data", "export.xlsx")))
      source(here("R", "importer.R"))
    verifier_donnees(date_rapport)                     # (7)
    bilan <- produire_tout(date_rapport)
    if (!all(bilan$reussi)) stop("Des documents manquent.")  # (8)
    diffuser(date_rapport, reglages)
    journaliser("Terminé :", nrow(bilan), "documents")
    TRUE                                               # (9)
  }, error = function(e) {                             # (10)
    # une étape a échoué : le noter, puis prévenir
    journaliser("ÉCHEC :", conditionMessage(e))
    # si le courriel échoue aussi, ne pas tout arrêter (11)
    try(prevenir(conditionMessage(e), reglages))
    FALSE
  })
}
