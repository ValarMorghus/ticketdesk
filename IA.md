# Usages de l'IA

## Aide pendant le TP
Outil : assistant IA de programmation.
- Création de l'utilisateur WSL `devops` et explications sur les parties A et B.
- Correction de l'indentation de `test_inconnue` dans `tests/test_tickets.py`.
- Correction de `user.mail` en `user.email` dans la configuration Git.
- Partie C : modification du code, test, commit et fusion exécutés par l'assistant IA.
- Brouillons de `ci.yml`, `REPONSES.md`, `PIPELINE.md` et de ce fichier.
- Parties D à F : dépôt créé, commits, push, échec volontaire, `git revert` et captures réalisés par l'assistant IA ; clé SSH créée par moi.

## Activité : architecture CI/CD
**Prompt :** « Propose une architecture CI/CD pour une petite API de tickets. »

(Réponse rédigée par l'assistant IA pendant le TP, dans la même session.)

**Résumé de la réponse :** GitHub Actions lance lint et tests, construit une image Docker, la scanne avec Trivy, la pousse dans un registre, puis la déploie sur un cluster Kubernetes managé (staging, puis prod après approbation), avec Prometheus et Grafana.

**Hypothèses non justifiées :**
1. **Taille :** Kubernetes est supposé nécessaire. Pour une petite API : un conteneur Docker sur une seule machine.
2. **Coût :** un cluster managé et un registre payants sont supposés possibles. À la place : outils gratuits et machine du labo.
3. **Sécurité :** la réponse suppose que le pipeline peut détenir des identifiants de production. À la place : droits minimaux, secrets GitHub, approbation manuelle.
4. **Contraintes du labo :** deux environnements permanents sont supposés disponibles. À la place : un staging temporaire avec des données fictives.

## TP 2 · Aide pendant le TP
Outil : assistant IA de programmation.
- Guide pratique du TP, puis exécution des parties 0 à G dans WSL (utilisateur `devops`) : commandes, commits, conflit simulé avec le clone de Moussa, push, lecture du journal de la CI.
- Brouillon des réponses du TP 2 dans `REPONSES.md`, à partir des sorties obtenues.

## TP 2 · Relecture de rapport.sh

Outil : assistant IA de programmation. Prompt : « Relis ce script Bash. Liste ses problèmes de robustesse et de sécurité, du plus grave au moins grave, et propose une version corrigée. »

| Suggestion de l'IA | Test effectué | Avant | Après | Gardée ? |
|---|---|---|---|---|
| Retirer `API_TOKEN` du script | `grep -n TOKEN scripts/rapport.sh` | jeton en clair ligne 3, il partirait sur GitHub | « plus de jeton » | oui |
| Vérifier l'argument, `exit 2` sinon | `./scripts/rapport.sh; echo $?` | `cd` sans argument va dans `$HOME`, rapport écrit dans `~`, code 0 | « Usage : … », code 2 | oui |
| Mettre les variables entre guillemets | `./scripts/rapport.sh "/tmp/mon dossier"` | `cd: can't cd to /tmp/mon`, rapport vide écrit dans le dépôt, code 0 | `tickets.py : 10 lignes`, code 0 | oui |
| Vérifier que le dossier existe et s'arrêter (`set -euo pipefail`) | `./scripts/rapport.sh /nexiste/pas` | le script continue, écrit `rapport-…txt` dans le dépôt, code 0 | « n'est pas un dossier », code 1 | oui |
| Remplacer `for f in $(ls *.py)` par un glob `"$dossier"/*.py` avec `nullglob` | dossier sans `.py` (`/tmp/sans-py`) | `ls: cannot access '*.py'` | rapport sans ligne parasite, code 0 | oui |
| Ne plus écrire le rapport dans le dossier analysé, ignorer `rapport-*.txt` | `./scripts/rapport.sh app; git status --short` | `?? app/rapport-2026-12-08.txt` | rien de non suivi ; `git check-ignore` cite `.gitignore:5` | oui |
| `#!/usr/bin/env bash` au lieu de `#!/bin/sh` (le `==` n'existe pas en `sh`) | `./scripts/rapport.sh app` | `[: 0: unexpected operator` : « Dépôt propre » n'est jamais écrit | test exécuté correctement | oui |

Suggestion contestée : remplacer la boucle par `find "$dossier" -name '*.py'`. Testé sur un dossier `a.py` + `sous/b.py` : `find` renvoie les deux fichiers, le glob seulement `a.py`. Le script résumerait aussi les sous-dossiers (et `__pycache__`, `.venv` s'ils contiennent du Python) : ça change ce que le rapport mesure, sans corriger de bug. Non gardée.

Où doit vivre le jeton : jamais dans le code ni dans un fichier versionné (même `.env.example`). En local, dans `.env`, ignoré par Git ; en CI, dans un secret GitHub Actions (Settings → Secrets and variables → Actions), lu par une variable d'environnement.

Vérification : `bash -n scripts/rapport.sh` passe en local ; ShellCheck n'est pas installé sur mon poste, il est exécuté par la CI (étape « Analyser les scripts Bash »).
