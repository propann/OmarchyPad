#!/usr/bin/env bash
# Diagnostic veille/réveil du J81. Lecture seule, via SSH sur le lien USB.
# Sortie destinée à être collée dans un rapport : noms de pilotes et de services,
# aucune clé, aucun identifiant matériel.
#
# Usage : ./diagnostic-veille.sh
# Variables : J81_SSH_HOST (défaut ipad), J81_SSH_CONF (défaut ~/.ssh/orchard.conf)
set -u

SSH_HOST=${J81_SSH_HOST:-ipad}
SSH_CONF=${J81_SSH_CONF:-$HOME/.ssh/orchard.conf}

if ! timeout 15 ssh -F "$SSH_CONF" -o BatchMode=yes -o ConnectTimeout=6 "$SSH_HOST" true 2>/dev/null; then
  echo "Appareil injoignable en SSH ($SSH_HOST). La tablette est-elle allumée sous Linux ?" >&2
  exit 2
fi

timeout 60 ssh -F "$SSH_CONF" -o BatchMode=yes "$SSH_HOST" 'bash -s' <<'EOS'
echo '## Plateforme'
printf 'noyau   : %s\n' "$(uname -r)"
printf 'uptime  : %s s\n' "$(cut -d. -f1 /proc/uptime)"
printf 'état    : %s\n' "$(systemctl is-system-running 2>/dev/null)"
printf 'cmdline : %s\n' "$(cat /proc/cmdline)"

echo
echo '## Veille disponible'
printf 'états   : %s\n' "$(cat /sys/power/state 2>/dev/null)"
printf 'mémoire : %s\n' "$(cat /sys/power/mem_sleep 2>/dev/null)"
printf 'réglages: %s\n' "$(grep -h '^Allow' /etc/systemd/sleep.conf.d/*.conf 2>/dev/null | tr '\n' ' ')"
printf 'logind  : %s\n' "$(grep -h '^\(IdleAction\|HandlePowerKey\|HandleSuspendKey\)' /etc/systemd/logind.conf.d/*.conf 2>/dev/null | tr '\n' ' ')"

echo
echo '## Cycles effectués depuis le démarrage'
journalctl -b --no-pager -o short-iso -u omarchy-powerd 2>/dev/null | grep 'sleep-ended' | tail -n 5

echo
echo '## Dernière transition noyau'
journalctl -b --no-pager -o short-iso -k 2>/dev/null | grep -E 'PM: suspend (entry|exit)' | tail -n 4

echo
echo '## Compteurs du noyau'
if compgen -G '/sys/kernel/debug/suspend_stats/*' >/dev/null 2>&1 && [[ -r /sys/kernel/debug/suspend_stats/success ]]; then
  for f in /sys/kernel/debug/suspend_stats/*; do
    [[ -r $f ]] || continue
    printf '%s=%s ' "${f##*/}" "$(cat "$f" 2>/dev/null)"
  done
  echo
else
  echo '(suspend_stats non lisible sans droits root)'
fi

echo
echo '## Unités en échec'
systemctl --failed --no-legend --no-pager 2>/dev/null | awk '{print $1, $2}' | head -8

echo
echo '## Sources de réveil actives (10 premières)'
if [[ -r /sys/kernel/debug/wakeup_sources ]]; then
  awk 'NR==1{next} $6=="1"{printf "%-28s %s\n", $1, $6}' /sys/kernel/debug/wakeup_sources 2>/dev/null | head -10
else
  echo '(wakeup_sources non lisible sans droits)'
fi

echo
echo '## Services de session'
printf 'seatd=%s greetd=%s\n' "$(systemctl is-active seatd 2>/dev/null)" "$(systemctl is-active greetd 2>/dev/null)"
printf 'override seatd runtime : %s\n' "$(ls /run/systemd/system/seatd.service.d/ 2>/dev/null | tr '\n' ' ')"

echo
echo '## Alimentation'
for b in /sys/class/power_supply/*; do
  [[ -r $b/capacity ]] || continue
  printf '%s : %s%% %s\n' "${b##*/}" "$(cat "$b/capacity")" "$(cat "$b/status" 2>/dev/null)"
done
EOS
