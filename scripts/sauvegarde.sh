#!/bin/bash
# sauvegarde.sh - une copie datee par nuit, sans recopier les fichiers inchanges.
# Usage : ./sauvegarde.sh [--essai]
# Silencieux quand tout va bien : n'ecrit a l'ecran qu'en cas de probleme.
set -uo pipefail

ICI="$(cd "$(dirname "$0")" && pwd)"
CONF="${CONF:-$ICI/sauvegarde.conf}"
ESSAI=0
[ "${1:-}" = "--essai" ] && ESSAI=1

[ -r "$CONF" ] || { echo "ERREUR : fichier de reglages introuvable : $CONF" >&2; exit 1; }
# shellcheck disable=SC1090
. "$CONF"

note() { echo "$(date '+%F %T') $*" >> "$JOURNAL"; [ "$ESSAI" -eq 1 ] && echo "$*"; return 0; }
echec() { note "ERREUR : $*"; echo "SAUVEGARDE EN ECHEC : $*" >&2; exit 1; }

# 1. Les controles : mieux vaut ne rien faire que mal faire.
[ -d "$SOURCE" ] || echec "source introuvable : $SOURCE"
mountpoint -q "$DISQUE_SAUVEGARDE" || echec "le disque de sauvegarde n'est pas branche ($DISQUE_SAUVEGARDE)"
exec 9> /run/lock/sauvegarde-nas.lock || echec "verrou impossible"
flock -n 9 || echec "une sauvegarde est deja en cours"

JOUR="$(date +%F)"
CIBLE="$DESTINATION/$JOUR"
EN_COURS="$DESTINATION/.en-cours"
DERNIERE="$(find "$DESTINATION" -maxdepth 1 -type d -name '20??-??-??' ! -name "$JOUR" 2>/dev/null | sort | tail -n 1)"

if [ "$ESSAI" -eq 1 ]; then
  note "ESSAI : rien ne sera ecrit dans les sauvegardes."
  note "Cible : $CIBLE"
  note "Comparee a : ${DERNIERE:-aucune (premiere sauvegarde)}"
  for d in "${DOSSIERS[@]}"; do
    if [ -d "$SOURCE/$d" ]; then note "  $d : $(du -sh "$SOURCE/$d" 2>/dev/null | cut -f1)"
    else note "  $d : ABSENT, il sera ignore"; fi
  done
  exit 0
fi

mkdir -p "$EN_COURS" || echec "ecriture impossible sur le disque de sauvegarde"

# 2. Nextcloud : pause, copie de la base, et reprise quoi qu'il arrive.
NUAGE=0
reprendre() {
  if [ "$NUAGE" -eq 1 ]; then
    docker exec --user www-data nextcloud php occ maintenance:mode --off >> "$JOURNAL" 2>&1 \
      || echo "ATTENTION : Nextcloud est reste en pause, relancez-le." >&2
    NUAGE=0
  fi
}
trap reprendre EXIT
if command -v docker >/dev/null && docker ps --format '{{.Names}}' 2>/dev/null | grep -qx nextcloud; then
  docker exec --user www-data nextcloud php occ maintenance:mode --on >> "$JOURNAL" 2>&1 \
    || echec "Nextcloud refuse la pause"
  NUAGE=1
  docker exec nextcloud-db sh -c 'exec mariadb-dump --single-transaction -uroot -p"$MYSQL_ROOT_PASSWORD" nextcloud' \
    > "$EN_COURS/nextcloud.sql" 2>> "$JOURNAL" || echec "copie de la base Nextcloud impossible"
  chmod 600 "$EN_COURS/nextcloud.sql"
fi

# 3. La copie : un fichier inchange est relie a celui de la veille (lien dur).
note "Debut vers $CIBLE"
ERREURS=0
for d in "${DOSSIERS[@]}"; do
  [ -d "$SOURCE/$d" ] || { note "$d absent, ignore"; continue; }
  LIEN=()
  [ -n "$DERNIERE" ] && [ -d "$DERNIERE/$d" ] && LIEN=(--link-dest="$DERNIERE/$d")
  rsync -aH --delete "${LIEN[@]}" "$SOURCE/$d/" "$EN_COURS/$d/" >> "$JOURNAL" 2>&1
  code=$?
  # 24 : un fichier a disparu pendant la copie, sans gravite.
  if [ $code -ne 0 ] && [ $code -ne 24 ]; then ERREURS=1; note "ERREUR rsync $code sur $d"; fi
done
reprendre
[ "$ERREURS" -eq 0 ] || echec "copie incomplete, voir $JOURNAL (les anciennes sauvegardes sont intactes)"

# 4. La copie est complete : elle prend sa place definitive.
if [ -d "$CIBLE" ]; then mv "$CIBLE" "$DESTINATION/.remplacee" || echec "rangement impossible"; fi
mv "$EN_COURS" "$CIBLE" || echec "rangement impossible"
touch "$CIBLE"
rm -rf "$DESTINATION/.remplacee"

# 5. Le menage : les derniers jours, puis un dimanche par semaine.
mapfile -t TOUTES < <(find "$DESTINATION" -maxdepth 1 -type d -name '20??-??-??' -printf '%f\n' | sort -r)
n=0; dim=0
for s in "${TOUTES[@]}"; do
  n=$((n+1))
  [ $n -le "$JOURS" ] && continue
  if [ "$(date -d "$s" +%u)" = 7 ] && [ $dim -lt "$DIMANCHES" ]; then dim=$((dim+1)); continue; fi
  rm -rf "${DESTINATION:?}/$s" && note "Effacee : $s"
done
note "Terminee : $CIBLE"
