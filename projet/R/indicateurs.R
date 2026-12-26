# R/indicateurs.R : les chiffres, tableaux et figures communs

# --- 1. Compter -----------------------------------------------
n_cas   <- nrow(sem_courante)                          # (1)
n_prec  <- sum(donnees$semaine == derniere_sem - 7)
n_deces <- sum(donnees$issue == "Décès" &
               donnees$date_issue >= derniere_sem,
               na.rm = TRUE)

# --- 2. Écrire les phrases ------------------------------------
tendance  <- decrire_tendance(n_cas, n_prec)           # (2)
cas_txt   <- accorder(n_cas, "nouveau cas", "nouveaux cas")
# aucune issue dans le fichier : ne pas annoncer zéro décès (3)
sans_issue <- all(is.na(donnees$issue))
deces_txt  <- if (sans_issue) "décès non renseignés" else
  accorder(n_deces, "décès")
# la semaine décrite, prête à lire
semaine_txt <- paste("Semaine du", format(periode$debut, "%d/%m"),
                     "au", format(periode$fin, "%d/%m/%Y"))
# la même évolution, en chiffres : +15,8 %
evol_txt  <- if (n_prec == 0) "sans objet" else        # (4)
  scales::percent(n_cas / n_prec - 1, accuracy = 0.1,  # (5)
                  decimal.mark = ",", suffix = "\u00a0%",
                  style_positive = "plus")             # (6)

# --- 3. Préparer les tableaux ---------------------------------
tab_hopital <- donnees |>                              # (1)
  group_by(Hôpital = hopital) |>
  summarise(
    Cas   = n(),
    Décès = sum(issue == "Décès", na.rm = TRUE),
    `Issues connues` = sum(!is.na(issue)),
    # sans issue connue, pas de division (2)
    `Létalité (%)` = if_else(`Issues connues` > 0,
                             100 * Décès / `Issues connues`, NA)
  ) |>
  arrange(desc(Cas))

# --- 4. Dessiner la courbe épidémique -------------------------
dessiner_courbe <- function(d) {                       # (3)
  d |>
    count(semaine) |>
    # le texte de la bulle, pour la page web
    mutate(bulle = paste0("Semaine du ",               # (4)
                          format(semaine, "%d/%m/%Y"),
                          "<br>", n, " cas")) |>
    ggplot(aes(semaine, n, text = bulle)) +            # (5)
    geom_col(width = 7, just = 0, fill = "#2C7FB8",
             colour = "black", linewidth = 0.2) +
    scale_x_date(date_labels = "%d/%m") +
    # graduations entières : on ne compte pas des demi-cas (6)
    scale_y_continuous(breaks = \(y) unique(floor(pretty(y))),
                       expand = expansion(mult = c(0, 0.05))) +
    labs(x = "Semaine de début des symptômes",
         y = "Nombre de cas")
}

courbe <- dessiner_courbe(donnees)                     # (7)

# --- 5. Repérer les hôpitaux sans cas cette semaine -----------
muets <- setdiff(donnees$hopital, sem_courante$hopital)
muets_txt <- if (length(muets) == 0) "aucun" else
  paste(muets, collapse = ", ")
