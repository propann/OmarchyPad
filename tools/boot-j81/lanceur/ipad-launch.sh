#!/usr/bin/env bash
# Démarre la tablette depuis le DFU, une seule fois, avec des garde-fous.
#
# Codes de sortie : 0 démarré · 3 pas en DFU · 4 appareil occupé · 5 délai dépassé
#                   6 échec inconnu · 7 configuration invalide
#
# Variables (toutes facultatives) :
#   ORCHARD_BIN  binaire orchard            (défaut : orchard du PATH)
#   ORCHARD_DATA données Orchard            (défaut : laissé à orchard)
#   ORCHARD_CACHE cache (clés, firmwares)   (défaut : laissé à orchard)
#   STATE        dossier d'état et journaux (défaut : ~/.local/state/ipad)
#   WAIT         secondes d'attente DFU     (défaut : 120)
#   COOLDOWN     secondes entre deux essais (défaut : 60)
#   RETRIES      réessais si appareil occupé (défaut : 2)
#   RETRY_DELAY  secondes entre ces essais  (défaut : 30)
#   LSUSB_CMD    commande de détection USB  (défaut : lsusb) — surchargeable pour les tests
set -uo pipefail

ORCHARD_BIN=${ORCHARD_BIN:-orchard}
ORCHARD_DATA=${ORCHARD_DATA:-}
ORCHARD_CACHE=${ORCHARD_CACHE:-}
STATE=${STATE:-$HOME/.local/state/ipad}
WAIT=${WAIT:-120}
COOLDOWN=${COOLDOWN:-60}
RETRIES=${RETRIES:-2}
RETRY_DELAY=${RETRY_DELAY:-30}
LSUSB_CMD=${LSUSB_CMD:-lsusb}

LOG=$STATE/launch.log
LOCK=$STATE/launch.lock
STAMP=$STATE/launch.last

mkdir -p "$STATE" || exit 7

log() {
  printf '%s %s\n' "$(date -Is)" "$*" >>"$LOG"
  [[ ${QUIET:-0} == 1 ]] || printf '%s\n' "$*"
}

json() { # état, message
  printf '{"t":"%s","event":"%s","message":"%s"}\n' "$(date -Is)" "$1" "$2" >>"$LOG"
}

notify() { # urgence, titre, texte
  command -v notify-send >/dev/null 2>&1 || return 0
  notify-send -u "$1" "$2" "$3" >/dev/null 2>&1 || true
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

if [[ ${1:-} == --dry-run ]]; then
  log "DRY_RUN mode=$(mode_usb) orchard=$ORCHARD_BIN wait=${WAIT}s"
  exit 0
fi

for v in WAIT COOLDOWN RETRIES RETRY_DELAY; do
  case ${!v} in
    ''|*[!0-9]*) log "configuration invalide : $v=${!v}"; exit 7 ;;
  esac
done

exec 9>"$LOCK" || exit 7
if ! flock -n 9; then
  log 'un lancement est déjà en cours, on sort'
  exit 0
fi

now=$(date +%s)
if [[ -f $STAMP ]]; then
  last=$(cat "$STAMP" 2>/dev/null || echo 0)
  case $last in ''|*[!0-9]*) last=0 ;; esac
  if (( now - last < COOLDOWN )); then
    log "refroidissement ($((now - last)) s sur ${COOLDOWN} s), on sort"
    json cooldown "$((now - last))"
    exit 0
  fi
fi
printf '%s\n' "$now" >"$STAMP"

mode=$(mode_usb)
case $mode in
  dfu)
    json mode dfu
    notify normal 'iPad' 'DFU détecté, démarrage en cours'
    ;;
  recovery)
    json mode recovery
    notify critical 'iPad' "Écran câble : fais le combo DFU (Home+Power 10 s, puis Home 10 s)"
    log 'appareil en recovery : combo DFU nécessaire, rien lancé'
    exit 3
    ;;
  linux)
    json mode linux
    log 'appareil déjà sous Linux, rien à faire'
    exit 0
    ;;
  absent)
    json mode absent
    log 'aucun appareil Apple sur le bus'
    exit 3
    ;;
  *)
    json mode "$mode"
    log "mode USB non prévu ($mode), rien lancé"
    exit 6
    ;;
esac

run_orchard() {
  local args=(launch --boot ibss --json --wait "$WAIT")
  [[ -n $ORCHARD_CACHE ]] && args+=(--cache "$ORCHARD_CACHE")
  [[ -n $ORCHARD_DATA ]] && args+=(--data "$ORCHARD_DATA")
  # Hors ligne pour les mises à jour de données pendant un lancement : un démarrage
  # ne doit pas dépendre du réseau.
  env HTTPS_PROXY=http://127.0.0.1:9 HTTP_PROXY=http://127.0.0.1:9 \
      ALL_PROXY=http://127.0.0.1:9 NO_PROXY= \
      timeout -k 10 $((WAIT + 120)) "$ORCHARD_BIN" "${args[@]}" >>"$LOG" 2>&1
}

essai=0
while :; do
  essai=$((essai + 1))
  log "lancement (essai $essai/$((RETRIES + 1)), attente DFU ${WAIT}s)"
  json lancement "essai $essai"
  run_orchard
  rc=$?

  case $rc in
    0)
      json demarre ok
      log 'démarrage réussi'
      notify normal 'iPad' 'Démarrage réussi'
      exit 0
      ;;
    6)
      # Appareil pris par une autre commande Orchard (installation, session).
      json device-lock "essai $essai"
      log 'appareil occupé par une autre commande Orchard'
      if (( essai <= RETRIES )); then
        log "nouvelle tentative dans ${RETRY_DELAY}s"
        sleep "$RETRY_DELAY"
        continue
      fi
      log 'appareil toujours occupé, abandon'
      exit 4
      ;;
    5)
      json not-dfu "essai $essai"
      log 'orchard refuse : appareil pas en DFU'
      exit 3
      ;;
    124|137)
      json timeout "essai $essai"
      log "délai dépassé (${WAIT}s d'attente DFU)"
      exit 5
      ;;
    *)
      json failed "rc=$rc"
      log "échec (rc=$rc), voir le journal"
      exit 6
      ;;
  esac
done
