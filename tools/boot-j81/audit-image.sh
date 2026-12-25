#!/usr/bin/env bash
# Audit d'une image J81 avant flash : la configuration attendue est-elle dans l'archive ?
# Ne flashe rien, n'extrait rien sur le disque (lecture en flux), ne demande pas root.
#
# Usage :
#   ./audit-image.sh --archive rootfs.tar.zst [--cible]
#   ./audit-image.sh --root /chemin/rootfs-extrait [--cible]
#
# Sans --cible, les correctifs de la prochaine image sont signalés « info » : l'audit
# décrit l'image telle qu'elle est. Avec --cible, ils deviennent exigés (code de sortie 1
# s'ils manquent).
set -u

archive='' root='' cible=0 paquets=''
while (($#)); do
  case $1 in
    --archive) archive=${2:?}; shift 2 ;;
    --root) root=${2:?}; shift 2 ;;
    --cible) cible=1; shift ;;
    --paquets) paquets=${2:?}; shift 2 ;;
    -h|--help) sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "option inconnue : $1" >&2; exit 2 ;;
  esac
done

if [[ -z $archive && -z $root ]]; then
  echo "donner --archive <rootfs.tar.zst> ou --root <dossier>" >&2
  exit 2
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
liste=$tmp/liste

if [[ -n $archive ]]; then
  [[ -r $archive ]] || { echo "archive illisible : $archive" >&2; exit 2; }
  if ! tar --zstd -tf "$archive" >"$liste" 2>"$tmp/err"; then
    if ! tar -tf "$archive" >"$liste" 2>>"$tmp/err"; then
      echo "lecture de l'archive impossible :" >&2; cat "$tmp/err" >&2; exit 2
    fi
  fi
  present() { grep -qx -- "$1" "$liste"; }
  contenu() { tar --zstd -xOf "$archive" "$1" 2>/dev/null || tar -xOf "$archive" "$1" 2>/dev/null; }
else
  [[ -d $root ]] || { echo "dossier absent : $root" >&2; exit 2; }
  ( cd "$root" && find . -type f -o -type l | sed 's|^\./||' ) >"$liste"
  present() { grep -qx -- "$1" "$liste"; }
  contenu() { cat "$root/$1" 2>/dev/null; }
fi

(( $(wc -l <"$liste") > 1000 )) || { echo "liste de fichiers suspecte (trop courte)" >&2; exit 2; }

echecs=0 info=0
ligne() { # categorie | etiquette | verdict | detail
  printf '%-10s %-34s %-6s %s\n' "$1" "$2" "$3" "${4:-}"
  case $3 in FAIL) [[ $1 == info ]] && info=$((info + 1)) || echecs=$((echecs + 1)) ;; esac
}

verifie_present() { # categorie etiquette chemin
  if present "$3"; then ligne "$1" "$2" PASS "$3"; else ligne "$1" "$2" FAIL "absent : $3"; fi
}

verifie_contenu() { # categorie etiquette chemin motif
  if ! present "$3"; then ligne "$1" "$2" FAIL "absent : $3"; return; fi
  if contenu "$3" | grep -q -- "$4"; then
    ligne "$1" "$2" PASS "$4"
  else
    ligne "$1" "$2" FAIL "$3 ne contient pas « $4 »"
  fi
}

echo "Audit d'image OmarchyPad — $(date -Iseconds)"
echo "  source : ${archive:-$root}"
printf '  membres: %s\n' "$(wc -l <"$liste")"
echo
printf '%-10s %-34s %-6s %s\n' CATÉGORIE CONTRÔLE VERDICT DÉTAIL
echo '------------------------------------------------------------------------------'

# Socle : doit être là dans toute image J81 utilisable.
verifie_present  socle 'unité seatd'            'usr/lib/systemd/system/seatd.service'
verifie_present  socle 'liaison greetd -> seatd' 'etc/systemd/system/greetd.service.d/seatd.conf'
verifie_present  socle 'démon écran/veille'      'usr/lib/systemd/system/omarchy-powerd.service'
verifie_present  socle 'réglages veille'         'etc/systemd/sleep.conf.d/60-omarchy-a-no-hibernate.conf'
verifie_present  socle 'réglages logind'         'etc/systemd/logind.conf.d/60-omarchy-a-power.conf'
verifie_present  socle 'sudo du compte'          'etc/sudoers.d/90-azoth'
verifie_contenu  socle 'locale française'        'etc/locale.conf' 'fr_FR'
verifie_present  socle 'clavier tactile compilé' 'usr/share/omarchy/trials/wvkbd-mobintl-v0.20-font18-special15-state'

# Correctifs visés par la prochaine image.
corr() { if (( cible )); then echo correctif; else echo info; fi; }
# L'amont livre C1 sous le nom run-socket.conf ; notre ancien drop-in s'appelait 10-run.conf.
seatd_run=etc/systemd/system/seatd.service.d/run-socket.conf
present "$seatd_run" || seatd_run=etc/systemd/system/seatd.service.d/10-run.conf
verifie_contenu  "$(corr)" 'C1 seatd : /run inscriptible' "$seatd_run" 'ReadWritePaths=/run'
verifie_contenu  "$(corr)" 'C2 GPU : option powervr'      'etc/modprobe.d/60-powervr-j81.conf' 'exp_hw_support=1'
edge=usr/lib/systemd/system/omarchy-channel-edge.service
if present "$edge"; then
  verifie_contenu "$(corr)" 'C4 edge : réessai après échec' "$edge" 'Restart=on-failure'
else
  ligne "$(corr)" 'C4 edge : réessai après échec' PASS 'unité retirée par l’amont'
fi
verifie_contenu  "$(corr)" 'C5 soft-reboot : marqueur greetd' 'etc/tmpfiles.d/omarchypad-soft-reboot.conf' '^r! /run/greetd.run'
verifie_present  "$(corr)" 'C5 commande de redémarrage' 'usr/local/bin/omarchypad-redemarrer'
verifie_present  "$(corr)" 'C5 bouton Redémarrer' 'usr/local/bin/omarchy-system'
verifie_present  "$(corr)" 'C5 raccord systemctl' 'usr/local/lib/omarchypad/bin/systemctl'
verifie_present  "$(corr)" 'C5 kexec-tools' 'usr/bin/kexec'
verifie_present  "$(corr)" 'C5 armement kexec activé' 'etc/systemd/system/multi-user.target.wants/omarchypad-kexec.service'

if [[ -n $paquets ]]; then
  if [[ ! -r $paquets ]]; then
    ligne "$(corr)" 'manifeste de paquets' FAIL "illisible : $paquets"
  else
    sed -n 's|^var/lib/pacman/local/\([^/]*\)/desc$|\1|p' "$liste" | sort >"$tmp/installes"
    manquants=0; attendus=0; exemples=''
    while read -r nom _reste; do
      case $nom in ''|'#'*) continue ;; esac
      attendus=$((attendus + 1))
      if grep -qE "^${nom}-[0-9]" "$tmp/installes"; then :; else
        manquants=$((manquants + 1))
        exemples+="$nom "
      fi
    done <"$paquets"
    if (( manquants == 0 )); then
      ligne "$(corr)" 'manifeste de paquets' PASS "$attendus paquets attendus, tous présents"
    else
      ligne "$(corr)" 'manifeste de paquets' FAIL "$manquants sur $attendus absents : ${exemples:0:90}"
    fi
  fi
fi

echo '------------------------------------------------------------------------------'
printf 'échecs : %s   informations : %s\n' "$echecs" "$info"
if (( echecs )); then
  echo 'Verdict : image NON conforme'
  exit 1
fi
echo 'Verdict : image conforme'
