# R/planifier.R : confier run_all.R à Windows, une seule fois
library(here)
reglages <- yaml::read_yaml(here("parametres.yml"))    # (1)

# les jours, dans la langue de PowerShell
jours <- c(lundi = "Monday", mardi = "Tuesday",        # (2)
           mercredi = "Wednesday", jeudi = "Thursday",
           vendredi = "Friday", samedi = "Saturday",
           dimanche = "Sunday")

# le chemin de R, écrit sans espace (3)
rscript <- shortPathName(file.path(R.home("bin"), "Rscript.exe"))

commande <- paste(                                     # (4)
  # quoi : lancer run_all.R et garder ses messages (5)
  "$quoi = New-ScheduledTaskAction -Execute cmd -Argument",
  paste0("'/c ", rscript, " run_all.R > run_all.log 2>&1'"),
  # où : dans le dossier du projet ; apostrophe doublée (6)
  paste0("-WorkingDirectory '", gsub("'", "''", here()), "';"),
  # quand : chaque semaine, au jour et à l'heure choisis (7)
  "$quand = New-ScheduledTaskTrigger -Weekly -DaysOfWeek",
  jours[[reglages$jour_rapport]],
  "-At", reglages$heure_rapport, ";",
  # options : même sur batterie, et rattraper un départ manqué (8)
  "$options = New-ScheduledTaskSettingsSet",
  "-AllowStartIfOnBatteries -DontStopIfGoingOnBatteries",
  "-StartWhenAvailable;",
  # enregistrer, ou remplacer l'ancienne tâche (9)
  "Register-ScheduledTask -TaskName rapport_surveillance",
  "-Action $quoi -Trigger $quand -Settings $options -Force"
)
system2("powershell",                                  # (10)
        c("-NoProfile", "-Command", shQuote(commande)))
