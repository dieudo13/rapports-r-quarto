# R/fonctions.R : les fonctions maison du projet
library(flextable)   # tableaux pour Word et PowerPoint

# --- 1. Accorder un nom avec son nombre -----------------------
accorder <- function(n, singulier, pluriel = singulier) {
  nombre <- format(n, big.mark = "\u00a0")  # 5829 devient 5 829
  if (n <= 1) paste(nombre, singulier) else paste(nombre, pluriel)
}

# --- 2. Décrire une évolution en quelques mots ----------------
decrire_tendance <- function(n, n_prec, seuil = 0.05) {  # (1)
  # semaine d'avant sans aucun cas : pas de division (2)
  if (n == 0 && n_prec == 0) return("aucun cas depuis deux semaines")
  if (n_prec == 0) return("une reprise ou un début")
  evol <- (n - n_prec) / n_prec                        # (3)
  # écart plus petit que le seuil : la situation est stable
  if (abs(evol) < seuil) return("une situation stable")  # (4)
  sens <- if (evol > 0) "une hausse de" else "une baisse de"  # (5)
  paste(sens, scales::percent(abs(evol), accuracy = 0.1,  # (6)
                              decimal.mark = ",",
                              suffix = "\u00a0%"))
}

# --- 3. Adapter un tableau au format de sortie ----------------
tableau <- function(x, note = NULL) {                  # (1)
  if (knitr::pandoc_to(c("docx", "pptx"))) {           # (2)
    tableau_office(x, note)                            # (3)
  } else {
    tab <- gt(x)                                       # (4)
    # la note, si elle existe, sous le tableau
    if (!is.null(note)) tab <- tab_source_note(tab, note)
    tab |>
      # nombres à virgule : une décimale, écrite à la française (5)
      fmt_number(where(is.double), decimals = 1, dec_mark = ",") |>
      # case sans valeur : un tiret
      sub_missing(missing_text = "–") |>
      # première colonne à gauche, même avec des nombres
      cols_align("left", columns = 1) |>               # (6)
      style_tableau()                                  # (7)
  }
}

# le même tableau, dessiné pour Word et PowerPoint
tableau_office <- function(x, note = NULL) {
  tab <- flextable(x) |>                               # (1)
    colformat_double(digits = 1, decimal.mark = ",",   # (2)
                     na_str = "–") |>
    align(j = 1, align = "left", part = "all")         # (3)
  if (!is.null(note)) tab <- add_footer_lines(tab, note)  # (4)
  tab <- poser_filets(tab)                             # (5)
  if (knitr::pandoc_to("pptx")) {                      # (6)
    # diapositive : grands caractères, colonnes ajustées au texte
    tab |> fontsize(size = 14, part = "all") |>
      padding(padding.top = 3, padding.bottom = 3, part = "all") |>
      autofit(add_w = 0.2) |> fit_to_width(9)          # (7)
  } else {
    # Word : toute la largeur de la page
    set_table_properties(tab, layout = "autofit", width = 1)  # (8)
  }
}

# les trois filets des publications, sous Word et PowerPoint
poser_filets <- function(tab) {
  trait <- officer::fp_border(color = "black", width = 1.5)  # (1)
  tab |>
    font(fontname = "Calibri", part = "all") |>        # (2)
    bold(part = "header") |>
    border_remove() |>                                 # (3)
    hline_top(border = trait, part = "header") |>
    hline_bottom(border = trait, part = "header") |>
    hline_bottom(border = trait, part = "body")
}

# un tableau gtsummary, dans le bon format
tableau_resume <- function(x) {
  if (knitr::pandoc_to(c("docx", "pptx"))) {
    as_flex_table(x) |> poser_filets() |>              # (1)
      set_table_properties(layout = "autofit", width = 1)
  } else {
    style_tableau(as_gt(x))                            # (2)
  }
}

# --- 4. Afficher un graphique selon le format -----------------
afficher <- function(p) {
  # Word, PowerPoint, PDF : le graphique reste une image
  if (!knitr::is_html_output()) return(p)
  # page web : graphique interactif, sans barre d'outils
  plotly::ggplotly(p, tooltip = "text") |>
    plotly::config(displayModeBar = FALSE)
}

# --- 5. Afficher un tableau que l'on peut fouiller ------------
explorer <- function(x, lignes = 6) {                  # (1)
  if (!knitr::is_html_output()) return(tableau(x))     # (2)
  reactable::reactable(                                # (3)
    x,
    searchable = TRUE,          # case de recherche (4)
    striped = TRUE,             # une ligne sur deux grisée
    compact = TRUE,
    defaultPageSize = lignes,   # lignes par page
    language = reactable::reactableLang(               # (5)
      searchPlaceholder = "Rechercher",
      noData = "Aucune ligne trouvée",
      pageInfo = "{rowStart} à {rowEnd} sur {rows} lignes",
      pagePrevious = "Précédent", pageNext = "Suivant"
    )
  )
}

# --- 6. Calculer les dates du rapport -------------------------
# date demandée, sinon date d'entraînement, sinon aujourd'hui
date_du_rapport <- function(demandee, simulee = NULL) {  # (1)
  if (nzchar(demandee)) return(as.Date(demandee))      # (2)
  if (!is.null(simulee)) return(as.Date(simulee))      # (3)
  Sys.Date()                                           # (4)
}

# dernière semaine complète avant la date du rapport
semaine_couverte <- function(date, debut_semaine = "lundi") {  # (5)
  jours <- c("lundi", "mardi", "mercredi", "jeudi",
             "vendredi", "samedi", "dimanche")
  numero <- match(debut_semaine, jours)                # (6)
  limite <- floor_date(date, "week", week_start = numero)  # (7)
  list(debut = limite - 7, fin = limite - 1,           # (8)
       limite = limite, numero = numero)
}

# --- 7. Écrire un nom de fichier sans accent ni espace --------
nom_court <- function(x) {
  stringi::stri_trans_general(x, "Latin-ASCII") |>     # (1)
    str_to_lower() |>                                  # (2)
    str_replace_all("[^a-z0-9]+", "_") |>              # (3)
    str_remove("_$")                                   # (4)
}
