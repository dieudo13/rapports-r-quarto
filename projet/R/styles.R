# R/styles.R : le style de publication du projet
library(gt)          # mettre un tableau en page (1)
library(gtsummary)   # décrire une population

# --- Tableaux -------------------------------------------------
# gtsummary en français : virgule décimale, espace des milliers
theme_gtsummary_language("fr", decimal.mark = ",", big.mark = " ")  # (2)

# trois filets noirs horizontaux, aucun autre trait visible
style_tableau <- function(tableau) {                   # (3)
  derniere <- nrow(tableau[["_data"]])   # numéro de la dernière ligne (4)
  noir     <- "#000000"                                # (5)
  blanc    <- "#FFFFFF"                  # blanc = trait invisible
  tableau |>
    # 1. cadre du tableau et traits intérieurs
    tab_options(                                       # (6)
      table.width = pct(100),
      table.border.top.style = "none",                 # (7)
      table.border.bottom.color = noir,
      table.border.bottom.style = "none",
      column_labels.border.top.color = noir,
      column_labels.border.bottom.color = noir,
      column_labels.vlines.color = blanc,
      table_body.border.top.color = noir,
      table_body.border.bottom.color = noir,
      table_body.hlines.style = "none",
      table_body.hlines.color = blanc,
      table_body.vlines.color = blanc,
      # page web : enlever les bandes grises de Quarto (8)
      table.additional_css = c("td { box-shadow: none !important; }",
                               ".gt_right { text-align: right !important; }")
    ) |>
    # 2. titres des colonnes : en gras, sous un filet noir
    tab_style(style = list(cell_text(weight = "bold"),  # (9)
                           cell_borders(sides = "top",
                                        color = noir,
                                        weight = px(2))),
              locations = cells_column_labels()) |>
    # 3. dernière ligne : un filet noir en dessous (10)
    tab_style(style = cell_borders(sides = "bottom", color = noir,
                                   weight = px(2)),
              locations = cells_body(rows = derniere))
}

# --- Word -----------------------------------------------------
# un tableau numéroté doit être suivi d'un paragraphe vide
knitr::knit_hooks$set(document = function(texte) {     # (11)
  gsub("</w:tbl>", "</w:tbl><w:p/>", texte, fixed = TRUE)
})

# --- Figures --------------------------------------------------
# fond blanc, axes noirs, aucun quadrillage
theme_set(
  theme_classic(base_size = 12) +
    theme(axis.line  = element_line(colour = "black",
                                    linewidth = 0.5),
          axis.ticks = element_line(colour = "black"),
          axis.text  = element_text(colour = "black"))
)
