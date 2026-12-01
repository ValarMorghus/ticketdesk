# Réponses — TP 1

## A1
`--global` applique la configuration à tous les dépôts de mon utilisateur. Git la range dans `~/.gitconfig` (ici `/home/devops/.gitconfig`).

## B1
`??` : fichier non suivi, seulement dans le répertoire de travail. `A` : fichier ajouté à l'index (staging) par `git add`. Après `git commit`, il est dans le dépôt local.

## B2
`.gitignore` liste les fichiers non suivis que Git doit ignorer. On y met `.env` car il contient souvent des secrets (mots de passe, tokens).

## C1
Fast-forward : `main` n'avait aucun nouveau commit depuis la création de la branche, donc Git a seulement avancé son pointeur. Il aurait créé un commit de fusion si les deux branches avaient divergé (ou avec `--no-ff`).

## D1
Le commit qui contient le secret reste dans l'historique et dans les clones : on peut toujours le relire. Il faut révoquer le secret et le remplacer.

## E1
Événement : le `push` sur `main`. Machine : un runner hébergé par GitHub (`ubuntu-latest`, image ubuntu-26.04). Durée : 9 s au total, dont 6 s pour le job `tests`.

## E2
Le workflow a seulement besoin de lire le code (moindre privilège). Avec des droits plus larges, une action compromise pourrait modifier le code, les releases ou d'autres ressources du dépôt.

## F1
Ligne du journal : `AssertionError: 3 != 5` (test `test_haute`).
`git revert` ajoute un commit inverse sans réécrire l'historique partagé : les autres clones restent compatibles et la trace de l'erreur est gardée.
