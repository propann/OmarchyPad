#!/usr/bin/env bash
# À lancer UNE FOIS sur la tablette, après le flash et avec le Wi-Fi : redémarrage sans
# DFU, mise à jour, dépôt BlackArch, outils. Relançable sans risque de doublon.
#
# Usage : ./tools/apres-flash.sh [profil ...]     (sans sudo ; défaut : pentest et ba-*)
set -euo pipefail
ici=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
admin=$ici/omarchy-admin-j81
[[ ${1:-} != -* ]] || { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[[ $EUID != 0 ]] || { echo 'à lancer sans sudo : il est demandé au bon moment' >&2; exit 2; }
"$admin/admin" cible || { echo 'refus : prévu pour un J81 sous Omarchy A' >&2; exit 1; }
profils=("$@"); (( $# )) || profils=(pentest ba-web ba-reseau ba-secrets ba-recherche)

echo '== 1/4 redémarrage sans DFU'
sudo "$ici/boot-j81/redemarrage/installer.sh"
echo '== 2/4 mise à jour du système'
omarchy update
echo '== 3/4 dépôt BlackArch'
"$admin/activer-blackarch" --verifier 2>/dev/null || sudo "$admin/activer-blackarch"
echo '== 4/4 outils'
"$admin/admin" installer "${profils[@]}" --sans-absents
echo 'Terminé. Applications fermées, essayer : omarchypad-redemarrer doux'
