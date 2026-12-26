# Le système pour des données en totaux

Pour les structures qui reçoivent des nombres par semaine et par hôpital, sans une ligne par malade (chapitre 25 du livre).

1. Copier ce dossier, puis y ajouter `modele.docx`, `modele.pptx`, `logo.png` et `vancouver.csl` (dossier `modeles` du dépôt).
2. Créer un dossier `data`. Y copier `exemple_totaux.xlsx` sous le nom `export.xlsx`.
3. Ouvrir `run_all.R`, puis cliquer sur **Source**.
4. Comparer avec le livre : 161 cas, une hausse de 15,8 %, 944 cas au total.

Votre export doit avoir quatre colonnes : `Semaine du`, `Formation sanitaire`, `Cas` et `Décès`. Un hôpital sans malade envoie une ligne avec 0. Un hôpital muet n'envoie pas de ligne.
