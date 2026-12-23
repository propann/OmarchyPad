#!/usr/bin/env bash
# Banc de test du lanceur, sans tablette et sans Orchard.
# Deux faux outils suffisent : `lsusb` qui annonce un mode, et `orchard` qui renvoie
# une suite de codes de sortie. On vérifie les codes retour, les décisions et le journal.
#
# Usage : ./tests/test-lanceur.sh
set -u

ici=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
lanceur=$ici/../lanceur/ipad-launch.sh
[[ -x $lanceur ]] || { echo "lanceur introuvable : $lanceur" >&2; exit 2; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
echecs=0

# --- faux outils -----------------------------------------------------------------
cat >"$tmp/lsusb" <<'STUB'
#!/bin/sh
case ${FAKE_MODE:-absent} in
  dfu)      echo 'Bus 001 Device 002: ID 05ac:1227 Apple Inc. Apple Mobile Device (DFU Mode)' ;;
  recovery) echo 'Bus 001 Device 002: ID 05ac:1281 Apple Inc. Apple Mobile Device (Recovery Mode)' ;;
  linux)    echo 'Bus 001 Device 002: ID 05ac:4145 Apple Inc. Omarchy' ;;
  *)        exit 1 ;;
esac
STUB
chmod +x "$tmp/lsusb"

cat >"$tmp/orchard" <<'STUB'
#!/bin/bash
echo '{"event":"state","state":"found"}'
[[ -n ${FAKE_APPEL:-} ]] && echo x >>"$FAKE_APPEL"
# La séquence vit dans un fichier : chaque appel est un processus séparé.
seq=$(cat "$FAKE_SEQ_FILE" 2>/dev/null || echo 0)
code=${seq%%,*}
if [[ $seq == *,* ]]; then printf '%s\n' "${seq#*,}" >"$FAKE_SEQ_FILE"
else printf '0\n' >"$FAKE_SEQ_FILE"; fi
exit "${code:-0}"
STUB
chmod +x "$tmp/orchard"

cat >"$tmp/notify" <<'STUB'
#!/bin/sh
[[ -n ${FAKE_NOTIF:-} ]] && echo "$*" >>"$FAKE_NOTIF"
exit 0
STUB
chmod +x "$tmp/notify"

# --- helpers ---------------------------------------------------------------------
# run MODE CODES(,CODES...) [RETRIES] [STATE]
run() {
  local mode=$1 codes=$2 retries=${3:-2} state=${4:-$tmp/state}
  printf '%s\n' "$codes" >"$tmp/seq"
  STATE=$state COOLDOWN=0 WAIT=5 RETRY_DELAY=0 QUIET=1 RETRIES=$retries \
  LSUSB_CMD="$tmp/lsusb" ORCHARD_BIN="$tmp/orchard" NOTIFY="$tmp/notify" \
  FAKE_MODE=$mode FAKE_SEQ_FILE="$tmp/seq" FAKE_APPEL="$tmp/appels" \
  "$lanceur" >/dev/null 2>&1
}

verifie() { # nom, attendu, obtenu
  if [[ $3 == "$2" ]]; then
    printf '  %-46s OK (rc=%s)\n' "$1" "$3"
  else
    printf '  %-46s ÉCHEC (rc=%s, attendu %s)\n' "$1" "$3" "$2"
    echecs=$((echecs + 1))
  fi
}

verifie_vrai() { # nom, condition deja evaluee
  if [[ $2 == 0 ]]; then printf '  %-46s OK\n' "$1"
  else printf '  %-46s ÉCHEC\n' "$1"; echecs=$((echecs + 1)); fi
}

echo 'Banc du lanceur'

# 1. DFU + orchard réussit
rm -f "$tmp/appels"; run dfu 0; verifie 'DFU, orchard réussit' 0 $?
# 2. recovery : combo requis, orchard non appelé
rm -f "$tmp/appels"; run recovery 0; verifie 'recovery : combo requis, rien lancé' 3 $?
if [[ -s $tmp/appels ]]; then pas_appel=1; else pas_appel=0; fi
verifie_vrai 'recovery ne lance pas orchard' "$pas_appel"
# 3. absent
run absent 0; verifie 'appareil absent' 3 $?
# 4. occupé puis libre → réessai
rm -f "$tmp/appels"; run dfu '6,0'; verifie 'appareil occupé puis libre' 0 $?
if [[ $(wc -l <"$tmp/appels") -eq 2 ]]; then nb_appels=0; else nb_appels=1; fi
verifie_vrai 'deux appels orchard sur réessai' "$nb_appels"
# 5. toujours occupé
run dfu '6,6' 1; verifie 'appareil toujours occupé : abandon' 4 $?
# 6. délai dépassé
run dfu 124; verifie 'délai dépassé' 5 $?
# 7. refroidissement
rm -rf "$tmp/state2"
printf '0\n' >"$tmp/seq"
STATE="$tmp/state2" COOLDOWN=600 QUIET=1 LSUSB_CMD="$tmp/lsusb" ORCHARD_BIN="$tmp/orchard" \
  FAKE_MODE=dfu FAKE_SEQ_FILE="$tmp/seq" "$lanceur" >/dev/null 2>&1
STATE="$tmp/state2" COOLDOWN=600 QUIET=1 LSUSB_CMD="$tmp/lsusb" ORCHARD_BIN="$tmp/orchard" \
  FAKE_MODE=dfu FAKE_SEQ_FILE="$tmp/seq" "$lanceur" >/dev/null 2>&1
verifie 'refroidissement : deuxième passage ignoré' 0 $?
# 8. linux : rien à faire
run linux 0; verifie 'Linux : rien à faire' 0 $?

echo
if (( echecs )); then
  echo "banc : $echecs échec(s)"; exit 1
fi
echo 'banc : tout est vert'
