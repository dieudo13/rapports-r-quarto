# R/diffuser.R : déposer les documents et écrire à l'équipe
library(blastula)   # écrire et envoyer les courriels
library(keyring)    # le coffre-fort des mots de passe

# --- 1. Copier les documents sur le dossier partagé -----------
deposer <- function(dossier, partage) {                # (1)
  # un sous-dossier par semaine, comme 2014-09-01 (2)
  cible <- file.path(partage, basename(dossier))
  dir.create(cible, recursive = TRUE, showWarnings = FALSE)  # (3)
  copies <- file.copy(list.files(dossier, full.names = TRUE),  # (4)
                      cible, overwrite = TRUE)
  # une seule copie manquée suffit pour tout arrêter (5)
  if (!all(copies)) stop("Des fichiers n'ont pas été déposés.")
  cible
}

# --- 2. Écrire le courriel ------------------------------------
ecrire_courriel <- function(ind, cible) {              # (1)
  compose_email(                                       # (2)
    body = blastula::md(paste0(                        # (3)
      "Bonjour,\n\n",                                  # (4)
      ind$semaine_txt, " :\n\n",
      "- **", ind$cas_txt, "** : ", ind$tendance, " ;\n",  # (5)
      "- décès de la semaine, tous malades confondus : **",
      ind$deces_txt, "** ;\n",
      "- hôpitaux sans données cette semaine : ", ind$muets_txt, ".\n\n",
      "Chiffres provisoires : des cas de la dernière semaine ",  # (6)
      "restent à déclarer.\n\n",
      "Les documents sont dans le dossier partagé :\n\n",
      "`", cible, "`")),
    footer = "Message automatique. Diffusion interne."  # (7)
  )
}

# --- 3. Envoyer, ou garder une copie pour s'entraîner ---------
envoyer <- function(courriel, sujet, destinataires, reglages) {
  if (!isTRUE(reglages$envoi_reel)) {                  # (1)
    copie <- here("livraisons", paste0(nom_court(sujet), ".html"))  # (2)
    writeLines(courriel$html_str, copie)               # (3)
    return(invisible(copie))                           # (4)
  }
  smtp_send(courriel, to = destinataires,              # (5)
            from = reglages$expediteur, subject = sujet,
            credentials = creds_key("surveillance"))   # (6)
}

# --- 4. Le dépôt et le courriel d'une semaine -----------------
diffuser <- function(date_rapport, reglages) {
  dossier <- here("livraisons", format(date_rapport))  # (1)
  # entraînement : déposer dans le projet, pas chez l'équipe (2)
  partage <- if (isTRUE(reglages$envoi_reel)) reglages$partage else
    "partage"
  cible   <- deposer(dossier, partage)                 # (3)
  ind     <- charger(date_rapport)                     # (4)
  envoyer(ecrire_courriel(ind, cible),                 # (5)
          paste("Surveillance", ind$semaine_txt),
          reglages$destinataires, reglages)
}

# --- 5. Prévenir le responsable en cas d'échec ----------------
prevenir <- function(message, reglages) {
  courriel <- compose_email(body = blastula::md(paste0(
    "Le rapport n'est pas parti.\n\n", message)))
  envoyer(courriel, "ÉCHEC du rapport de surveillance",
          reglages$responsable, reglages)
}
