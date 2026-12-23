#!/usr/bin/env bash
# Prouve ou infirme la présence d'un contact tactile sur le J81.
# Lit directement les événements du noyau : aucune dépendance à libinput,
# aucun droit root si l'utilisateur est dans le groupe `input`.
#
# Usage : ./capturer-tactile.sh [secondes]     (défaut 10)
# Pendant la capture, toucher l'écran de la tablette avec un doigt.
set -u

DUREE=${1:-10}
SSH_HOST=${J81_SSH_HOST:-ipad}
SSH_CONF=${J81_SSH_CONF:-$HOME/.ssh/orchard.conf}
EVENT=${J81_TOUCH_EVENT:-/dev/input/event2}

if ! [[ $DUREE =~ ^[0-9]+$ ]] || (( DUREE < 1 || DUREE > 120 )); then
  echo "Durée invalide : donner un nombre de secondes entre 1 et 120." >&2
  exit 2
fi

echo "Capture de ${DUREE} s sur ${EVENT} — toucher l’écran maintenant."
timeout $((DUREE + 20)) ssh -F "$SSH_CONF" -o BatchMode=yes -o ConnectTimeout=6 "$SSH_HOST" \
  "DUREE=$DUREE EVENT=$EVENT bash -s" <<'EOS'
python3 - "$EVENT" "$DUREE" <<'PY'
import os, struct, sys, time

path, duree = sys.argv[1], int(sys.argv[2])
try:
    fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
except OSError as e:
    print(f"ouverture impossible : {e}")
    raise SystemExit(2)

# input_event sur 64-bit : 16 octets de timeval + type + code + valeur = 24 octets.
TAILLE = 24
TYPES = {0: 'SYN', 1: 'KEY', 2: 'REL', 3: 'ABS'}
vus, total, premier = {}, 0, None
fin = time.monotonic() + duree
try:
    while time.monotonic() < fin:
        try:
            data = os.read(fd, TAILLE * 64)
        except BlockingIOError:
            time.sleep(0.05)
            continue
        for i in range(0, len(data) - TAILLE + 1, TAILLE):
            _, _, typ, code, val = struct.unpack('qqHHi', data[i:i + TAILLE])
            total += 1
            c = (typ, code)
            vus[c] = vus.get(c, 0) + 1
            if premier is None:
                premier = (TYPES.get(typ, typ), code, val)
finally:
    os.close(fd)

contact = sum(n for (t, c), n in vus.items() if t == 1 and c == 330)          # BTN_TOUCH
suivi = sum(n for (t, c), n in vus.items() if t == 3 and c in (57, 47))       # tracking id / slot
positions = sum(n for (t, c), n in vus.items() if t == 3 and c in (53, 54))   # X / Y
synth = vus.get((0, 0), 0)

print(f"événements lus      : {total}")
print(f"paquets complets    : {synth}")
print(f"BTN_TOUCH           : {contact}")
print(f"suivi de contact    : {suivi}")
print(f"positions absolues  : {positions}")
if premier:
    print(f"premier événement   : {premier[0]} code={premier[1]} valeur={premier[2]}")

if contact or suivi or positions:
    print("verdict             : contact tactile détecté")
    raise SystemExit(0)
if total:
    print("verdict             : appareil actif, aucun contact (toucher pendant la capture)")
    raise SystemExit(1)
print("verdict             : aucun événement — mauvais périphérique ou droits insuffisants")
raise SystemExit(1)
PY
EOS
