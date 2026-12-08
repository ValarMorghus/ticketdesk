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

---

# Réponses — TP 2

## A1
`-rwxr-x---` : `-` = fichier ordinaire. Propriétaire `rwx` : lecture, écriture, exécution. Groupe `r-x` : lecture et exécution. Autres `---` : aucun droit. Valeur octale : 4+2+1, 4+1, 0 → **750**.

## A2
Mon umask vaut `0022`. Un fichier est créé au départ avec 666 (pas de droit d'exécution pour un fichier) et l'umask retire les bits qu'il contient : 666 − 022 = **644**, d'où `-rw-r--r--` pour `note.txt`. Avec `0002`, on aurait 664. On n'obtient jamais 666 car l'umask empêche par défaut le groupe et les autres (ou seulement les autres avec 0002) d'écrire dans mes fichiers.

## A3
`/etc/passwd` (`-rw-r--r-- root root`) décrit les comptes : nom, UID, GID, dossier personnel, shell. Tous les programmes en ont besoin, par exemple `ls -l` pour afficher un nom à la place d'un UID ; le mot de passe n'y figure plus (`x`). `/etc/shadow` (`-rw-r----- root shadow`) contient les hachés des mots de passe : s'il était lisible par tous, n'importe qui pourrait les copier et les casser hors ligne. `head /etc/shadow` me renvoie donc « Permission denied ».
`chmod 777` donne lecture, écriture et exécution à tout le monde : il masque la vraie cause (mauvais propriétaire, mauvais groupe, besoin d'un autre compte) et ouvre une faille, puisque n'importe quel utilisateur ou processus peut alors modifier le fichier. Il faut donner le droit minimal au bon utilisateur ou groupe (`chown`, `chgrp`, `chmod 640`…).

## B1
PID = numéro du processus ; PPID = numéro de son processus parent. Dans mon essai, le shell avait le PID 1310 et `sleep 300` avait le PID 1316 et le PPID 1310 : le parent de `sleep` est le shell qui l'a lancé.
`[s]leep` est une expression régulière qui trouve « sleep », mais la ligne de commande du `grep` contient « [s]leep », qui ne correspond pas : `grep` ne se trouve pas lui-même dans la liste.

## B2
`kill PID` envoie SIGTERM (15) : le processus peut intercepter ce signal et s'arrêter proprement (fermer ses fichiers, vider ses tampons, supprimer ses verrous et fichiers temporaires). `kill -9 PID` envoie SIGKILL : le noyau tue le processus immédiatement, sans qu'il puisse réagir, au risque de laisser des données corrompues ou des verrous. On commence par SIGTERM et on ne passe à `-9` que si le processus ne répond pas.

## B3
Au premier appel, `MA_VAR` est une variable de shell, locale à mon shell : le `bash` enfant ne la reçoit pas, d'où `Enfant : []`. `export` la place dans l'environnement, qui est copié dans chaque processus enfant : le second appel affiche `Enfant : [locale]`.
Les apostrophes empêchent mon shell de remplacer `$MA_VAR` avant de lancer l'enfant : c'est bien le `bash` enfant qui lit la variable. Avec des guillemets doubles, le parent remplacerait `$MA_VAR` lui-même et le test ne prouverait rien.

Remarque : `source .env` sans `./` cherche d'abord `.env` dans le `PATH`. Sous WSL, mon `PATH` contient des dossiers Windows (`/mnt/c/Users/...`), et c'est un autre `.env` qui était chargé : `TICKETDESK_ENV` restait vide. `source ./.env` règle le problème.

## B4
`~/.ssh` est en `drwx------` (700) et `id_ed25519` en `-rw-------` (600) ; la clé publique `id_ed25519.pub` est en 644. Si la clé privée est lisible par d'autres, SSH affiche « UNPROTECTED PRIVATE KEY FILE! », ignore la clé et refuse de s'en servir : quiconque peut la lire peut se connecter à ma place.

## C1
- `-e` : le script s'arrête dès qu'une commande échoue. Bug évité : `cd dossier_inexistant` qui échoue, puis `rm -f *` exécuté dans le mauvais dossier.
- `-u` : utiliser une variable non définie est une erreur. Bug évité : une faute de frappe dans `rm -rf "$DOSIER/"`, qui deviendrait `rm -rf /`.
- `-o pipefail` : un pipeline échoue si l'une de ses commandes échoue, pas seulement la dernière. Bug évité : `df -Pm . | awk …` qui « réussit » grâce à `awk` alors que `df` a planté, et donne une valeur vide.

## C2
Avec `./scripts/healthcheck.sh 2> /dev/null` et `TICKETDESK_ENV` vide, je vois l'en-tête, les `[OK]`, la ligne `----`, mais ni la ligne `[KO] TICKETDESK_ENV…`, ni « Résultat : 1 contrôle(s) en échec. » : elles partent sur la sortie d'erreur, jetée. Le code de sortie reste 1.
Séparer les flux permet de traiter le résultat normal (le rediriger, le passer dans un pipe) sans le mélanger aux erreurs, que l'on peut envoyer ailleurs (écran, journal).

## D1
`VARIABLE=valeur commande` définit la variable uniquement dans l'environnement de cette commande. Après `DISQUE_MIN_MO=99999999 ./scripts/healthcheck.sh`, `echo "[$DISQUE_MIN_MO]"` affiche `[]` : la variable n'existe pas dans mon shell.

## D2
`((ECHECS++))` est une post-incrémentation : l'expression vaut l'ancienne valeur de `ECHECS`, 0. En Bash, `(( expression ))` renvoie le code 1 quand l'expression vaut 0. Avec `set -e`, ce code non nul arrête le script dans `ko`, juste après le premier `[KO]` : ni les contrôles suivants ni le résultat ne s'affichent (code de sortie 1). `ECHECS=$((ECHECS + 1))` est une affectation, qui renvoie toujours 0.

## E1
GitHub refuse le push (`! [rejected] main -> main (fetch first)`) : `origin/main` contient un commit de Moussa que je n'ai pas en local. Accepter mon push écraserait son travail. L'indication de Git conseille d'intégrer d'abord les changements distants avec `git pull`, puis de repousser.

## E2
Entre `<<<<<<< HEAD` et `=======` : ma version (HEAD = ma branche `main` locale, avec « Bash, Git et Python 3.10 minimum »). Entre `=======` et `>>>>>>> eb9e3c9…` : la version de Moussa, venue de `origin/main` ; `eb9e3c9` est le hash de son commit « Documente les prérequis ».

## E3
Le commit de fusion `a6009aa` « Merge branch 'main' of github.com:ValarMorghus/ticketdesk » a deux parents :
`git show --no-patch --format="%h %p %s" HEAD` → `a6009aa 8daed26 eb9e3c9 Merge branch 'main' of …`
`8daed26` est mon commit « Ajoute les prérequis au README », `eb9e3c9` celui de Moussa.

## F1
| Ligne | Mon poste (WSL) | Runner GitHub |
|---|---|---|
| Machine | `user` | `ip-10-0-133-80` |
| Python | 3.12.3 (Ubuntu 24.04) | 3.13.18 (imposé par `setup-python`) |
| Disque | 945 639 Mo libres | 92 352 Mo libres |
| TICKETDESK_ENV | `dev` (chargé depuis `.env`) | `ci` (défini dans `env:` du workflow) |
| Clé SSH | `[OK]` | `[AVERT]` : le runner est une machine neuve, sans `~/.ssh` |

Ce sont deux machines différentes : le runner est recréé à chaque exécution, avec ses propres outils et son propre disque.

## F2
L'étape « Contrôle de santé du runner » serait toujours verte, même si un contrôle échoue : GitHub Actions ne regarde que le code de sortie. La CI laisserait passer une machine non prête vers les tests puis le déploiement. Un contrôle qui ne sait pas échouer ne contrôle rien.
