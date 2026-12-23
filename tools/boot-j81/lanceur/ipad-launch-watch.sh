#!/usr/bin/env bash
# Surveille l'USB et fait ce qu'il faut quand la tablette apparaît :
#   recovery (écran câble) → prévient qu'il faut le combo DFU, une seule fois
#   DFU                    → lance le démarrage, une seule fois par branchement
#   Linux                  → ne fait rien, remet l'état à zéro au débranchement
#
# Codes de sortie : ne sort que sur signal ou --once.
#
# Variables :
#   INTERVAL    secondes entre deux sondages (défaut : 3)
#   STATE       dossier d'état et journaux  (défaut : ~/.local/state/ipad)
#   LAUNCHER    chemin du lanceur           (défaut : ipad-launch.sh voisin)
#   NOTIFY      commande de notification    (défaut : notify-send)
#   LSUSB_CMD   commande de détection USB   (défaut : lsusb) — surchargeable pour les tests
set -uo pipefail

INTERVAL=${INTERVAL:-3}
STATE=${STATE:-$HOME/.local/state/ipad}
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
LAUNCHER=${LAUNCHER:-$HERE/ipad-launch.sh}
LSUSB_CMD=${LSUSB_CMD:-lsusb}
NOTIFY=${NOTIFY:-notify-send}
ONCE=${1:-}

LOG=$STATE/watch.log
mkdir -p "$STATE" || exit 1

log() { printf '%s %s\n' "$(date -Is)" "$*" >>"$LOG"; }

notify() { # urgence, titre, texte
  command -v "$NOTIFY" >/dev/null 2>&1 || return 0
  "$NOTIFY" -u "$1" "$2" "$3" >/dev/null 2>&1 || true
}

mode_usb() {
  local pid
  pid=$($LSUSB_CMD 2>/dev/null | awk '/05ac:/{split($6,a,":"); print a[2]; exit}')
  case ${pid:-} in
    1227) echo dfu ;;
    1281) echo recovery ;;
    4145|4146) echo linux ;;
    '') echo absent ;;
    *) echo "inconnu:$pid" ;;
  esac
}

[[ -x $LAUNCHER ]] || { log "lanceur introuvable : $LAUNCHER"; exit 1; }

log "surveillance démarrée (intervalle ${INTERVAL}s, lanceur $LAUNCHER)"
precedent=''
for_lancement=''

cycle() {
  local mode=$1
  [[ $mode == "$precedent" ]] && return 0

  case $mode in
    recovery)
      log 'recovery détecté : combo DFU attendu'
      notify critical 'iPad' 'Écran câble : combo DFU (Home+Power 10 s, puis Home 10 s)'
      ;;
    dfu)
      if [[ $for_lancement != dfu ]]; then
        for_lancement=dfu
        log 'DFU détecté : lancement'
        "$LAUNCHER" || log "lanceur rc=$?"
      else
        log 'DFU déjà traité pour ce branchement'
      fi
      ;;
    linux)
      log 'Linux détecté : rien à faire'
      ;;
    absent)
      # Un débranchement remet tout à zéro : au prochain branchement, on relance.
      for_lancement=''
      ;;
  esac
  precedent=$mode
}

while :; do
  cycle "$(mode_usb)"
  [[ $ONCE == --once ]] && exit 0
  sleep "$INTERVAL"
done
