# R/indicateurs.R : les chiffres, tableaux et figures communs

# --- 1. Additionner les totaux --------------------------------
n_cas   <- sum(sem_courante$cas)
n_prec  <- sum(donnees$cas[donnees$semaine == derniere_sem - 7])
n_deces <- sum(sem_courante$deces, na.rm = TRUE)
n_total <- sum(donnees$cas)

# --- 2. Écrire les phrases ------------------------------------
tendance  <- decrire_tendance(n_cas, n_prec)
cas_txt   <- accorder(n_cas, "nouveau cas", "nouveaux cas")
# aucun décès rempli : ne pas annoncer zéro
sans_issue <- all(is.na(donnees$deces))
deces_txt  <- if (sans_issue) "décès non renseignés" else
  accorder(n_deces, "décès")
# la semaine décrite, prête à lire
semaine_txt <- paste("Semaine du", format(periode$debut, "%d/%m"),
                     "au", format(periode$fin, "%d/%m/%Y"))
# la même évolution, en chiffres : +15,8 %
evol_txt  <- if (n_prec == 0) "sans objet" else
  scales::percent(n_cas / n_prec - 1, accuracy = 0.1,
                  decimal.mark = ",", suffix = "\u00a0%",
                  style_positive = "plus")

# --- 3. Préparer les tableaux ---------------------------------
tab_hopital <- donnees |>
  group_by(Hôpital = hopital) |>
  summarise(
    Cas   = sum(cas),
    # aucun nombre de décès : laisser la case vide
    Décès = if (all(is.na(deces))) NA else sum(deces, na.rm = TRUE)
  ) |>
  arrange(desc(Cas))

# --- 4. Dessiner la courbe épidémique -------------------------
dessiner_courbe <- function(d) {
  d |>
    # wt additionne les cas, au lieu de compter les lignes
    count(semaine, wt = cas) |>
    # le texte de la bulle, pour la page web
    mutate(bulle = paste0("Semaine du ",
                          format(semaine, "%d/%m/%Y"),
                          "<br>", n, " cas")) |>
    ggplot(aes(semaine, n, text = bulle)) +
    geom_col(width = 7, just = 0, fill = "#2C7FB8",
             colour = "black", linewidth = 0.2) +
    scale_x_date(date_labels = "%d/%m") +
    # graduations entières : on ne compte pas des demi-cas
    scale_y_continuous(breaks = \(y) unique(floor(pretty(y))),
                       expand = expansion(mult = c(0, 0.05))) +
    labs(x = "Semaine",
         y = "Nombre de cas")
}

courbe <- dessiner_courbe(donnees)

# --- 5. Repérer les hôpitaux qui n'ont rien envoyé -------------
muets <- setdiff(donnees$hopital, sem_courante$hopital)
muets_txt <- if (length(muets) == 0) "aucun" else
  paste(muets, collapse = ", ")
