#!/usr/bin/env bash
# Recette après flash, sur la tablette. Vérifie ce que l'image doit tenir toute seule.
# Lecture seule ; aucun droit root demandé ; sortie publiable telle quelle.
#
# Usage : ./recette-post-flash.sh        (code 0 = tout tient, 1 = au moins un échec)
# Variables : J81_SSH_HOST (défaut ipad), J81_SSH_CONF (défaut ~/.ssh/orchard.conf)
set -u

SSH_HOST=${J81_SSH_HOST:-ipad}
SSH_CONF=${J81_SSH_CONF:-$HOME/.ssh/orchard.conf}

if ! timeout 15 ssh -F "$SSH_CONF" -o BatchMode=yes -o ConnectTimeout=6 "$SSH_HOST" true 2>/dev/null; then
  echo "Tablette injoignable en SSH ($SSH_HOST). Allumée sous Linux et câble branché ?" >&2
  exit 2
fi

echo "Recette OmarchyPad J81 — $(date -Iseconds)"
echo "------------------------------------------------------------------------------"
timeout 90 ssh -F "$SSH_CONF" -o BatchMode=yes "$SSH_HOST" 'bash -s' <<'EOS'
echecs=0; attente=0
ligne() { # etiquette | verdict | detail
  printf '%-32s %-7s %s\n' "$1" "$2" "${3:-}"
  case $2 in ÉCHEC) echecs=$((echecs + 1)) ;; 'À FAIRE') attente=$((attente + 1)) ;; esac
}

# C1 — seatd tient tout seul
if [[ $(systemctl is-active seatd 2>/dev/null) == active ]]; then
  ligne 'seatd actif' PASS
else
  ligne 'seatd actif' ÉCHEC "$(systemctl is-active seatd 2>&1)"
fi

if [[ -z $(ls /run/systemd/system/seatd.service.d/ 2>/dev/null) ]]; then
  ligne 'aucun override seatd runtime' PASS
else
  ligne 'aucun override seatd runtime' ÉCHEC 'un override existe encore dans /run'
fi

if [[ -S /run/seatd.sock ]]; then ligne 'socket seatd' PASS; else ligne 'socket seatd' ÉCHEC 'absent'; fi
if [[ $(systemctl is-active greetd 2>/dev/null) == active ]]; then ligne 'greetd actif' PASS; else ligne 'greetd actif' ÉCHEC; fi

if loginctl list-sessions --no-legend 2>/dev/null | grep -q 'azoth'; then
  ligne 'session azoth' PASS "$(loginctl list-sessions --no-legend | awk '/azoth/{print $1" "($4=="seat0"?"seat0":"")}' | head -1)"
else
  ligne 'session azoth' ÉCHEC
fi

etat=$(systemctl is-system-running 2>/dev/null)
if [[ $etat == running || $etat == degraded ]]; then
  # degraded n'est accepté que si l'unique cause est l'unité edge retentante
  ech=$(systemctl --failed --no-legend 2>/dev/null | sed 's/^[^a-z]*//' | awk '{print $1}' | tr '\n' ' ')
  if [[ -z ${ech// /} ]]; then ligne 'système sans unité en échec' PASS
  else ligne 'système sans unité en échec' ÉCHEC "$ech"; fi
else
  ligne 'système sans unité en échec' ÉCHEC "état global : $etat"
fi

# C2 — GPU
if [[ -e /dev/dri/renderD128 ]]; then ligne 'renderD128 (GPU)' PASS
else ligne 'renderD128 (GPU)' ÉCHEC 'absent, rendu logiciel'; fi
if grep -qs 'exp_hw_support=1' /etc/modprobe.d/ 2>/dev/null; then ligne 'option powervr en place' PASS
else ligne 'option powervr en place' ÉCHEC; fi
if compgen -G '/sys/class/drm/card*/device/uevent' >/dev/null 2>&1 && grep -qs 'powervr' /proc/modules; then
  ligne 'pilote powervr chargé' PASS
else
  ligne 'pilote powervr chargé' ÉCHEC
fi

# Veille et réveil
if grep -q s2idle /sys/power/mem_sleep 2>/dev/null; then ligne 's2idle disponible' PASS; else ligne 's2idle disponible' ÉCHEC; fi
cycles=$(journalctl -b --no-pager -u systemd-suspend.service 2>/dev/null | grep -c 'Finished System Suspend')
if (( cycles > 0 )); then ligne 'cycle de veille effectué' PASS "$cycles"; else ligne 'cycle de veille effectué' 'À FAIRE' 'aucun depuis ce démarrage'; fi

# C3 — clavier AZERTY sans overlay utilisateur
if [[ -z $(ls -d "$HOME"/.local/share/omarchy-a-azerty 2>/dev/null) ]]; then
  ligne 'clavier fourni par l’image' PASS 'aucun overlay utilisateur'
else
  ligne 'clavier fourni par l’image' ÉCHEC 'overlay utilisateur encore présent'
fi
ligne 'rangées AZERTY à l’écran' 'À FAIRE' 'contrôle visuel obligatoire'

# Tactile et réseau
ligne 'tactile' 'À FAIRE' 'lancer capturer-tactile.sh avec un appui'
if nmcli -t -f STATE general 2>/dev/null | grep -q '^connected'; then
  ligne 'réseau connecté' PASS "$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | head -1)"
else
  ligne 'réseau connecté' ÉCHEC 'aucune connexion active'
fi
cap=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
[[ -n $cap ]] && ligne 'batterie lisible' PASS "$cap%" || ligne 'batterie lisible' ÉCHEC

echo '------------------------------------------------------------------------------'
echo "échecs=$echecs à_faire=$attente"
(( echecs )) && exit 1 || exit 0
EOS
