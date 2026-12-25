# Rapports automatisés avec R et Quarto

Les fichiers qui accompagnent le livre du Dr Ahmed Dieudonné OUEDRAOGO : les données, les modèles et les scripts.

## Télécharger un seul fichier

1. Ouvrir le dossier, puis le fichier, par exemple `data/surveillance.csv`.
2. Cliquer sur **Download raw file**, la flèche vers le bas, à droite.
3. Déplacer le fichier téléchargé dans votre projet.

Pour tout prendre d'un coup : bouton vert **Code**, puis **Download ZIP**.

## Ce que contient le dépôt

| Dossier | Contenu | Où le mettre dans votre projet |
|---|---|---|
| `data/` | `surveillance.csv` (les cas), `freetown.geojson` (le fond de carte), `00_creer_donnees.R` (le script qui crée les données) | dossier `data` |
| `modeles/` | `modele.docx`, `modele.pptx`, `logo.png`, `vancouver.csl` | à la racine du projet |
| `modeles/beamer/` | dix modèles PowerPoint qui imitent le style de beamer | à la racine, au choix |
| `projet/` | le système complet, tel qu'il est à la fin du livre | à la racine du projet |

Pour essayer le système complet : créer un projet RStudio, y copier le contenu de `projet/` et de `modeles/`, puis le dossier `data/`. Les courriels sont désactivés (`envoi_reel: false` dans `parametres.yml`).

## Les données sont fictives

L'épidémie est simulée. Aucune personne réelle n'y figure. Ne déposez jamais de vraies données de patients sur un site public.

## Licences

- **Scripts** (`projet/`, `00_creer_donnees.R`) : licence MIT, voir `LICENSE`.
- **`surveillance.csv`** : tiré du jeu `ebola_sim_clean` du package R [outbreaks](https://cran.r-project.org/package=outbreaks), traduit et complété d'un âge simulé. Licence GPL (version 2 ou suivante).
- **`freetown.geojson`** : contours de [geoBoundaries](https://www.geoboundaries.org) (Sierra Leone, ADM3), découpés et simplifiés. Licence CC BY 4.0.
- **`vancouver.csl`** : style du projet [Citation Style Language](https://citationstyles.org). Licence CC BY-SA 3.0.
- **`logo.png`** : logo fictif, créé pour le livre.

Le texte du livre n'est pas dans ce dépôt : tous droits réservés.
