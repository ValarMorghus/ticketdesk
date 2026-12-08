#!/usr/bin/env bash
# rapport.sh — résume un dossier du dépôt.
# Usage : ./scripts/rapport.sh <dossier>
# Codes de sortie : 0 succès, 1 dossier introuvable, 2 usage incorrect.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage : $0 <dossier>" >&2
  exit 2
fi

dossier=$1
if [[ ! -d "$dossier" ]]; then
  echo "Erreur : « $dossier » n'est pas un dossier" >&2
  exit 1
fi

# Rapport écrit dans le dossier courant, jamais dans le dossier analysé ;
# rapport-*.txt est ignoré par Git.
sortie="$PWD/rapport-$(date +%F).txt"

{
  echo "Rapport du dossier $dossier"
  shopt -s nullglob
  for f in "$dossier"/*.py; do
    printf '%s : %s lignes\n' "$(basename "$f")" "$(wc -l < "$f")"
  done
  if git -C "$dossier" rev-parse --is-inside-work-tree > /dev/null 2>&1 \
     && [[ -z "$(git -C "$dossier" status --porcelain)" ]]; then
    echo "Dépôt propre"
  fi
} > "$sortie"

cat "$sortie"
