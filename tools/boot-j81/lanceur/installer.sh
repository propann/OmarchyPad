#!/usr/bin/env bash
# Installe (ou retire) la surveillance du démarrage dans le compte de l'utilisateur.
# Rien n'est écrit hors de ~/.local et ~/.config, aucun droit root n'est demandé.
#
# Usage : ./installer.sh [--uninstall] [--dry-run]
set -uo pipefail

uninstall=0 dry=0
for a in "$@"; do
  case $a in
    --uninstall) uninstall=1 ;;
    --dry-run) dry=1 ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "option inconnue : $a" >&2; exit 2 ;;
  esac
done

ici=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
dest=$HOME/.local/lib/omarchypad/boot-j81
unite=$HOME/.config/systemd/user/ipad-launch-watch.service

fait() { # description, commande...
  local d=$1; shift
  if (( dry )); then printf '  [dry-run] %s : %s\n' "$d" "$*"; else "$d" "$@"; fi
}

if (( uninstall )); then
  echo 'Retrait de la surveillance'
  if (( dry )); then
    printf '  [dry-run] systemctl --user disable --now ipad-launch-watch.service\n'
    printf '  [dry-run] rm -rf %s %s\n' "$dest" "$unite"
    exit 0
  fi
  systemctl --user disable --now ipad-launch-watch.service 2>/dev/null || true
  rm -rf "$dest" "$unite"
  systemctl --user daemon-reload
  echo '  retiré ; le lancement manuel reste possible avec :'
  echo "    $ici/ipad-launch.sh"
  exit 0
fi

echo 'Installation de la surveillance'
command -v orchard >/dev/null 2>&1 || echo '  attention : orchard absent du PATH, le lanceur échouera'
systemctl --user show-environment >/dev/null 2>&1 || { echo '  aucune session systemd utilisateur' >&2; exit 2; }

# La session systemd lit la configuration de l'utilisateur réel : installer depuis un HOME
# jetable n'aurait aucun effet, ou pire, activerait une unité dont les fichiers manquent.
config_session=$(systemd-path user-configuration 2>/dev/null || true)
if [[ -n $config_session && $unite != "$config_session/systemd/user/$(basename -- "$unite")" ]]; then
  echo "  refus : HOME=$HOME ne correspond pas à la configuration de la session ($config_session)" >&2
  echo '  relancer sans surcharger HOME' >&2
  exit 2
fi

if (( dry )); then
  printf '  [dry-run] mkdir -p %s\n' "$dest"
  printf '  [dry-run] cp %s/ipad-launch.sh %s/ipad-launch-watch.sh %s\n' "$ici" "$ici" "$dest"
  printf '  [dry-run] cp %s/ipad-launch-watch.service %s\n' "$ici" "$unite"
  printf '  [dry-run] systemctl --user daemon-reload && systemctl --user enable --now ipad-launch-watch.service\n'
  exit 0
fi

mkdir -p "$dest" "$(dirname "$unite")"
install -m 0755 "$ici/ipad-launch.sh" "$ici/ipad-launch-watch.sh" "$dest/"
install -m 0644 "$ici/ipad-launch-watch.service" "$unite"
systemctl --user daemon-reload
systemctl --user enable ipad-launch-watch.service
# Un service déjà actif tournerait l'ancien fichier : le redémarrer est le seul moyen
# de garantir que la version installée est celle qui tourne.
systemctl --user restart ipad-launch-watch.service
sleep 1
printf '  service : %s\n' "$(systemctl --user is-active ipad-launch-watch.service 2>/dev/null)"
printf '  journal : %s\n' "$HOME/.local/state/ipad/watch.log"
echo 'Retrait : ./installer.sh --uninstall'
