#!/usr/bin/env bash
# Pose les correctifs C1, C2, C4 et C5 dans un arbre de construction omarchy-a.
# Par défaut, montre ce qui serait fait et ne touche à rien.
#
# Usage : ./appliquer-correctifs.sh <arbre-omarchy-a> [--appliquer] [--force]
#
#   --appliquer  écrit réellement
#   --force      accepte un arbre déjà modifié (à éviter : un seul écrivain à la fois)
#
# Ne modifie jamais un dépôt Git propre sans le dire : refuse si `git status` n'est pas
# vide, sauf --force. Affiche un diff à la fin.
set -uo pipefail

arbre=${1:-}
[[ -n $arbre ]] || { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
shift
appliquer=0 force=0
for a in "$@"; do
  case $a in
    --appliquer) appliquer=1 ;;
    --force) force=1 ;;
    *) echo "option inconnue : $a" >&2; exit 2 ;;
  esac
done

[[ -d $arbre/system/overlay ]] || { echo "pas un arbre omarchy-a : $arbre" >&2; exit 2; }
[[ -d $arbre/.git ]] || { echo "arbre sans dépôt Git, refus" >&2; exit 2; }

if [[ -n $(git -C "$arbre" status --porcelain 2>/dev/null) ]]; then
  if (( force )); then
    echo 'arbre déjà modifié, on continue (--force)'
  else
    echo 'arbre déjà modifié : commiter ou utiliser --force' >&2
    git -C "$arbre" status --short | head -5 >&2
    exit 3
  fi
fi

seatd_dir=$arbre/system/overlay/etc/systemd/system/seatd.service.d
seatd_conf=$seatd_dir/10-run.conf
modprobe=$arbre/system/overlay/etc/modprobe.d/60-powervr-j81.conf
edge=$arbre/system/overlay/usr/lib/systemd/system/omarchy-channel-edge.service
redem=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/redemarrage/racine
assemblage=$arbre/system/assemble-rootfs

plan=()

# C1 — seatd doit pouvoir écrire dans /run malgré ProtectSystem=strict.
plan+=("C1 $seatd_conf")
# C2 — options GPU du même SoC A8X.
plan+=("C2 $modprobe")
# C4 — l'unité edge doit réessayer au lieu de rester en échec.
plan+=("C4 $edge")
# C5 — redémarrer sans DFU : soft-reboot tout de suite, kexec une fois prouvé.
plan+=("C5 $arbre/system/overlay (redemarrage/racine), $assemblage")

echo "Correctifs à poser dans $arbre"
printf '  %s\n' "${plan[@]}"

if (( ! appliquer )); then
  echo
  echo 'mode démonstration : rien écrit. Relancer avec --appliquer pour poser.'
  echo 'Vérification prévue ensuite : tools/boot-j81/audit-image.sh --cible'
  exit 0
fi

# C1 — l'amont pose déjà ce drop-in depuis décembre 2026 : ne pas le doubler.
if grep -qs 'seatd-run-socket.conf' "$arbre/desktop/install-tree"; then
  echo 'C1 déjà fourni par l’amont'
else
mkdir -p "$seatd_dir"
cat >"$seatd_conf" <<'CONF'
# Posé par OmarchyPad : l'unité du paquet seatd a ProtectSystem=strict, donc /run est en
# lecture seule et le socket ne peut pas naître. Le contournement runtime vivait dans
# /run et disparaissait au redémarrage ; ce drop-in le rend persistant.
[Service]
ReadWritePaths=/run
CONF
fi

# C2
mkdir -p "$(dirname "$modprobe")"
cat >"$modprobe" <<'CONF'
# Posé par OmarchyPad (M11) : recette amont du même SoC A8X (J82, orchard#774). Sans ces
# options, powervr se charge sans usage et le bureau reste en rendu logiciel. Le repli
# logiciel doit rester vérifié : retirer ce fichier suffit à revenir en arrière.
options powervr exp_hw_support=1 a8_pm_blocks=61
CONF

# C4
if [[ ! -e $edge ]]; then
  echo 'C4 sans objet : l’amont a retiré omarchy-channel-edge.service'
elif grep -q '^Restart=on-failure' "$edge"; then
  echo 'C4 déjà présent'
else
  awk '
    /^Type=oneshot$/ && !fait { print; print "Restart=on-failure"; print "RestartSec=5min"; fait=1; next }
    { print }
  ' "$edge" >"$edge.nouveau" && mv "$edge.nouveau" "$edge"
fi

# C5
cp -R "$redem/." "$arbre/system/overlay/"
# kexec-tools passe par l'assembleur : packages.txt est réservé à la base (test amont).
if ! grep -q 'kexec-tools' "$assemblage"; then
  sed -i 's/^requested+=(omarchy-a)$/requested+=(omarchy-a kexec-tools)/' "$assemblage"
  grep -q 'kexec-tools' "$assemblage" ||
    { echo "C5 : ligne « requested+=(omarchy-a) » introuvable dans $assemblage" >&2; exit 1; }
fi
if ! grep -q 'omarchypad-kexec.service' "$assemblage"; then
  sed -i 's/^\(systemctl --root="$root" enable greetd\.service.*\)$/\1 omarchypad-kexec.service/' "$assemblage"
  grep -q 'omarchypad-kexec.service' "$assemblage" ||
    { echo "C5 : ligne « systemctl enable greetd.service » introuvable dans $assemblage" >&2; exit 1; }
fi

echo
echo 'Fichiers écrits :'
git -C "$arbre" status --short -- system | sed 's/^/  /'
echo
echo 'Étape suivante : construire, puis vérifier avec'
echo "  tools/boot-j81/audit-image.sh --archive <release>/rootfs.tar.zst --cible"
