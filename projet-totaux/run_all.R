# run_all.R : le script que l'ordinateur lancera seul
source(here::here("R", "lancer.R"))                    # (1)

# la date d'entraînement, sinon la date du jour
reussi <- lancer(date_du_rapport("", reglages$date_simulee))  # (2)

# signaler l'échec à Windows (3)
if (!reussi) quit(status = 1)
