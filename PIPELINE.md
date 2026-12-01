# Pipeline de TicketDesk

```text
 commit + push        lint          tests unitaires      build image     scan sécurité     staging / prod     supervision
 [poste -> GitHub] -> [à venir] -> [GitHub Actions] -> [à venir]    -> [à venir]      -> [à venir]       -> [à venir]
   manuel                            automatique
                                     rouge = on corrige avant d'aller plus loin
```

| Étape | Automatisée aujourd'hui ? | Outil ou séance où on l'ajoutera |
|---|---|---|
| Commit et push | Non (geste manuel, il déclenche la CI) | Git / GitHub, séance 01 |
| Lint (style, syntaxe) | Non | S03 et S06 ; ex. Ruff |
| Tests unitaires | Oui | unittest + GitHub Actions, séance 01 |
| Build d'une image | Non | S04 et S06 ; ex. Docker |
| Scan de sécurité | Non | S08 ; ex. Trivy |
| Déploiement staging / prod | Non | S07 |
| Supervision | Non | S09 ; ex. Prometheus / Grafana |
