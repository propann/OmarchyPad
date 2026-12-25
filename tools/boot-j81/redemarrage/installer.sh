#!/usr/bin/env bash
# Installe (ou retire) le redémarrage sans DFU SUR LA TABLETTE. Ne redémarre rien.
#
# Usage : sudo ./installer.sh [--dry-run|--uninstall]
set -euo pipefail
ici=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mode=${1:-installer}
case $mode in installer|--dry-run|--uninstall) ;; *) sed -n '2,4p' "$0"; exit 2 ;; esac
mapfile -t fichiers < <(cd "$ici/racine" && find . -type f | sed 's|^\./||' | sort)

if [[ $mode == --dry-run ]]; then
  printf 'serait installé : /%s\n' "${fichiers[@]}"; exit 0
fi
[[ $EUID == 0 ]] || { echo 'à lancer avec sudo' >&2; exit 2; }
if [[ $mode == --uninstall ]]; then
  systemctl disable omarchypad-kexec.service 2>/dev/null || true
  for f in "${fichiers[@]}"; do rm -f -- "/$f"; done
  rmdir /usr/local/lib/omarchypad/bin /usr/local/lib/omarchypad 2>/dev/null || true
  systemctl daemon-reload
  echo 'retiré ; le bouton Redémarrer repasse par le DFU. Preuves gardées dans /var/lib/omarchypad'
  exit 0
fi

tr '\0' '\n' </proc/device-tree/compatible 2>/dev/null | grep -qx 'apple,j81' ||
  { echo "refus : cet appareil n'est pas un J81" >&2; exit 1; }
version=$(systemctl --version | awk 'NR == 1 { print int($2) }')
(( version >= 254 )) || { echo "refus : systemd $version, il faut 254 pour soft-reboot" >&2; exit 1; }
for f in "${fichiers[@]}"; do
  droits=644; [[ -x $ici/racine/$f ]] && droits=755
  install -D -o root -g root -m "$droits" "$ici/racine/$f" "/$f"
done
systemctl daemon-reload
systemctl enable omarchypad-kexec.service

# La session doit bien trouver notre omarchy-system avant celui du paquet.
trouve=$(env -i HOME=/root PATH=/usr/local/bin:/usr/bin bash -c \
  '. /usr/share/omarchy/default/bash/env-bootstrap 2>/dev/null; command -v omarchy-system' || true)
[[ $trouve == /usr/local/bin/omarchy-system ]] ||
  echo "attention : la session utilise $trouve ; le bouton ne sera pas redirigé (la commande marche)" >&2
/usr/local/bin/omarchypad-redemarrer etat
