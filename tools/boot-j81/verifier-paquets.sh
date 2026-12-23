#!/usr/bin/env bash
# Vérifie que chaque paquet d'une liste existe dans les dépôts binaires ARM vus par la
# tablette, avec sa version. Sert à garantir qu'un build d'image ne s'arrêtera pas sur un
# paquet manquant, et à figer les versions dans un manifeste.
#
# Usage : ./verifier-paquets.sh <fichier>   (une entrée par ligne, « nom [dépôt] », # = commentaire)
# Variables : J81_SSH_HOST (défaut ipad), J81_SSH_CONF (défaut ~/.ssh/orchard.conf)
set -u

liste=${1:-}
if [[ -z $liste || ! -r $liste ]]; then
  echo "usage : $0 <fichier de paquets>" >&2
  exit 2
fi

SSH_HOST=${J81_SSH_HOST:-ipad}
SSH_CONF=${J81_SSH_CONF:-$HOME/.ssh/orchard.conf}

# Une seule requête : la carte paquet -> dépôt version, telle que la voit l'appareil.
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if ! timeout 120 ssh -F "$SSH_CONF" -o BatchMode=yes -o ConnectTimeout=6 "$SSH_HOST" \
    'LC_ALL=C pacman -Sl core extra omarchy orchard orchard-edge 2>/dev/null' >"$tmp/carte" 2>/dev/null; then
  echo "Appareil injoignable : la tablette sert d'oracle ARM (allumée sous Linux)." >&2
  exit 2
fi
[[ -s $tmp/carte ]] || { echo "carte des dépôts vide : pacman -Sy nécessaire sur l'appareil ?" >&2; exit 2; }

awk 'NR==FNR { if ($1 ~ /^(core|extra|omarchy|orchard|orchard-edge)$/) { cle=$2; if (!(cle in repo)) { repo[cle]=$1; ver[cle]=$3 } } next }
     /^[[:space:]]*(#|$)/ { next }
     {
       nom=$1; attendu=$2
       if (nom in repo) {
         etat = "OK"
         if (attendu != "" && attendu != repo[nom]) etat = "DÉPÔT DIFFÉRENT"
         printf "%-34s %-14s %-18s %s\n", nom, ver[nom], repo[nom], etat
       } else {
         printf "%-34s %-14s %-18s %s\n", nom, "-", "-", "MANQUANT"
         manquants++
       }
       total++
     }
     END {
       printf "\n%d paquets vérifiés, %d manquants\n", total, manquants + 0
       exit (manquants ? 1 : 0)
     }' "$tmp/carte" "$liste"
