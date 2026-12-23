#!/usr/bin/env bash
# État du démarrage du J81, côté ordinateur. Lecture seule : ne lance rien,
# n'écrit rien, ne demande pas de droits root.
#
# Usage : ./etat.sh [--json]
# Variables : J81_SSH_HOST (défaut ipad), J81_SSH_CONF (défaut ~/.ssh/orchard.conf),
#             J81_LAUNCH_LOG (défaut ~/.local/state/ipad/launch.log)
set -u

SSH_HOST=${J81_SSH_HOST:-ipad}
SSH_CONF=${J81_SSH_CONF:-$HOME/.ssh/orchard.conf}
LAUNCH_LOG=${J81_LAUNCH_LOG:-$HOME/.local/state/ipad/launch.log}
WATCH_UNIT=${J81_WATCH_UNIT:-ipad-launch-watch.service}

json=0
[[ ${1:-} == '--json' ]] && json=1

# Identifiants USB observés sur ce modèle.
nom_mode() {
  case ${1:-} in
    1227) echo "DFU (attente de l'ordinateur)" ;;
    1281) echo "recovery (écran câble, combo DFU à faire)" ;;
    4145|4146) echo 'Linux / Omarchy' ;;
    12a8) echo 'WTF (iBoot)' ;;
    '') echo 'aucun appareil Apple sur le bus' ;;
    *) echo "mode inconnu ($1)" ;;
  esac
}

mode_usb() {
  local pid
  pid=$(lsusb 2>/dev/null | awk '/05ac:/{split($6,a,":"); print a[2]; exit}')
  printf '%s|%s' "${pid:-}" "$(nom_mode "${pid:-}")"
}

etat_service() {
  if systemctl --user is-active --quiet "$WATCH_UNIT" 2>/dev/null; then
    echo 'actif'
  elif systemctl --user is-enabled --quiet "$WATCH_UNIT" 2>/dev/null; then
    echo 'activé mais arrêté'
  else
    echo 'absent ou désactivé'
  fi
}

derniere_trace() {
  [[ -r $LAUNCH_LOG ]] || { echo 'aucun journal'; return; }
  tail -n 1 "$LAUNCH_LOG" 2>/dev/null | cut -c1-120
}

resume_tablette() {
  # Uniquement si l'appareil est en mode Linux et que SSH répond.
  timeout 20 ssh -F "$SSH_CONF" -o BatchMode=yes -o ConnectTimeout=6 "$SSH_HOST" \
    'printf "uptime=%s\n" "$(cut -d. -f1 /proc/uptime)";
     printf "batterie=%s%%\n" "$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)";
     printf "seatd=%s\n" "$(systemctl is-active seatd 2>/dev/null)";
     printf "greetd=%s\n" "$(systemctl is-active greetd 2>/dev/null)";
     printf "veilles=%s\n" "$(journalctl -b --no-pager -u systemd-suspend.service 2>/dev/null | grep -c "Finished System Suspend")";
     printf "derniere_veille=%s\n" "$(journalctl -b --no-pager -o cat -u omarchy-powerd 2>/dev/null | grep "sleep-ended result=" | tail -n 1 | cut -c1-90)"' 2>/dev/null
}

IFS='|' read -r pid mode <<<"$(mode_usb)"
service=$(etat_service)
trace=$(derniere_trace)

if (( json )); then
  printf '{"usb_pid":"%s","mode":"%s","service":"%s","derniere_trace":"%s"}\n' \
    "$pid" "$mode" "$service" "${trace//\"/\'}"
  exit 0
fi

echo 'OmarchyPad — état du démarrage J81'
printf '  appareil      : %s\n' "$mode"
printf '  service hôte  : %s (%s)\n' "$service" "$WATCH_UNIT"
printf '  dernière trace: %s\n' "$trace"

if [[ $pid == 4145 || $pid == 4146 ]]; then
  echo '  système       :'
  resume_tablette | sed 's/^/    /'
elif [[ $pid == 1281 ]]; then
  echo '  action        : faire le combo DFU (Home+Power ~10 s, puis Home ~10 s)'
elif [[ $pid == 1227 ]]; then
  echo '  action        : rien à faire, le service hôte doit lancer la chaîne'
elif [[ -z $pid ]]; then
  echo '  action        : brancher le câble, puis allumer la tablette'
fi
